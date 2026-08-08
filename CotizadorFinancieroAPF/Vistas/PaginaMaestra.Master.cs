using CotizadorFinancieroAPF.Utilidades;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CotizadorFinancieroAPF.Vistas
{
    public partial class PaginaMaestra : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!UsuarioSesionUtils.EstaLogueado)
            {
                Response.Redirect("~/Vistas/Seguridad/LoginForm.aspx");
                return;
            }

            if (!IsPostBack)
            {
                lblUsuario.Text = "👤 " + UsuarioSesionUtils.Nombre;
            }

			
		}

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            UsuarioSesionUtils.CerrarSesion();
            Response.Redirect("~/Vistas/Seguridad/LoginForm.aspx");
        }
    }
}