<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarRolesForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Roles.ListarRolesForm" %>


<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarRol" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Roles/InsertarRolForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de Roles</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="RolesGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="RolesGridView_RowCommand" OnRowDataBound="RolesGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdRol" HeaderText="ID" />
                <asp:BoundField DataField="Rol" HeaderText="Rol" />


                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdRol") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdRol") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
