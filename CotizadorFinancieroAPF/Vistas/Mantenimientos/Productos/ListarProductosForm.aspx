<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarProductosForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Productos.ListarProductosForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarProducto" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Productos/InsertarProductoForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>
    <div class="form-section">

        <div class="section-title">Listado de productos</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>


        <asp:GridView ID="ProductosGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="ProductosGridView_RowCommand" OnRowDataBound="ProductosGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdProducto" HeaderText="ID" />
                <asp:BoundField DataField="Nombre" HeaderText="Producto" />
                <asp:BoundField DataField="Moneda" HeaderText="Moneda" />


                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdProducto") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdProducto") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
