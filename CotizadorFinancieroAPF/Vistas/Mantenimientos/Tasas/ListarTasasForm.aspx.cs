using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Tasas
{
    public partial class ListarTasasForm : System.Web.UI.Page
    {

        TasaController tasaController = new TasaController();
        protected void Page_Load(object sender, EventArgs e)
        {

            if (!IsPostBack)
            {

                try
                {
                    cargarTasas();
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarMensaje(ex.Message, true);
                }
                catch (Exception ex)
                {
                    MostrarMensaje("Error al cargar las tasas: " + ex.Message, true);
                }
            }
        }
        private void cargarTasas()
        {
            TasasGridView.DataSource = tasaController.ListarTasas(UsuarioSesionUtils.IdUsuario);
            TasasGridView.DataBind();
        }

        protected void TasasGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Editar")
            {
                int id = int.Parse(e.CommandArgument.ToString());
                Response.Redirect($"InsertarTasaForm.aspx?id={id}");
            }

            if (e.CommandName == "CambiarEstado")
            {
                int idTasa = Convert.ToInt32(e.CommandArgument);
                ManejarCambiarEstado(idTasa);
            }
        }

        protected void TasasGridView_RowDataBound(object sender, GridViewRowEventArgs e)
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

        private void ManejarCambiarEstado(int idTasa)
        {
            GestorErroresUtils.Ejecutar(
                () =>
                {
                    int resultado = tasaController.CambiarEstadoTasa(idTasa);
                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () => cargarTasas(),
                        "Estado de la tasa actualizado correctamente.",
                        "La tasa ya existe.",
                        "Ocurrió un error al actualizar el estado de la tasa."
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