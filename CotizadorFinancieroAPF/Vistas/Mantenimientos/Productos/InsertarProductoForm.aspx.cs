using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Productos
{
    public partial class InsertarProductoForm : System.Web.UI.Page
    {
        MonedaController monedaController = new MonedaController();
        ProductoController productoController = new ProductoController();
        UsuarioController usuarioController = new UsuarioController();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
             

                if (int.TryParse(Request.QueryString["id"], out int id))
                {

                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.ACTUALIZAR))
                    {
                        MostrarMensaje("No tiene permisos para editar.", true);
                        btnGuardarProducto.Enabled = false;
                        return;
                    }

                    EsEdicion = true;
                    IdProducto = id;

                    btnGuardarProducto.Text = "Actualizar";
                    CargarDatosProducto(id);

                    cargarddlMonedas();
                }
                else
                {
                    if (!usuarioController.TienePermiso(UsuarioSesionUtils.IdUsuario, PermisosClass.CREAR))
                    {
                        MostrarMensaje("No tiene permisos para crear.", true);
                        btnGuardarProducto.Enabled = false;
                        return;
                    }

                    EsEdicion = false;
                    btnGuardarProducto.Text = "Guardar";

                    cargarddlMonedas();
                }
            }
        }

        private bool EsEdicion
        {
            get => ViewState["EsEdicion"] != null && (bool)ViewState["EsEdicion"];
            set => ViewState["EsEdicion"] = value;
        }

        private int IdProducto
        {
            get => ViewState["IdProducto"] != null ? (int)ViewState["IdProducto"] : 0;
            set => ViewState["IdProducto"] = value;
        }

        private void cargarddlMonedas()
        {
            ddlMoneda.DataSource = monedaController.ListarMonedas(UsuarioSesionUtils.IdUsuario);
            ddlMoneda.DataTextField = "Moneda";      // propiedad de CatalogoMonedaClass
            ddlMoneda.DataValueField = "IdMoneda";   // propiedad de CatalogoMonedaClass
            ddlMoneda.DataBind();

            ddlMoneda.Items.Insert(0, new ListItem("— Seleccione una moneda —", ""));
        }

        private void CargarDatosProducto(int id)
        {
            try
            {
                GestorErroresUtils.Ejecutar(() =>
                {
                    var producto = productoController.ObtenerProductoPorId(id);

                    if (producto != null)
                    {
                        txtNombreProducto.Text = producto.Nombre;
                        ddlMoneda.SelectedValue = producto.IdMoneda.ToString();
                    }
                    else
                    {
                        MostrarMensaje("El producto no fue encontrado.", true);
                    }
                }, MostrarMensaje);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al cargar los datos del producto: " + ex.Message, true);
            }
        }

        protected void btnGuardarProducto_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            GestorErroresUtils.Ejecutar(() =>
            {
                if (EsEdicion)
                {
                    var productoActualizado = new ProductoClass
                    {
                        IdProducto = IdProducto,
                        IdMoneda = int.Parse(ddlMoneda.SelectedValue),
                        Nombre = txtNombreProducto.Text.Trim(),
                    };

                    int resultado = productoController.ActualizarProducto(productoActualizado);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Producto actualizado correctamente.",
                         "El producto ya existe."
                    );
                }
                else
                {
                    var nuevoProducto = new ProductoClass
                    {
                        IdMoneda = int.Parse(ddlMoneda.SelectedValue),
                        Nombre = txtNombreProducto.Text.Trim(),
                    };

                    int resultado = productoController.InsertarProducto(nuevoProducto);

                    GestorErroresUtils.ManejarResultadoSP(
                         resultado,
                         MostrarMensaje,
                         regresarAlListado,
                         "Producto guardado correctamente.",
                         "El producto ya existe."
                    );
                }

            }, MostrarMensaje);
        }

        private void regresarAlListado()
        {
            Response.Redirect("ListarProductosForm.aspx");
            Context.ApplicationInstance.CompleteRequest();
        }

        private void MostrarMensaje(string mensaje, bool esError = false)
        {
            pnlAlerta.Visible = true;
            lblAlerta.Text = mensaje;
            pnlAlerta.CssClass = "alert " + (esError ? "alert-danger" : "alert-success");
        }
    }
}
