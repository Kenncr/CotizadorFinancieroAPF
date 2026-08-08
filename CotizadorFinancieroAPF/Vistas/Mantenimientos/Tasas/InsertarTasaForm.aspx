<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="InsertarTasaForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Tasas.InsertarTasaForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <%@ Register Src="~/Vistas/Cotizador/SelectorPlazosForm.ascx"
        TagPrefix="uc"
        TagName="SelectorPlazosForm" %>

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkRegresar" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Tasas/ListarTasasForm.aspx"
            CssClass="btn btn-primary">
            Regresar
        </asp:HyperLink>
    </div>

    <asp:ScriptManager ID="ScriptManager1" runat="server" />

    <div class="form-section">
        <div class="section-title">Nueva Tasa</div>

        <%-- Producto --%>
       <%-- Producto --%>
        <div class="form-group">
            <label for="ddlProducto">Producto</label>
            <asp:DropDownList ID="ddlProducto" runat="server" CssClass="form-control">
            </asp:DropDownList>

            <asp:RequiredFieldValidator
                ID="rfvProducto"
                runat="server"
                ControlToValidate="ddlProducto"
                InitialValue="0"
                ErrorMessage="Debe seleccionar un producto."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgTasa" />
        </div>

      <%-- Plazo --%>
        <div class="form-group">
            <asp:Label runat="server" CssClass="field-label required" Text="Plazo:" />
            <asp:TextBox ID="txtPlazo" runat="server"
                CssClass="form-control readonly-field"
                ReadOnly="true"
                placeholder="Sin plazo seleccionado" />
            <asp:Button ID="btnSeleccionarPlazo" runat="server"
                Text="Seleccionar plazo"
                CssClass="btn btn-primary"
                OnClick="btnSeleccionarPlazo_Click" 
                CausesValidation="false" />  

            <asp:RequiredFieldValidator
                ID="rfvPlazo"
                ControlToValidate="txtPlazo"
                ErrorMessage="Debe seleccionar un plazo"
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgTasa"  
                runat="server" />
        </div>

        <%-- Tasa --%>
        <%-- Tasa --%>
  <div class="form-group">
      <label for="txtTasaValor">Tasa (%)</label>
      <asp:TextBox ID="txtTasaValor" runat="server" CssClass="form-control" placeholder="Ej: 12.5000" />

      <asp:RequiredFieldValidator
          ID="rfvTasaValor"
          runat="server"
          ControlToValidate="txtTasaValor"
          ErrorMessage="El campo Tasa es obligatorio."
          CssClass="text-danger"
          Display="Dynamic"
          ValidationGroup="vgTasa" />

      <asp:RegularExpressionValidator
          ID="revTasaValor"
          runat="server"
          ControlToValidate="txtTasaValor"
          ValidationExpression="^\d{1,2}(\.\d{1,4})?$"
          ErrorMessage="Ingrese un valor válido (máximo 2 enteros y 4 decimales, ej: 12.5000)."
          CssClass="text-danger"
          Display="Dynamic"
          ValidationGroup="vgTasa" />

  <asp:RangeValidator
          ID="rvTasaValor"
          runat="server"
          ControlToValidate="txtTasaValor"
          MinimumValue="0"
          MaximumValue="99,9999"
          Type="Double"
          ErrorMessage="La tasa debe estar entre 0 y 99.9999."
          CssClass="text-danger"
          Display="Dynamic"
          ValidationGroup="vgTasa" />

  </div>

        <div class="form-section form-section-right">
    <asp:Button ID="btnGuardarTasa" runat="server"
        Text="Guardar"
        CssClass="btn btn-primary"
        CausesValidation="false"
        OnClick="btnGuardarTasa_Click" />
</div>

    </div>

    <!-- Mensaje de retroalimentación -->
    <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
        <asp:Label ID="lblAlerta" runat="server" />
    </asp:Panel>

    <uc:SelectorPlazosForm ID="ModalPlazos" runat="server"
        OnPlazoSeleccionado="ModalPlazos_PlazoSeleccionado" />
</asp:Content>
