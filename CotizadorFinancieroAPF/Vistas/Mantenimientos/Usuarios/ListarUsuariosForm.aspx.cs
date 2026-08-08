using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Utilidades;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Usuarios
{   
    public partial class ListarUsuarioForm : System.Web.UI.Page
    {

        UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
        {

            if (!IsPostBack)
            {
                try
                {
                    cargarUsuarios();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar los usuarios: " + ex.Message, true);
                }

            }


        }

        private void cargarUsuarios()
        {
            UsuariosGridView.DataSource = usuarioController.ListarUsuarios(UsuarioSesionUtils.IdUsuario);
            UsuariosGridView.DataBind();
        }

        protected void UsuariosGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarUsuarioForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idUsuario = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idUsuario);
            }
        }

        protected void UsuariosGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idUsuario)
        {
            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = usuarioController.CambiarEstadoUsuario(idUsuario);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarUsuarios(),
                        "Estado del usuario actualizado correctamente.",
                        "El usuario ya existe.",
                        "Ocurrió un error al actualizar el estado del usuario."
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