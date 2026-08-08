using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Plazos
{
    public partial class InsertarPlazosForm : System.Web.UI.Page
    {
        PlazoController plazoController = new PlazoController();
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
                        btnGuardarPlazo.Enabled = false;
                        return;
                    }

                    EsEdicion = true;
                    IdPlazo = id;

                    btnGuardarPlazo.Text = "Actualizar";
                    CargarDatosPlazo(id);
                }
                else
                {
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.CREAR))
                    {
                        MostrarMensaje("No tiene permisos para crear.", true);
                        btnGuardarPlazo.Enabled = false;
                        return;
                    }

                    EsEdicion = false;
                    btnGuardarPlazo.Text = "Guardar";
                }
            }
        }

        private bool EsEdicion
        {
            get => ViewState["EsEdicion"] != null && (bool)ViewState["EsEdicion"];
            set => ViewState["EsEdicion"] = value;
        }

        private int IdPlazo
        {
            get => ViewState["IdPlazo"] != null ? (int)ViewState["IdPlazo"] : 0;
            set => ViewState["IdPlazo"] = value;
        }

        private void CargarDatosPlazo(int id)
        {
            try
            {
                GestorErroresUtils.Ejecutar(() =>
                {
                    var plazo = plazoController.ObtenerPlazoPorId(id);

                    if (plazo != null)
                    {
                        txtPlazo.Text = plazo.Plazo.ToString();
                        ddlUnidad.SelectedValue = plazo.UnidadPlazo.ToString();
                    }
                    else
                    {
                        MostrarMensaje("El plazo no fue encontrado.", true);
                    }
                }, MostrarMensaje);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los datos del plazo: " + ex.Message, true);
            }
        }

        protected void btnGuardarPlazo_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            GestorErroresUtils.Ejecutar(() =>
            {
                if (EsEdicion)
                {
                    var plazoActualizado = new CatalogoPlazoClass
                    {
                        IdPlazo = IdPlazo,
                        Plazo = int.Parse(txtPlazo.Text.Trim()),
                        UnidadPlazo = char.Parse(ddlUnidad.SelectedValue),
                    };

                    int resultado = plazoController.ActualizarPlazo(plazoActualizado);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Plazo actualizado correctamente.",
                         "El plazo ya existe."
                    );
                }
                else
                {
                    var nuevoPlazo = new CatalogoPlazoClass
                    {
                        Plazo = int.Parse(txtPlazo.Text.Trim()),
                        UnidadPlazo = char.Parse(ddlUnidad.SelectedValue),
                    };

                    int resultado = plazoController.InsertarPlazo(nuevoPlazo);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Plazo guardado correctamente.",
                         "El plazo ya existe."
                    );
                }

            }, MostrarMensaje);
        }

        private void regresarAlListado()
        {
            Response.Redirect("ListarPlazosForm.aspx", false);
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
