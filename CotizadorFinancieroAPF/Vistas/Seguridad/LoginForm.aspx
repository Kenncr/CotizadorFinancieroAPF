<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="LoginForm.aspx.cs" Inherits="CotizadorFinancieroAPF.Vistas.LoginForm" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Login - Sistema APF</title>
    <link href="../../Estilos/LoginRegistroEstilos.css" rel="stylesheet" type="text/css" />

</head>
<body>



    <form id="formLogin" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" />

        <div class="login-container">
            <h2>Iniciar Sesión</h2>


            <!-- Mensaje de retroalimentación -->
            <asp:Panel ID="pnlAlerta" runat="server" Visible="false" CssClass="alert">
                <asp:Label ID="lblAlerta" runat="server" />
            </asp:Panel>

            <!-- ID oculto para edición -->
            <asp:HiddenField ID="hfIdContacto" runat="server" Value="0" />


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
                <asp:TextBox ID="txtContrasenia" runat="server" TextMode="Password" CssClass="form-control" />
                <asp:RequiredFieldValidator
                    ControlToValidate="txtContrasenia"
                    ErrorMessage="La contraseña es obligatoria"
                    CssClass="error-message"
                    runat="server" Display="Dynamic" />
            </div>

            <!-- Botón login y link registro -->
            <div class="form-group form-actions">
                <asp:Button
                    ID="btnLogin"
                    runat="server"
                    Text="Ingresar"
                    OnClick="btnLogin_Click"
                    CssClass="btn" />
                <asp:HyperLink
                    ID="hlIrVista"
                    runat="server"
                    NavigateUrl="~/Vistas/Seguridad/RegistroForm.aspx"
                    Text="Registrarse" />
            </div>

            <div class="card-footer text-center bg-white border-0 pb-3">
                <small class="text-muted">© 2026 Cotizador Financiero
                </small>
            </div>

        </div>


    </form>



</body>
</html>
