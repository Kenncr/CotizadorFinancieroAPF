using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Monedas
{
    public partial class InsertarMonedaForm : System.Web.UI.Page
    {
        MonedaController monedaController = new MonedaController();
        UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (int.TryParse(Request.QueryString["id"], out int id))
                {
                    
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ACTUALIZAR))
                    {
                        MostrarMensaje("No tiene permisos para editar.", true);
                        btnGuardarMoneda.Enabled = false;
                        return;
                    }

                    EsEdicion = true;
                    IdMoneda = id;

                    btnGuardarMoneda.Text = "Actualizar";
                    CargarDatosMoneda(id);
                }
                else
                {
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.CREAR))
                    {
                        MostrarMensaje("No tiene permisos para crear.", true);
                        btnGuardarMoneda.Enabled = false;
                        return;
                    }

                    EsEdicion = false;
                    btnGuardarMoneda.Text = "Guardar";
                }
            }
        }

        private bool EsEdicion
        {
            get => ViewState["EsEdicion"] != null && (bool)ViewState["EsEdicion"];
            set => ViewState["EsEdicion"] = value;
        }

        private int IdMoneda
        {
            get => ViewState["IdMoneda"] != null ? (int)ViewState["IdMoneda"] : 0;
            set => ViewState["IdMoneda"] = value;
        }
        private void CargarDatosMoneda(int id)
        {
            try
            {
                GestorErroresUtils.Ejecutar(() =>
                {
                    var moneda = monedaController.ObtenerMonedaPorId(id);

                    if (moneda != null)
                    {
                        txtMoneda.Text = moneda.Moneda;
                    }
                    else
                    {
                        MostrarMensaje("La moneda no fue encontrada.", true);
                    }
                }, MostrarMensaje);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los datos de la moneda: " + ex.Message, true);
            }
        }

        protected void btnGuardarMoneda_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            GestorErroresUtils.Ejecutar(() =>
            {
                if (EsEdicion)
                {
                    var monedaActualizada = new CatalogoMonedaClass
                    {
                        IdMoneda = IdMoneda,
                        Moneda = txtMoneda.Text.Trim(),
                    };

                    int resultado = monedaController.ActualizarMoneda(monedaActualizada);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Moneda actualizada correctamente.",
                         "La moneda ya existe."
                    );
                }
                else
                {
                    var nuevaMoneda = new CatalogoMonedaClass
                    {
                        Moneda = txtMoneda.Text.Trim(),
                    };

                    int resultado = monedaController.InsertarMoneda(nuevaMoneda);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Moneda guardada correctamente.",
                         "La moneda ya existe."
                    );
                }

            }, MostrarMensaje);
        }

        private void regresarAlListado()
        {
            Response.Redirect("ListarMonedasForm.aspx");
            Context.ApplicationInstance.CompleteRequest();
        }

        private void MostrarMensaje(string mensaje, bool esError = false)
        {
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = "alert " + (esError ? "alert-danger" : "alert-success");
        }
    }
}
