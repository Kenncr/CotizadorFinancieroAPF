using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas
{
    public partial class RegistroForm : System.Web.UI.Page
    {

        UsuarioController usuarioController = new UsuarioController();


        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            GestorErroresUtils.Ejecutar(() =>
            {
                UsuarioClass nuevo = new UsuarioClass
                {
                    Nombre = txtNuevoUsuario.Text.Trim(),
                    Contrasena = txtRegPass.Text.Trim(),
                    Identificacion = txtIdentificacion.Text.Trim(),
                    Correo = txtCorreo.Text.Trim(),
                    Telefono = txtTefelono.Text.Trim()
                };

                int resultado = usuarioController.RegistrarUsuario(nuevo);

                GestorErroresUtils.ManejarResultadoSP(
                    resultado,
                    mostrarMensaje,
                    regresarAlListado,
                    "Usuario registrado correctamente.",
                    "El usuario o correo ya existe."
                );

            }, mostrarMensaje);
        }

        private void regresarAlListado()
        {
            Response.Redirect("LoginForm.aspx");
        }

        private void mostrarMensaje(string mensaje, bool esError = false)
        {
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = "alert " + (esError ? "alert-danger" : "alert-success");
        }
    }
}