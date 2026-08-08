<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Menu.ascx.cs" Inherits="CotizadorFinancieroAPF.Vistas.Menu" %>

<link href="../Estilos/CotizadorEstilos.css" rel="stylesheet" />

<div class="sidebar">

    <asp:Menu ID="menuPrincipal"
        runat="server"
        Orientation="Vertical"
        CssClass="menuSidebar">

        <Items>

            <asp:MenuItem Text="Inicio" NavigateUrl="~/Vistas/PaginaInicial.aspx" />
            <asp:MenuItem Text="Cotizador" NavigateUrl="~/Vistas/Cotizador/CotizadorForm.aspx" />
        </Items>

    </asp:Menu>

    <div class="menu-separator">
        <span>Gestión</span>
    </div>

    <asp:Menu ID="menuGestion"
        runat="server"
        Orientation="Vertical"
        CssClass="menuSidebar">
        <Items>
            <asp:MenuItem Text="Cotizaciones" NavigateUrl="~/Vistas/Mantenimientos/Cotizaciones/ListarCotizacionesForm.aspx" />
            <asp:MenuItem Text="Usuarios" NavigateUrl="~/Vistas/Mantenimientos/Usuarios/ListarUsuariosForm.aspx" />
            <asp:MenuItem Text="Productos" NavigateUrl="~/Vistas/Mantenimientos/Productos/ListarProductosForm.aspx" />
            <asp:MenuItem Text="Tasas" NavigateUrl="~/Vistas/Mantenimientos/Tasas/ListarTasasForm.aspx" />
        </Items>
    </asp:Menu>


    <div class="menu-separator">
        <span>Catálogos</span>
    </div>

    <asp:Menu ID="menuCatalogos"
        runat="server"
        Orientation="Vertical"
        CssClass="menuSidebar">
        <Items>
            <asp:MenuItem Text="Plazos" NavigateUrl="~/Vistas/Mantenimientos/Plazos/ListarPlazosForm.aspx" />
            <asp:MenuItem Text="Monedas" NavigateUrl="~/Vistas/Mantenimientos/Monedas/ListarMonedasForm.aspx" />
            <asp:MenuItem Text="Impuestos" NavigateUrl="~/Vistas/Mantenimientos/Impuestos/ListarImpuestosForm.aspx" />
          
        </Items>
    </asp:Menu>

    <div class="menu-separator">
        <span>Seguridad</span>
    </div>

    <asp:Menu ID="menuSeguridad"
        runat="server"
        Orientation="Vertical"
        CssClass="menuSidebar">
        <Items>
            <asp:MenuItem Text="Roles" NavigateUrl="~/Vistas/Mantenimientos/Roles/ListarRolesForm.aspx" />
        </Items>
    </asp:Menu>
</div>
