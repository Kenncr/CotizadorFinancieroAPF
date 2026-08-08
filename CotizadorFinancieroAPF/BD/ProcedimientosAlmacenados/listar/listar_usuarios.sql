CREATE PROCEDURE sp_ListarUsuarios
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        u.id_usuario,
        u.nombre_usuario,
        u.identificacion,
        u.telefono,
        u.correo,
        u.fecha_creacion,
        u.estado,
        u.fecha_modificacion,
        r.rol
    FROM Usuarios u
    INNER JOIN CatalogoRoles r
        ON u.id_rol = r.id_rol
    WHERE u.estado = 1
    ORDER BY u.nombre_usuario

END
GO

CREATE PROCEDURE sp_ObtenerUsuarioPorId
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        u.id_usuario,
        u.id_rol,
        u.nombre_usuario,
        u.identificacion,
        u.correo,
        u.telefono,
        u.estado,
        u.fecha_creacion,
        u.fecha_modificacion,
        r.rol AS nombre_rol
    FROM Usuarios u
    INNER JOIN CatalogoRoles r
        ON u.id_rol = r.id_rol
    WHERE u.id_usuario = @id_usuario

END
GO

CREATE PROCEDURE sp_ObtenerUsuarioPorCorreo
    @correo VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        -- Validar que el usuario exista
        IF NOT EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE correo = @correo
        )
        BEGIN
            RETURN 3 -- Usuario no encontrado
        END

        SELECT
            u.id_usuario,
            u.id_rol,
            u.nombre_usuario,
            u.identificacion,
            u.correo,
            u.contrasenia,
            u.telefono,
            u.estado,
            u.fecha_creacion,
            u.fecha_modificacion,
            r.rol AS nombre_rol
        FROM Usuarios u
         INNER JOIN CatalogoRoles r
            ON u.id_rol = r.id_rol

        WHERE u.correo = @correo

        RETURN 1 -- Éxito

    END TRY
    BEGIN CATCH

        RETURN 0 -- Error inesperado

    END CATCH

END
GO

GO
CREATE PROCEDURE sp_UsuarioTienePermiso
    @id_usuario INT,
    @permiso VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM Usuarios u
        INNER JOIN CatalogoRoles r ON u.id_rol = r.id_rol
        INNER JOIN RolesPermisos rp ON r.id_rol = rp.id_rol
        INNER JOIN CatalogoPermisos p ON rp.id_permiso = p.id_permiso
        WHERE u.id_usuario = @id_usuario
          AND u.estado = 1
          AND r.estado = 1
          AND rp.estado = 1
          AND p.estado = 1
          AND p.permiso = @permiso
    )
        RETURN 1
    ELSE
        RETURN 0
END
GO