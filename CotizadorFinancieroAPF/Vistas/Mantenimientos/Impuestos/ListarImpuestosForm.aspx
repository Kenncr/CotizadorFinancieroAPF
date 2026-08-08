<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarImpuestosForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Impuestos.ListarImpuestosForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarImpuesto" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Impuestos/InsertarImpuestoForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de impuestos</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="ImpuestosGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="ImpuestosGridView_RowCommand" OnRowDataBound="ImpuestosGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdImpuesto" HeaderText="ID" />
                <asp:BoundField DataField="Impuesto" HeaderText="Impuesto" />


                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdImpuesto") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdImpuesto") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
