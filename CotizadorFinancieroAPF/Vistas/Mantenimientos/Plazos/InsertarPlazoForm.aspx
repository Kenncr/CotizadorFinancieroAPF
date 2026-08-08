<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="InsertarPlazoForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Plazos.InsertarPlazosForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkRegresarListaPlazo" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Plazos/ListarPlazosForm.aspx"
            CssClass="btn btn-primary">
    Regresar
</asp:HyperLink>
    </div>

    <asp:ScriptManager ID="ScriptManager1" runat="server" />

    <div class="form-section">
        <div class="section-title">Nuevo Plazo</div>

        <div class="form-group">
            <label for="txtPlazo">Número de Plazo</label>
            <asp:TextBox ID="txtPlazo" runat="server" CssClass="form-control" placeholder="Ej: 6" />

            <asp:RequiredFieldValidator
                ID="rfvPlazo"
                runat="server"
                ControlToValidate="txtPlazo"
                ErrorMessage="El campo Plazo es obligatorio."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgPlazo" />

            <asp:RegularExpressionValidator
                ID="revPlazo"
                runat="server"
                ControlToValidate="txtPlazo"
                ValidationExpression="^\d{1,3}$"
                ErrorMessage="El plazo debe ser un número entre 1 y 999."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgPlazo" />
        </div>

        <div class="form-group">
            <label for="ddlUnidad">Unidad de Tiempo</label>
            <asp:DropDownList ID="ddlUnidad" runat="server" CssClass="form-control">
                <asp:ListItem Text="— Seleccione una unidad —" Value="" />
                <asp:ListItem Text="Días (D)" Value="D" />
                <asp:ListItem Text="Meses (M)" Value="M" />
            </asp:DropDownList>

            <asp:RequiredFieldValidator
                ID="rfvUnidad"
                runat="server"
                ControlToValidate="ddlUnidad"
                ErrorMessage="Debe seleccionar una unidad de tiempo."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgPlazo" />
        </div>

        <div class="form-section form-section-right">
            <asp:Button ID="btnGuardarPlazo" runat="server"
                Text="Guardar"
                CssClass="btn btn-primary"
                ValidationGroup="vgPlazo"
                OnClick="btnGuardarPlazo_Click" />
        </div>
    </div>

    <!-- Mensaje de retroalimentación -->
    <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
        <asp:Label ID="lblAlerta" runat="server" />
    </asp:Panel>


</asp:Content>
