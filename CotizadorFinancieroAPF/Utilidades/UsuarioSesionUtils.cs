using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Utilidades
{
    public class UsuarioSesionUtils
    {
        public static UsuarioClass UsuarioActual
        {
            get
            {
                return HttpContext.Current.Session["Usuario"] as UsuarioClass;
            }
        }

        public static bool EstaLogueado
        {
            get
            {
                return UsuarioActual != null;
            }
        }

        public static int IdUsuario
        {
            get
            {
                return UsuarioActual?.IdUsuario ?? 0;
            }
        }

        public static string Nombre
        {
            get
            {
                return UsuarioActual?.Nombre ?? "";
            }
        }

        public static string Correo
        {
            get
            {
                return UsuarioActual?.Correo ?? "";
            }
        }

        public static string Rol
        {
            get
            {
                return UsuarioActual?.Rol ?? "";
            }
        }

        public static void CerrarSesion()
        {
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }
    }
}