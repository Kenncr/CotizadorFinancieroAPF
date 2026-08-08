using System;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas
{
    public partial class PaginaInicial : System.Web.UI.Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            // Verificar si el usuario está logueado
            if (!UsuarioSesionUtils.EstaLogueado)
            {
                Response.Redirect("~/Vistas/Seguridad/LoginForm.aspx");
                return;
            }
        }

    }
}