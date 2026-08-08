using CotizadorFinancieroAPF.Utilidades;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;


namespace CotizadorFinancieroAPF.Vistas
{
    public partial class Menu : UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(UsuarioSesionUtils.Rol))
                return;

            string rol = UsuarioSesionUtils.Rol.ToUpper();

            if (rol != "ADMIN")
            {
                
            }
        }

    }
}