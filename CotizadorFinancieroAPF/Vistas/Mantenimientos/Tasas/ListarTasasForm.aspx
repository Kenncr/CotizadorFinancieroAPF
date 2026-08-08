<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarTasasForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Tasas.ListarTasasForm" %>



<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkRegresar" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Tasas/InsertarTasaForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de Tasas</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="TasasGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="TasasGridView_RowCommand" OnRowDataBound="TasasGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdTasa" HeaderText="ID" />
                <asp:BoundField DataField="TasaValor" HeaderText="Valor de la tasa" />
                <asp:BoundField DataField="NombreProducto" HeaderText="Producto" />
                <asp:BoundField DataField="NombrePlazo" HeaderText="Plazo" />

                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdTasa") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdTasa") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
