<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="InsertarImpuestoForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Impuestos.InsertarImpuestoForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarImpuesto" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Impuestos/ListarImpuestosForm.aspx"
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
        <div class="section-title">Nuevo Impuesto</div>

        <div class="form-group">
            <label for="txtImpuesto">Porcentaje de Impuesto</label>
            <asp:TextBox ID="txtImpuesto" runat="server" CssClass="form-control" placeholder="Ej: 0.1300" />

            <asp:RequiredFieldValidator
                ID="rfvImpuesto"
                runat="server"
                ControlToValidate="txtImpuesto"
                ErrorMessage="El campo Impuesto es obligatorio."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgImpuesto" />

            <asp:RegularExpressionValidator
                ID="revImpuesto"
                runat="server"
                ControlToValidate="txtImpuesto"
                ValidationExpression="^\d{1,2}(\.\d{1,4})?$"
                ErrorMessage="Ingrese un valor válido (máximo 2 enteros y 4 decimales, ej: 13.0000)."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgImpuesto" />

            <asp:RangeValidator
                ID="rvImpuesto"
                runat="server"
                ControlToValidate="txtImpuesto"
                MinimumValue="0"
                MaximumValue="99.9999"
                Type="Double"
                ErrorMessage="El impuesto debe estar entre 0 y 99.9999."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgImpuesto" />
        </div>

        <div class="form-section form-section-right">
            <asp:Button ID="btnGuardarImpuesto" runat="server"
                Text="Guardar"
                CssClass="btn btn-primary"
                ValidationGroup="vgImpuesto"
                OnClick="btnGuardarImpuesto_Click" />
        </div>
    </div>


</asp:Content>
