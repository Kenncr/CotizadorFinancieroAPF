<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarUsuariosForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Usuarios.ListarUsuarioForm" %>


<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">


    <div class="form-section">

        <div class="section-title">Listado de Usuarios</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="UsuariosGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="UsuariosGridView_RowCommand" OnRowDataBound="UsuariosGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdUsuario" HeaderText="ID" />
                <asp:BoundField DataField="Identificacion" HeaderText="Identificacion" />
                <asp:BoundField DataField="Nombre" HeaderText="Nombre de Usuario" />
                <asp:BoundField DataField="Correo" HeaderText="Correo Electrónico" />
                <asp:BoundField DataField="Telefono" HeaderText="Telefono" />
                <asp:BoundField DataField="Rol" HeaderText="Rol" />
                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdUsuario") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdUsuario") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
