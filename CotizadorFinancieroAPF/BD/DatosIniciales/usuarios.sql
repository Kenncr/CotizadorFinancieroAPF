-- Inserción de usuario administrador
EXEC sp_InsertarUsuario
    @id_rol         = 1,
    @identificacion = '123456789',
    @nombre_usuario = 'Admin',
    @contrasenia    = 'Admin123*',
    @telefono       = '88888888',
    @correo         = 'admin@admin.com'
GO

-- Insercion de usuario basico
EXEC sp_InsertarUsuario
    @id_rol         = 2,
    @identificacion = '987654321',
    @nombre_usuario = 'UsuarioBasico',
    @contrasenia    = 'Usuario123*',
    @telefono       = '77777777',
    @correo         = 'usuariobasico@usuario.com'
