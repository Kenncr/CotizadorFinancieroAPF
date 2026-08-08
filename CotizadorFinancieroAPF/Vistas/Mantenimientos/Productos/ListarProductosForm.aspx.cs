using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Productos
{
    public partial class ListarProductosForm : System.Web.UI.Page
    {


        ProductoController productoController = new ProductoController();
        UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
        {

            if (!IsPostBack)
            {

                try
                {
                    cargarProductos();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar los productos: " + ex.Message, true);
                }
            }
        }

        public void cargarProductos()
        {
            ProductosGridView.DataSource = productoController.ListarProductos(UsuarioSesionUtils.IdUsuario);
            ProductosGridView.DataBind();
        }

        protected void ProductosGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarProductoForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idProducto = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idProducto);
            }
        }

        protected void ProductosGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idProducto)
        {

            if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ELIMINAR))
            {
                MostrarMensaje("No tiene permiso para cambiar el estado del producto.", true);
                return;
            }

            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = productoController.CambiarEstadoProducto(idProducto);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarProductos(),
                        "Estado del producto actualizado correctamente.",
                        "El producto ya existe.",
                        "Ocurrió un error al actualizar el estado del producto."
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