<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarPlazosForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Plazos.ListarPlazosForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarPlazo" runat="server"
            NavigateUrl="~/Vistas/Mantenimientos/Plazos/InsertarPlazoForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de plazos</div>

        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="PlazosGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="PlazosGridView_RowCommand" OnRowDataBound="PlazosGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdPlazo" HeaderText="ID" />
                <asp:BoundField DataField="Plazo" HeaderText="Plazo" />
                <asp:BoundField DataField="UnidadPlazo" HeaderText="Cantidad" />



                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="EditarButton" runat="server" Text="Editar" CommandName="Editar" CommandArgument='<%# Eval("IdPlazo") %>' CssClass="btn btn-primary btn-sm" />
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado" CommandArgument='<%# Eval("IdPlazo") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
