<%@ Page Language="C#"  MasterPageFile="~/Vistas/PaginaMaestra.master"  AutoEventWireup="true" CodeBehind="InsertarProductoForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Productos.InsertarProductoForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkRegresarListaProducto" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Productos/ListarProductosForm.aspx"
            CssClass="btn btn-primary">
    Regresar
</asp:HyperLink>
    </div>

    <asp:ScriptManager ID="ScriptManager1" runat="server" />

    <div class="form-section">
        <div class="section-title">Nuevo Producto</div>

        <div class="form-group">
            <label for="ddlMoneda">Moneda</label>
            <asp:DropDownList ID="ddlMoneda" runat="server" CssClass="form-control">
            </asp:DropDownList>

            <asp:RequiredFieldValidator
                ID="rfvMoneda"
                runat="server"
                ControlToValidate="ddlMoneda"
                ErrorMessage="Debe seleccionar una moneda."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgProducto" />
        </div>

        <div class="form-group">
            <label for="txtNombreProducto">Nombre del Producto</label>
            <asp:TextBox ID="txtNombreProducto" runat="server" CssClass="form-control" placeholder="Ej: Cuenta de Ahorro" MaxLength="225" />

            <asp:RequiredFieldValidator
                ID="rfvNombreProducto"
                runat="server"
                ControlToValidate="txtNombreProducto"
                ErrorMessage="El campo Nombre del Producto es obligatorio."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgProducto" />

            <asp:RegularExpressionValidator
                ID="revNombreProducto"
                runat="server"
                ControlToValidate="txtNombreProducto"
                ValidationExpression="^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]{1,225}$"
                ErrorMessage="El nombre solo debe contener letras y espacios (máx. 225 caracteres)."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgProducto" />
        </div>

        <div class="form-section form-section-right">
            <asp:Button ID="btnGuardarProducto" runat="server"
                Text="Guardar"
                CssClass="btn btn-primary"
                ValidationGroup="vgProducto"
                OnClick="btnGuardarProducto_Click" />
        </div>
    </div>

    <!-- Mensaje de retroalimentación -->
    <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
        <asp:Label ID="lblAlerta" runat="server" />
    </asp:Panel>

</asp:Content>
