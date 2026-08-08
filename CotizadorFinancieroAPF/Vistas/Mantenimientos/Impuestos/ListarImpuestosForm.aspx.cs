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
    public partial class ListarImpuestosForm : System.Web.UI.Page
    {


        ImpuestoController impuestoController = new ImpuestoController();
        UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
        {
            

            if (!IsPostBack)
            {
                try
                {
                    cargarImpuestos();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar los impuestos: " + ex.Message, true);
                }

            }

        }

        public void cargarImpuestos()
        {
            ImpuestosGridView.DataSource = impuestoController.ListarImpuestos(UsuarioSesionUtils.IdUsuario);
            ImpuestosGridView.DataBind();
        }

        protected void ImpuestosGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarImpuestoForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idImpuesto = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idImpuesto);
            }
        }

        protected void ImpuestosGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idImpuesto)
        {


            if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ELIMINAR))
            {
                MostrarMensaje("No tiene permiso para cambiar el estado del producto.", true);
                return;
            }


            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = impuestoController.CambiarEstadoImpuesto(idImpuesto);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarImpuestos(),
                        "Estado del impuesto actualizado correctamente.",
                        "El impuesto ya existe.",
                        "Ocurrió un error al actualizar el estado del impuesto."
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