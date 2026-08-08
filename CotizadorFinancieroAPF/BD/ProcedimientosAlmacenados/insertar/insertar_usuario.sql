CREATE PROCEDURE sp_InsertarUsuario
    @id_rol         INT,
    @identificacion VARCHAR(225),
    @nombre_usuario VARCHAR(225),
    @contrasenia    VARCHAR(225),
    @telefono       VARCHAR(225),
    @correo         VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    BEGIN TRY

        -- Validaciones de negocio
        IF NOT EXISTS (SELECT 1 FROM CatalogoRoles WHERE id_rol = @id_rol)
            RETURN 3 -- Rol no encontrado

        IF EXISTS (SELECT 1 FROM Usuarios WHERE nombre_usuario = @nombre_usuario)
            RETURN 2 -- Usuario duplicado

        -- Correo e identificación también se consideran duplicados (código 2)
        IF EXISTS (SELECT 1 FROM Usuarios WHERE correo = @correo)
            RETURN 2 -- Correo duplicado

        IF EXISTS (SELECT 1 FROM Usuarios WHERE identificacion = @identificacion)
            RETURN 2 -- Identificación duplicada

        -- Inserción
        INSERT INTO Usuarios (id_rol, identificacion, nombre_usuario, contrasenia, telefono, correo)
        VALUES (
            @id_rol,
            @identificacion,
            UPPER(LTRIM(RTRIM(@nombre_usuario))),
            HASHBYTES('SHA2_256', @contrasenia),
            @telefono,
            LOWER(LTRIM(RTRIM(@correo)))
        )

        RETURN 1 -- Éxito

    END TRY
    BEGIN CATCH
        -- Error inesperado del sistema
        RETURN 0
    END CATCH
END