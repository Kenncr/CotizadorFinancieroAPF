<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarMonedasForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Monedas.ListarMonedasForm" %>


<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarMoneda" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Monedas/InsertarMonedaForm.aspx"
            CssClass="btn btn-primary">
            Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de monedas</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="MonedasGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="MonedasGridView_RowCommand" OnRowDataBound="MonedasGridView_RowDataBound">
            <columns>
                <asp:BoundField DataField="IdMoneda" HeaderText="ID" />
                <asp:BoundField DataField="Moneda" HeaderText="Moneda" />


                <asp:TemplateField>
                    <itemtemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdMoneda") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdMoneda") %>' CssClass="btn btn-danger btn-sm" />
                    </itemtemplate>
                </asp:TemplateField>
            </columns>
        </asp:GridView>
    </div>

</asp:Content>
