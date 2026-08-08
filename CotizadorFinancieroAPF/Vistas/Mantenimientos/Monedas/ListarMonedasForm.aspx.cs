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
    public partial class ListarMonedasForm : System.Web.UI.Page
    {

        MonedaController monedaController = new MonedaController();
        UsuarioController usuarioController = new UsuarioController();
        protected void Page_Load(object sender, EventArgs e)
        {
          
            if (!IsPostBack)
            {
                try
                {
                    cargarMonedas();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar las monedas: " + ex.Message, true);
                }
            }
        }

        public void cargarMonedas()
        {
            MonedasGridView.DataSource = monedaController.ListarMonedas(UsuarioSesionUtils.IdUsuario);
            MonedasGridView.DataBind();
        }

        protected void MonedasGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarMonedaForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idMoneda = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idMoneda);
            }
        }

        protected void MonedasGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idMoneda)
        {


            if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ELIMINAR))
            {
                MostrarMensaje("No tiene permiso para cambiar el estado del producto.", true);
                return;
            }


            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = monedaController.CambiarEstadoMoneda(idMoneda);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarMonedas(),
                        "Estado de la moneda actualizado correctamente.",
                        "La moneda ya existe.",
                        "Ocurrió un error al actualizar el estado de la moneda."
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