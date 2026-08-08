<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="RegistroForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.RegistroForm" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Registro - Sistema APF</title>
    <link href="../../Estilos/LoginRegistroEstilos.css" rel="stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" />
        <div class="login-container">

            <h2>Registrarse</h2>

            
             <!-- Mensaje de retroalimentación -->
                    <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
                        <asp:Label ID="lblAlerta" runat="server" />
                    </asp:Panel>

                    <!-- ID oculto para edición -->
                    <asp:HiddenField ID="hfIdContacto" runat="server" Value="0" />


            <!-- Identificación -->
            <div class="form-group">
                <asp:Label runat="server" Text="Identificación:" />
                <asp:TextBox ID="txtIdentificacion" runat="server" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtIdentificacion"
                    ErrorMessage="La identificación es obligatoria"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Nombre -->
            <div class="form-group">
                <asp:Label runat="server" Text="Nombre:" />
                <asp:TextBox ID="txtNuevoUsuario" runat="server" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtNuevoUsuario"
                    ErrorMessage="El nombre es obligatorio"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Correo -->
            <div class="form-group">
                <asp:Label runat="server" Text="Correo:" />
                <asp:TextBox ID="txtCorreo" runat="server" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtCorreo"
                    ErrorMessage="El correo es obligatorio"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
                <asp:RegularExpressionValidator
                    ControlToValidate="txtCorreo"
                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                    ErrorMessage="Correo inválido"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Contraseña -->
            <div class="form-group">
                <asp:Label runat="server" Text="Contraseña:" />
                <asp:TextBox ID="txtRegPass" runat="server" TextMode="Password" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtRegPass"
                    ErrorMessage="La contraseña es obligatoria"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Teléfono -->
            <div class="form-group">
                <asp:Label runat="server" Text="Número de teléfono:" />
                <asp:TextBox ID="txtTefelono" runat="server" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtTefelono"
                    ErrorMessage="El teléfono es obligatorio"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
                <asp:RegularExpressionValidator
                    ControlToValidate="txtTefelono"
                    ValidationExpression="^[0-9]{8,15}$"
                    ErrorMessage="Teléfono inválido"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Botones -->
            <div class="form-group">
                <asp:Button
                    ID="btnRegister"
                    runat="server"
                    Text="Guardar"
                    CssClass="btn"
                    OnClick="btnRegister_Click" />
                <asp:HyperLink
                    ID="hlIrVista"
                    runat="server"
                    NavigateUrl="~/Vistas/Seguridad/LoginForm.aspx"
                    Text="Regresar" />
            </div>


        </div>
    </form>
</body>
</html>