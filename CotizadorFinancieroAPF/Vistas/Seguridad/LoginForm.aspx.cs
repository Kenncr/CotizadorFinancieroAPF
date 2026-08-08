using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CotizadorFinancieroAPF.Vistas
{
	
	public partial class LoginForm : System.Web.UI.Page
	{


        UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
		{
            if (UsuarioSesionUtils.EstaLogueado)
            {
                Response.Redirect("~/Vistas/PaginaInicial.aspx");
            }
        }

        protected void btnRegistrarse_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/Vistas/Seguridad/RegistroForm.aspx");
        }


        protected void btnLogin_Click(object sender, EventArgs e)
        {
            try
            {
                string correo = txtCorreo.Text;
                string password = txtContrasenia.Text;

                UsuarioClass usuarioLogeado = usuarioController.ValidarLogin(correo, password);

                if (usuarioLogeado != null)
                {
                    // Guardar el usuario en sesión
                    Session["Usuario"] = usuarioLogeado;

                    Response.Redirect("~/Vistas/PaginaInicial.aspx");
                }
                else
                {
                    mostrarMensaje("Usuario o contraseña incorrectos.", true);
                }
            }
            catch (SqlException)
            {
                // Error de base de datos (SP, conexión, etc.)
                mostrarMensaje("Error de conexión con la base de datos. Intente más tarde.", true);
            }
            catch (Exception)
            {
                // Error general
                mostrarMensaje("Ocurrió un error inesperado. Intente nuevamente.", true);
            }
        }

        private void mostrarMensaje(string mensaje, bool esError = false)
        {
            // Se muestra un mensaje de éxito o error al usuario, dependiendo del valor de esError
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = "alert " + (esError ? "alert-danger" : "alert-success");
        }
    }
}