using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Impuestos
{
    public partial class InsertarImpuestoForm : System.Web.UI.Page
    {
        ImpuestoController impuestoController = new ImpuestoController();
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
                        btnGuardarImpuesto.Enabled = false;
                        return;
                    }

                    EsEdicion = true;
                    IdImpuesto = id;

                    btnGuardarImpuesto.Text = "Actualizar";
                    CargarDatosImpuesto(id);
                }
                else
                {
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.CREAR))
                    {
                        MostrarMensaje("No tiene permisos para crear.", true);
                        btnGuardarImpuesto.Enabled = false;
                        return;
                    }

                    EsEdicion = false;
                    btnGuardarImpuesto.Text = "Guardar";
                }
            }
        }

        private bool EsEdicion
        {
            get => ViewState["EsEdicion"] != null && (bool)ViewState["EsEdicion"];
            set => ViewState["EsEdicion"] = value;
        }

        private int IdImpuesto
        {
            get => ViewState["IdImpuesto"] != null ? (int)ViewState["IdImpuesto"] : 0;
            set => ViewState["IdImpuesto"] = value;
        }

        private void CargarDatosImpuesto(int id)
        {
            try
            {
                GestorErroresUtils.Ejecutar(() =>
                {
                    var impuesto = impuestoController.ObtenerImpuestoPorId(id);

                    if (impuesto != null)
                    {
                        txtImpuesto.Text = impuesto.Impuesto.ToString("F4");
                    }
                    else
                    {
                        MostrarMensaje("El impuesto no fue encontrado.", true);
                    }
                }, MostrarMensaje);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los datos del impuesto: " + ex.Message, true);
            }
        }

        protected void btnGuardarImpuesto_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            GestorErroresUtils.Ejecutar(() =>
            {
                if (EsEdicion)
                {
                    var impuestoActualizado = new CatalogoImpuestoClass
                    {
                        IdImpuesto = IdImpuesto,
                        Impuesto = decimal.Parse(txtImpuesto.Text.Trim()),
                    };

                    int resultado = impuestoController.ActualizarImpuesto(impuestoActualizado);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Impuesto actualizado correctamente.",
                         "El impuesto ya existe."
                    );
                }
                else
                {
                    var nuevoImpuesto = new CatalogoImpuestoClass
                    {
                        Impuesto = decimal.Parse(txtImpuesto.Text.Trim()),
                    };

                    int resultado = impuestoController.InsertarImpuesto(nuevoImpuesto);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Impuesto guardado correctamente.",
                         "El impuesto ya existe."
                    );
                }

            }, MostrarMensaje);
        }

        private void regresarAlListado()
        {
            Response.Redirect("ListarImpuestosForm.aspx", false);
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
