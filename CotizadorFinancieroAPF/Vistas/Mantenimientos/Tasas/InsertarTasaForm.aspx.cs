using System;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;
using CotizadorFinancieroAPF.Controladores;
using CotizadorFinancieroAPF.Modelos;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Vistas.Mantenimientos.Tasas
{
	public partial class InsertarTasaForm : Page
	{
		private readonly TasaController tasaController = new TasaController();
		private readonly ProductoController productoController = new ProductoController();

		private bool EsEdicion => !string.IsNullOrEmpty(Request.QueryString["id"]);
		private int IdTasa => EsEdicion ? int.Parse(Request.QueryString["id"]) : 0;

		// Propiedad centralizada para almacenar el ID del plazo en el ViewState
		private int IdPlazoSeleccionadoViewState
		{
			get => ViewState["IdPlazoSeleccionadoViewState"] != null ? (int)ViewState["IdPlazoSeleccionadoViewState"] : 0;
			set => ViewState["IdPlazoSeleccionadoViewState"] = value;
		}

		protected void Page_Load(object sender, EventArgs e)
		{
			if (!IsPostBack)
			{
				CargarProductos();

				if (EsEdicion)
				{
					CargarDatosEdicion();
				}
			}
		}

		private void CargarProductos()
		{
			var productos = productoController.ListarProductos();
			ddlProducto.DataSource = productos;
			ddlProducto.DataTextField = "Nombre";
			ddlProducto.DataValueField = "IdProducto";
			ddlProducto.DataBind();

			ddlProducto.Items.Insert(0, new ListItem("— Seleccione un producto —", "0"));
		}

		private void CargarDatosEdicion()
		{
			var tasa = tasaController.ObtenerTasaPorId(IdTasa);
			if (tasa != null)
			{
				ddlProducto.SelectedValue = tasa.IdProducto.ToString();
				txtPlazo.Text = tasa.NombrePlazo;
				txtTasaValor.Text = tasa.TasaValor.ToString(CultureInfo.InvariantCulture);

				// Guardamos el ID del plazo recuperado de la BD
				IdPlazoSeleccionadoViewState = tasa.IdPlazo;
			}
		}

		protected void btnSeleccionarPlazo_Click(object sender, EventArgs e)
		{
			ModalPlazos.Abrir();
		}

		protected void btnGuardarTasa_Click(object sender, EventArgs e)
		{
			// Solución al error HttpException: forzar validación del formulario
			Page.Validate();
			if (!Page.IsValid) return;

			// 1. Validar selección de Producto
			if (ddlProducto.SelectedValue == "0" || string.IsNullOrEmpty(ddlProducto.SelectedValue))
			{
				MostrarMensaje("Debe seleccionar un producto.", true);
				return;
			}

			// 2. Obtener ID del plazo usando la propiedad alineada del ViewState
			int idPlazoFinal = IdPlazoSeleccionadoViewState > 0
				? IdPlazoSeleccionadoViewState
				: ModalPlazos.IdPlazoSeleccionado;

			if (idPlazoFinal <= 0)
			{
				MostrarMensaje("Debe seleccionar un plazo válido.", true);
				return;
			}

			// 3. Convertir decimal de la tasa
			string tasaTexto = txtTasaValor.Text.Trim().Replace(',', '.');
			if (!decimal.TryParse(tasaTexto, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal tasaValor) || tasaValor <= 0)
			{
				MostrarMensaje("Ingrese una tasa válida mayor a 0.", true);
				return;
			}

			// 4. Ejecutar la persistencia en la base de datos
			GestorErroresUtils.Ejecutar(() =>
			{
				if (EsEdicion)
				{
					var tasaActualizada = new TasaClass
					{
						IdTasa = IdTasa,
						IdProducto = int.Parse(ddlProducto.SelectedValue),
						IdPlazo = idPlazoFinal,
						TasaValor = tasaValor,
					};

					int resultado = tasaController.ActualizarTasa(tasaActualizada);

					GestorErroresUtils.ManejarResultadoSP(
						 resultado,
						 MostrarMensaje,
						 regresarAlListado,
						 "Tasa actualizada correctamente.",
						 "La tasa ya existe."
					);
				}
				else
				{
					var nuevaTasa = new TasaClass
					{
						IdProducto = int.Parse(ddlProducto.SelectedValue),
						IdPlazo = idPlazoFinal,
						TasaValor = tasaValor,
					};


					int resultado = tasaController.InsertarTasa(nuevaTasa);

					GestorErroresUtils.ManejarResultadoSP(
						 resultado,
						 MostrarMensaje,
						 regresarAlListado,
						 "Tasa guardada correctamente.",
						 "La tasa ya existe."
					);
				}

			}, MostrarMensaje);
		}

		protected void ModalPlazos_PlazoSeleccionado(object sender, EventArgs e)
		{
			txtPlazo.Text = ModalPlazos.TextoPlazo;
			IdPlazoSeleccionadoViewState = ModalPlazos.IdPlazoSeleccionado;
		}

		private void MostrarMensaje(string mensaje, bool esError)
		{
			pnlAlerta.Visible = true;
			lblAlerta.Text = mensaje;
			pnlAlerta.CssClass = esError ? "alert alert-danger" : "alert alert-success";
		}

		private void regresarAlListado()
		{
			Response.Redirect("~/Vistas/Mantenimientos/Tasas/ListarTasasForm.aspx");
		}
	}
}
