using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Roles
{
    public partial class InsertarRolForm : System.Web.UI.Page
    {
        private PermisosController permisosController = new PermisosController();
        private RolController rolController = new RolController();
        private UsuarioController usuarioController = new UsuarioController();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (int.TryParse(Request.QueryString["id"], out int id))
                {

                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ACTUALIZAR))
                    {
                        MostrarMensaje("No tiene permisos para editar.", true);
                        btnGuardarRol.Enabled = false;
                        return;
                    }

                    EsEdicion = true;
                    IdRol = id;

                    btnGuardarRol.Text = "Actualizar";
                    CargarDatosRol(id);

                    cargarPermisos();
                }
                else
                {
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.CREAR))
                    {
                        MostrarMensaje("No tiene permisos para crear.", true);
                        btnGuardarRol.Enabled = false;
                        return;
                    }

                    EsEdicion = false;
                    btnGuardarRol.Text = "Guardar";

                    cargarPermisos();
                }
            }
        }

        private bool EsEdicion
        {
            get => ViewState["EsEdicion"] != null && (bool)ViewState["EsEdicion"];
            set => ViewState["EsEdicion"] = value;
        }

        private int IdRol
        {
            get => ViewState["IdRol"] != null ? (int)ViewState["IdRol"] : 0;
            set => ViewState["IdRol"] = value;
        }

        private void cargarPermisos()
        {
            try
            {
                List<CatalogoPermisosClass> permisos = permisosController.ListarPermisos(UsuarioSesionUtils.IdUsuario);

                chkListPermisos.DataSource = permisos;
                chkListPermisos.DataTextField = "Permiso";
                chkListPermisos.DataValueField = "IdPermiso";
                chkListPermisos.DataBind();
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los permisos: " + ex.Message, true);
            }
        }

        private void CargarDatosRol(int id)
        {
            try
            {
                GestorErroresUtils.Ejecutar(() =>
                {
                    var rol = rolController.ObtenerRolPorId(id);

                    if (rol != null)
                    {
                        txtRol.Text = rol.Rol;
                        // Aquí podrías cargar los permisos asociados al rol si tienes un SP para ello
                    }
                    else
                    {
                        MostrarMensaje("El rol no fue encontrado.", true);
                    }
                }, MostrarMensaje);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los datos del rol: " + ex.Message, true);
            }
        }

        protected void btnGuardarRol_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            GestorErroresUtils.Ejecutar(() =>
            {
                if (EsEdicion)
                {
                    var rolActualizado = new CatalogoRolClass
                    {
                        IdRol = IdRol,
                        Rol = txtRol.Text.Trim(),
                        Permisos = ObtenerPermisosSeleccionados()
                    };

                    int resultado = rolController.ActualizarRol(rolActualizado);

                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        RegresarAlListado,
                        "Rol actualizado correctamente.",
                        "El rol ya existe."
                    );
                }
                else
                {
                    string rol = txtRol.Text.Trim();
                    string permisos = string.Join(",", ObtenerPermisosSeleccionados());

                    if (ObtenerPermisosSeleccionados().Count == 0)
                    {
                        MostrarMensaje("Debe seleccionar al menos un permiso.", true);
                        return;
                    }

                    int resultado = rolController.Insertar(rol, permisos);

                    GestorErroresUtils.ManejarResultadoSP(
                        resultado,
                        MostrarMensaje,
                        () =>
                        {
                            LimpiarFormulario();
                        },
                        "Rol insertado correctamente.",
                        "El rol ya existe."
                    );
                }
            }, MostrarMensaje);
        }

        private List<string> ObtenerPermisosSeleccionados()
        {
            List<string> permisosSeleccionados = new List<string>();

            foreach (ListItem item in chkListPermisos.Items)
            {
                if (item.Selected)
                {
                    permisosSeleccionados.Add(item.Text);
                }
            }

            return permisosSeleccionados;
        }

        protected void cvPermisos_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = chkListPermisos.SelectedIndex >= 0;
        }

        private void MostrarMensaje(string mensaje, bool esError)
        {
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = esError ? "alert alert-danger" : "alert alert-success";
        }

        private void RegresarAlListado()
        {
            Response.Redirect("~/Vistas/Mantenimientos/Roles/ListarRolesForm.aspx");
        }

        private void LimpiarFormulario()
        {
            txtRol.Text = string.Empty;
            foreach (ListItem item in chkListPermisos.Items)
            {
                item.Selected = false;
            }
        }
    }
}