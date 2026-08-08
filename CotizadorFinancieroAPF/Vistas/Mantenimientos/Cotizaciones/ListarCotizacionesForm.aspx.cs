using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Cotizaciones
{
    public partial class ListarCotizaciones : System.Web.UI.Page
    {

        CotizacionController cotizacionController = new CotizacionController();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {

                try
                {
                    cargarCotizaciones();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar las cotizaciones: " + ex.Message, true);
                }
            }
        }

        public void cargarCotizaciones()
        {
            CotizacionesGridView.DataSource = cotizacionController.ListarCotizaciones(UsuarioSesionUtils.IdUsuario);
            CotizacionesGridView.DataBind();
        }

        protected void CotizacionesGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarCotizacionForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idCotizacion = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idCotizacion);
            }
        }

        protected void CotizacionesGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idCotizacion)
        {
            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = cotizacionController.CambiarEstadoCotizacion(idCotizacion);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarCotizaciones(),
                        "Estado de la cotización actualizado correctamente.",
                        "La cotización ya existe.",
                        "Ocurrió un error al actualizar el estado de la cotización."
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