<%@ Page Language="C#"  MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="InsertarRolForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Roles.InsertarRolForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkRegresar" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Roles/ListarRolesForm.aspx"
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
        <div class="section-title">
            <asp:Label ID="lblTitulo" runat="server" Text="Nuevo Rol" />
        </div>

        <!-- Campo de Nombre del Rol -->
        <div class="form-group">
            <label for="txtRol">Nombre del Rol</label>
            <asp:TextBox ID="txtRol" runat="server" CssClass="form-control" placeholder="Ej: ADMINISTRADOR" MaxLength="225" />

            <asp:RequiredFieldValidator
                ID="rfvRol"
                runat="server"
                ControlToValidate="txtRol"
                ErrorMessage="El campo Rol es obligatorio."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgRol" />

            <asp:RegularExpressionValidator
                ID="revRol"
                runat="server"
                ControlToValidate="txtRol"
                ValidationExpression="^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]{1,225}$"
                ErrorMessage="El rol solo debe contener letras y espacios (máx. 225 caracteres)."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgRol" />
        </div>

        <!-- Selección de Permisos -->
        <div class="form-group">
            <label>Permisos</label>
            <asp:CheckBoxList ID="chkListPermisos" runat="server" CssClass="checkbox-list">
            </asp:CheckBoxList>

            <asp:CustomValidator
                ID="cvPermisos"
                runat="server"
                ErrorMessage="Debe seleccionar al menos un permiso."
                CssClass="text-danger"
                Display="Dynamic"
                ValidationGroup="vgRol"
                OnServerValidate="cvPermisos_ServerValidate" />
        </div>

        <!-- Botón Guardar -->
        <div class="form-section form-section-right">
            <asp:Button ID="btnGuardarRol" runat="server"
                Text="Guardar"
                CssClass="btn btn-primary"
                ValidationGroup="vgRol"
                OnClick="btnGuardarRol_Click" />
        </div>
    </div>

</asp:Content>
