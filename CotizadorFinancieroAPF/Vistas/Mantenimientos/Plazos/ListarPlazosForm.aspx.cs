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
    public partial class ListarPlazosForm : System.Web.UI.Page
    {

        UsuarioController usuarioController = new UsuarioController();
        PlazoController plazoController = new PlazoController();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {

                try
                {
                    cargarPlazos();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar los plazos: " + ex.Message, true);
                }
            }

        }


        public void cargarPlazos()
        {
            PlazosGridView.DataSource = plazoController.ListarPlazos(UsuarioSesionUtils.IdUsuario);
            PlazosGridView.DataBind();
        }

        protected void PlazosGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarPlazoForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idPlazo = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idPlazo);
            }
        }

        protected void PlazosGridView_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                dynamic registro = e.Row.DataItem;
                bool estado = registro.Estado;

                Button btnCambiarEstado = e.Row.FindControl("CambiarEstadoButton") as Button;
                if (btnCambiarEstado != null)
                {
                    if (estado)
                    {
                        btnCambiarEstado.Text = "Desactivar";
                        btnCambiarEstado.CssClass = "btn btn-danger btn-sm";
                    }
                    else
                    {
                        btnCambiarEstado.Text = "Activar";
                        btnCambiarEstado.CssClass = "btn btn-success btn-sm";
                    }
                }
            }
        }

        private void ManejarCambiarEstado(int idPlazo)
        {


            if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ELIMINAR))
            {
                MostrarMensaje("No tiene permiso para cambiar el estado del producto.", true);
                return;
            }


            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = plazoController.CambiarEstadoPlazo(idPlazo);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarPlazos(),
                        "Estado del plazo actualizado correctamente.",
                        "El plazo ya existe.",
                        "Ocurrió un error al actualizar el estado del plazo."
                    );
                },
                MostrarMensaje
            );
        }

        private void MostrarMensaje(string mensaje, bool esError = false)
        {
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = "alert " + (esError ? "alert-danger" : "alert-success");
        }

    }
}