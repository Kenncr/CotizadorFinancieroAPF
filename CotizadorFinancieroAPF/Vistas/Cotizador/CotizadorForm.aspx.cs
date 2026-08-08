using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml.Linq;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;
using iText.IO.Font.Constants;
using iText.Kernel.Font;
using iText.Kernel.Pdf;
using iText.Layout;
using iTextParagraph = iText.Layout.Element.Paragraph;
using iTextTable = iText.Layout.Element.Table;
using iTextTextAlignment = iText.Layout.Properties.TextAlignment;
using iTextUnitValue = iText.Layout.Properties.UnitValue;
using OfficeOpenXml;

namespace CotizadorFinancieroAPF.Vistas
{
    public partial class CotizadorForm : System.Web.UI.Page
    {

        private readonly ProductoController productoController = new ProductoController();
        private readonly ImpuestoController impuestoController = new ImpuestoController();
        private readonly PlazoController plazoController = new PlazoController();
        private readonly TasaController tasaController = new TasaController();
        private readonly UsuarioController usuarioController = new UsuarioController();


        // ── Ciclo de vida ────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                cargarddlProductos();
                cargarddlImpuestos();
                cargarUsuario();
            }
        }

        // ── Validadores personalizados ───────────────────────────────────────

        // Valida que se haya cargado un cliente (hfldCliente != "0")
        protected void cvCliente_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = !string.IsNullOrEmpty(hfldCliente.Value) && hfldCliente.Value != "0";
        }

        // Valida que el monto sea mayor a cero
        protected void cvMonto_ServerValidate(object source, ServerValidateEventArgs args)
        {
            if (decimal.TryParse(args.Value, out decimal monto))
                args.IsValid = monto > 0;
            else
                args.IsValid = false;
        }

        // ── Selección de producto → autocompletar tasa ───────────────────────
        protected void ddlProducto_SelectedIndexChanged(object sender, EventArgs e)
        {
            CargarTxtTasa();
        }

        // ── Calcular ─────────────────────────────────────────────────────────
        protected void btnCalcular_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            // Validar que exista una tasa configurada antes de calcular
            if (string.IsNullOrEmpty(hfldTasa.Value) || hfldTasa.Value == "0")
            {
                MostrarAlerta("No hay una tasa configurada para el producto y plazo seleccionados.");
                return;
            }

            try
            {
                string tasaTexto = txtTasa.Text.Replace("%", "").Trim();

                decimal monto = Convert.ToDecimal(txtMonto.Text);
                decimal tasaAnual = Convert.ToDecimal(tasaTexto) /100 ;
                decimal porcentajeImpuesto = Convert.ToDecimal(ddlImpuesto.SelectedItem.Text) ;


                CatalogoPlazoClass miPlazo = plazoController.ObtenerPlazoPorId(ModalPlazos.IdPlazoSeleccionado);

                ResultadoCotizacionClass resultado = CalculadoraUtils.CalcularCotizacion(
                    monto,
                    tasaAnual,
                    miPlazo.Plazo,
                    porcentajeImpuesto
                );

                txtInteresBruto.Text = resultado.InteresBrutoTotal.ToString("N2");
                txtTotalImpuesto.Text = resultado.ImpuestoTotal.ToString("N2");
                txtTotalNeto.Text = resultado.InteresNetoTotal.ToString("N2");


                gvDetalle.DataSource = resultado.DetallePeriodos;
                gvDetalle.DataBind();

            }
            catch (Exception ex)
            {
                MostrarAlerta("Error en formato: " + ex.Message);
            }
        }

        // ── Guardar ──────────────────────────────────────────────────────────
        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            if (txtInteresBruto.Text == "0.00" && txtTotalNeto.Text == "0.00")
            {
                MostrarAlerta("Debe calcular la cotización antes de guardar.");
                return;
            }

            if (string.IsNullOrEmpty(hfldTasa.Value) || hfldTasa.Value == "0")
            {
                MostrarAlerta("No hay una tasa configurada para el producto y plazo seleccionados.");
                return;
            }

            GestorErroresUtils.Ejecutar(() =>
            {
                CotizacionClass cotizacion = new CotizacionClass
                {
                    IdTasa = Convert.ToInt32(hfldTasa.Value),
                    IdImpuesto = Convert.ToInt32(ddlImpuesto.SelectedValue),
                    Monto = decimal.Parse(txtMonto.Text),
                    InteresBruto = decimal.Parse(txtInteresBruto.Text),
                    ImpuestoTotal = decimal.Parse(txtTotalImpuesto.Text),
                    NetoTotal = decimal.Parse(txtTotalNeto.Text),
                    IdUsuario = Convert.ToInt32(UsuarioSesionUtils.IdUsuario)
                };

                CotizacionController controller = new CotizacionController();
                int resultado = controller.InsertarCotizacion(cotizacion);

                GestorErroresUtils.ManejarResultadoSP(
                    resultado,
                    (mensaje, css) => MostrarAlerta(mensaje),
                    onSuccess: () =>
                    {
                        string script = "alert('¡Cotización guardada exitosamente!'); window.location='CotizadorForm.aspx';";
                        ScriptManager.RegisterStartupScript(this, GetType(), "alert", script, true);
                    },
                    mensajeDuplicado: "Esta cotización ya fue registrada.",
                    mensajeError: "No se pudo guardar la cotización. Intente de nuevo."
                );

            }, (mensaje, css) => MostrarAlerta(mensaje));
        }
        // ── Cancelar ─────────────────────────────────────────────────────────
        protected void btnCancelar_Click(object sender, EventArgs e)
        {
            // Limpiar formulario y redirigir
            Response.Redirect("CotizadorForm.aspx");
        }

        // ── Utilidades ───────────────────────────────────────────────────────
        private void cargarddlProductos()
        {
            ddlProducto.DataSource = productoController.ListarProductos();
            ddlProducto.DataTextField = "Nombre";
            ddlProducto.DataValueField = "IdProducto";
            ddlProducto.DataBind();
            ddlProducto.Items.Insert(0, new ListItem("— Seleccione un producto —", ""));
        }

        private void cargarddlImpuestos()
        {
            ddlImpuesto.DataSource = impuestoController.ListarImpuestos();
            ddlImpuesto.DataTextField = "Impuesto";
            ddlImpuesto.DataValueField = "IdImpuesto";
            ddlImpuesto.DataBind();
            ddlImpuesto.Items.Insert(0, new ListItem("— Seleccione un impuesto —", ""));
        }

        private void cargarUsuario()
        {
            txtNombre.Text = UsuarioSesionUtils.Nombre;
            UsuarioClass usuarioActual = usuarioController.ObtenerUsuarioPorCorreo(UsuarioSesionUtils.Correo);

            if (usuarioActual != null)
            {
                txtIdentificacion.Text = usuarioActual.Identificacion;
                txtCorreo.Text = usuarioActual.Correo;
                txtTelefono.Text = usuarioActual.Telefono;

                // Guardamos el id del cliente en el hidden field
                hfldCliente.Value = usuarioActual.IdUsuario.ToString();
            }
        }

        private void CargarTxtTasa()
        {
            if (string.IsNullOrEmpty(ddlProducto.SelectedValue) || ModalPlazos.IdPlazoSeleccionado == 0)
                return;

            int idProducto = Convert.ToInt32(ddlProducto.SelectedValue);
            int idPlazo = ModalPlazos.IdPlazoSeleccionado;

            var tasa = tasaController.ObtenerTasa(idProducto, idPlazo);

            if (tasa != null)
            {
                txtTasa.Text = tasa.TasaValor.ToString("F4");
                hfldTasa.Value = tasa.IdTasa.ToString();
            }
            else
            {
                txtTasa.Text = "0.0000";
                hfldTasa.Value = "0";
                MostrarAlerta("No hay una tasa configurada para este producto y plazo.");
            }
        }

        protected void btnSeleccionarPlazo_Click(object sender, EventArgs e)
        {
            ModalPlazos.Abrir();
        }

        private void MostrarAlerta(string mensaje)
        {
            string script = $"alert('{mensaje.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(GetType(), "alerta", script, true);
        }

        protected void ModalPlazos_PlazoSeleccionado(object sender, EventArgs e)
        {
            txtPlazo.Text = ModalPlazos.TextoPlazo;
            CargarTxtTasa();
        }

        protected void btnExportarPdf_Click(object sender, EventArgs e)
        {
            try
            {
                string filePath = Server.MapPath("~/Reportes/Cotizacion.pdf");

                using (var writer = new PdfWriter(filePath))
                using (var pdf = new PdfDocument(writer))
                {
                    var document = new Document(pdf);
                    PdfFont font = PdfFontFactory.CreateFont(StandardFonts.TIMES_ROMAN);
                    document.SetFont(font);

                    // Título
                    document.Add(new iText.Layout.Element.Paragraph("RESULTADOS DEL CÁLCULO")

                         .SetFontSize(14)
                          .SetTextAlignment(iTextTextAlignment.CENTER));

                    document.Add(new iTextParagraph("\n"));

                    // Información del usuario
                    document.Add(new iText.Layout.Element.Paragraph("INFORMACIÓN DEL USUARIO")
                        .SetFontSize(12)
                        .SetTextAlignment(iTextTextAlignment.LEFT));

                    iTextTable tablaUsuario = new iTextTable(2);
                    tablaUsuario.SetWidth(iTextUnitValue.CreatePercentValue(50));
                    tablaUsuario.AddCell("Nombre:");
                    tablaUsuario.AddCell(txtNombre.Text);
                    tablaUsuario.AddCell("Identificación:");
                    tablaUsuario.AddCell(txtIdentificacion.Text);
                    tablaUsuario.AddCell("Correo:");
                    tablaUsuario.AddCell(txtCorreo.Text);
                    tablaUsuario.AddCell("Teléfono:");
                    tablaUsuario.AddCell(txtTelefono.Text);
                    document.Add(tablaUsuario);

                    document.Add(new iTextParagraph("\n"));

                    // Tabla de totales
                    iTextTable tablaTotales = new iTextTable(2);
                    tablaTotales.SetWidth(iTextUnitValue.CreatePercentValue(50));
                    tablaTotales.AddCell("Monto Total Interés Bruto:");
                    tablaTotales.AddCell(txtInteresBruto.Text);
                    tablaTotales.AddCell("Monto Total Impuesto:");
                    tablaTotales.AddCell(txtTotalImpuesto.Text);
                    tablaTotales.AddCell("Monto Total Neto:");
                    tablaTotales.AddCell(txtTotalNeto.Text);
                    document.Add(tablaTotales);

                    document.Add(new iTextParagraph("\n"));

                    // Tabla de detalle
                    iTextTable tablaDetalle = new iTextTable(4);
                    tablaDetalle.SetWidth(iTextUnitValue.CreatePercentValue(100));
                    tablaDetalle.AddHeaderCell("Número Período");
                    tablaDetalle.AddHeaderCell("Interés Bruto");
                    tablaDetalle.AddHeaderCell("Impuesto");
                    tablaDetalle.AddHeaderCell("Interés Neto");

                    foreach (GridViewRow row in gvDetalle.Rows)
                    {
                        for (int i = 0; i < row.Cells.Count; i++)
                            tablaDetalle.AddCell(new iTextParagraph(row.Cells[i].Text));
                    }

                    document.Add(tablaDetalle);
                    document.Close();
                }


                Response.ContentType = "application/pdf";
                Response.AddHeader("Content-Disposition", "attachment; filename=Cotizacion.pdf");
                Response.TransmitFile(filePath);
                Response.End();
            }
            catch (Exception ex)
            {
                MostrarAlerta("Error: " + ex.GetType().Name + " - " + ex.Message +
                   (ex.InnerException != null ? " | Inner: " + ex.InnerException.Message : ""));
            }
        }

        protected void btnExportarExcel_Click(object sender, EventArgs e)
        {
            if (txtInteresBruto.Text == "0.00" || gvDetalle.Rows.Count == 0)
            {
                MostrarAlerta("Debe calcular la cotización antes de exportar a Excel.");
                return;
            }

            try
            {
                using (ExcelPackage excelPackage = new ExcelPackage())
                {
                    var hoja = excelPackage.Workbook.Worksheets.Add("Cotización");

                    // ── Título ────────────────────────────────────────────────────
                    hoja.Cells[1, 1].Value = "RESULTADOS DEL CÁLCULO";

                    hoja.Cells[1, 1].Style.Font.Name = "Times New Roman";
                    hoja.Cells[1, 1, 1, 2].Merge = true;

                    // ── Información del usuario ───────────────────────────────────
                    hoja.Cells[3, 1].Value = "INFORMACIÓN DEL USUARIO";
                    hoja.Cells[3, 1].Style.Font.Bold = true;
                    hoja.Cells[3, 1].Style.Font.Name = "Times New Roman";
                    hoja.Cells[3, 1].Style.Font.Size = 11;

                    hoja.Cells[4, 1].Value = "Nombre:";
                    hoja.Cells[4, 2].Value = txtNombre.Text;

                    hoja.Cells[5, 1].Value = "Identificación:";
                    hoja.Cells[5, 2].Value = txtIdentificacion.Text;

                    hoja.Cells[6, 1].Value = "Correo:";
                    hoja.Cells[6, 2].Value = txtCorreo.Text;

                    hoja.Cells[7, 1].Value = "Teléfono:";
                    hoja.Cells[7, 2].Value = txtTelefono.Text;

                    // Estilo información del usuario
                    using (var usuarioInfo = hoja.Cells[4, 1, 7, 2])
                    {
                        usuarioInfo.Style.Font.Name = "Times New Roman";
                        usuarioInfo.Style.Font.Size = 11;
                    }
                    using (var etiquetasUsuario = hoja.Cells[4, 1, 7, 1])
                    {
                        etiquetasUsuario.Style.Font.Bold = true;
                    }

                    // ── Tabla de totales ──────────────────────────────────────────
                    hoja.Cells[9, 1].Value = "Monto Total Interés Bruto:";
                    hoja.Cells[9, 2].Value = txtInteresBruto.Text;

                    hoja.Cells[10, 1].Value = "Monto Total Impuesto:";
                    hoja.Cells[10, 2].Value = txtTotalImpuesto.Text;

                    hoja.Cells[11, 1].Value = "Monto Total Neto:";
                    hoja.Cells[11, 2].Value = txtTotalNeto.Text;

                    // Estilo totales
                    using (var rango = hoja.Cells[9, 1, 11, 2])
                    {
                        rango.Style.Font.Name = "Times New Roman";
                        rango.Style.Font.Size = 11;
                    }
                    using (var etiquetas = hoja.Cells[9, 1, 11, 1])
                    {
                        etiquetas.Style.Font.Bold = true;
                    }

                    // ── Encabezados de detalle ────────────────────────────────────
                    hoja.Cells[13, 1].Value = "Número Período";
                    hoja.Cells[13, 2].Value = "Interés Bruto";
                    hoja.Cells[13, 3].Value = "Impuesto";
                    hoja.Cells[13, 4].Value = "Interés Neto";

                    using (var encabezados = hoja.Cells[13, 1, 13, 4])
                    {
                        encabezados.Style.Font.Bold = true;
                        encabezados.Style.Font.Name = "Times New Roman";
                        encabezados.Style.Font.Size = 11;
                    }

                    // ── Filas de detalle ──────────────────────────────────────────
                    int fila = 14;
                    foreach (GridViewRow row in gvDetalle.Rows)
                    {
                        for (int i = 0; i < row.Cells.Count; i++)
                            hoja.Cells[fila, i + 1].Value = row.Cells[i].Text;

                        fila++;
                    }

                    // Estilo filas de detalle
                    using (var detalle = hoja.Cells[14, 1, fila - 1, 4])
                    {
                        detalle.Style.Font.Name = "Times New Roman";
                        detalle.Style.Font.Size = 11;
                    }

                    // Autoajustar columnas
                    hoja.Cells[hoja.Dimension.Address].AutoFitColumns();

                    // ── Exportar ──────────────────────────────────────────────────
                    Response.Clear();
                    Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Response.AddHeader("Content-Disposition", "attachment; filename=Cotizacion.xlsx");

                    using (var memoryStream = new MemoryStream())
                    {
                        excelPackage.SaveAs(memoryStream);
                        memoryStream.WriteTo(Response.OutputStream);
                        Response.Flush();
                        Response.End();
                    }
                }
            }
            catch (Exception ex)
            {
                MostrarAlerta("Error al exportar Excel: " + ex.Message);
            }
        }
    }
}