<%@ Page Language="C#" MasterPageFile="~/Vistas/PaginaMaestra.master" AutoEventWireup="true" CodeBehind="ListarCotizacionesForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Mantenimientos.Cotizaciones.ListarCotizaciones" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-section form-section-right">
        <asp:HyperLink ID="lnkInsertarCotizacion" runat="server"
            NavigateUrl="~/Vistas/Cotizador/CotizadorForm.aspx"
            CssClass="btn btn-primary">
    Nuevo
        </asp:HyperLink>
    </div>

    <div class="form-section">

        <div class="section-title">Listado de cotizaciones</div>


        <!-- Mensaje de retroalimentación -->
        <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
            <asp:Label ID="lblAlerta" runat="server" />
        </asp:Panel>

        <asp:GridView ID="CotizacionesGridView" runat="server" AutoGenerateColumns="False" CssClass="table" OnRowCommand="CotizacionesGridView_RowCommand" OnRowDataBound="CotizacionesGridView_RowDataBound">
            <Columns>
                <asp:BoundField DataField="IdCotizacion" HeaderText="ID" />
                <asp:BoundField DataField="NombreUsuario" HeaderText="Cotizador" />
                <asp:BoundField DataField="NombreProducto" HeaderText="Producto" />
                <asp:BoundField DataField="Plazo" HeaderText="Plazo" />
                <asp:BoundField DataField="Monto" HeaderText="Monto" DataFormatString="{0:C}" />
                <asp:BoundField DataField="InteresBruto" HeaderText="Interés" DataFormatString="{0:C}" />
                <asp:BoundField DataField="ImpuestoTotal" HeaderText="Impuesto" DataFormatString="{0:C}" />
                <asp:BoundField DataField="NetoTotal" HeaderText="Neto Total" DataFormatString="{0:C}" />
                <asp:BoundField DataField="FechaCreacion" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy}" />

                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:Button ID="CambiarEstadoButton" runat="server" Text="Eliminar" CommandName="CambiarEstado"
                            CommandArgument='<%# Eval("IdCotizacion") %>' CssClass="btn btn-danger btn-sm" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
