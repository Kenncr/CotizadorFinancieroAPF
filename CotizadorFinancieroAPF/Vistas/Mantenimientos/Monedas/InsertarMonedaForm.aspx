<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="InsertarMonedaForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Monedas.InsertarMonedaForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarImpuesto" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Monedas/ListarMonedasForm.aspx"
            CssClass="btn btn-primary">
    Regresar
</asp:HyperLink>
    </div>


    <asp:ScriptManager ID="ScriptManager1" runat="server" />

    <!-- Mensaje de retroalimentación -->
    <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
        <asp:Label ID="lblAlerta" runat="server" />
    </asp:Panel>

    <div class="form-section">
        <div class="section-title">Nueva Moneda</div>

        <div class="form-group">
            <label for="txtMoneda">Nombre de la Moneda</label>
            <asp:TextBox ID="txtMoneda" runat="server" CssClass="form-control" placeholder="Ej: DÓLAR" MaxLength="225" />

            <asp:RequiredFieldValidator
                ID="rfvMoneda"
                runat="server"
                ControlToValidate="txtMoneda"
                ErrorMessage="El campo Moneda es obligatorio."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgMoneda" />

            <asp:RegularExpressionValidator
                ID="revMoneda"
                runat="server"
                ControlToValidate="txtMoneda"
                ValidationExpression="^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]{1,225}$"
                ErrorMessage="La moneda solo debe contener letras y espacios (máx. 225 caracteres)."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgMoneda" />

        </div>

        <div class="form-section form-section-right">
            <asp:Button ID="btnGuardarMoneda" runat="server"
                Text="Guardar"
                CssClass="btn btn-primary"
                ValidationGroup="vgMoneda"
                OnClick="btnGuardarMoneda_Click" />
        </div>
    </div>


</asp:Content>
