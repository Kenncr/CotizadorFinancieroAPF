using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Roles
{
    public partial class ListarRolesForm : System.Web.UI.Page
    {
        UsuarioController usuarioController = new UsuarioController();
        RolController rolController = new RolController();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {

                try
                {
                    cargarRoles();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar los Roles: " + ex.Message, true);
                }
            }


        }

        public void cargarRoles()
        {
            RolesGridView.DataSource = rolController.ListarRoles(UsuarioSesionUtils.IdUsuario);
            RolesGridView.DataBind();
        }

        protected void RolesGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarRolForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idRol = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idRol);
            }
        }

        protected void RolesGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idRol)
        {


            if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ELIMINAR))
            {
                MostrarMensaje("No tiene permiso para cambiar el estado del producto.", true);
                return;
            }


            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = rolController.CambiarEstadoRol(idRol);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarRoles(),
                        "Estado del rol actualizado correctamente.",
                        "El rol ya existe.",
                        "Ocurrió un error al actualizar el estado del rol."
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