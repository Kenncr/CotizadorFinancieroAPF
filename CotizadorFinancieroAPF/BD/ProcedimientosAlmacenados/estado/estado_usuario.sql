CREATE PROCEDURE sp_EstadoUsuario
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE id_usuario = @id_usuario
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        UPDATE Usuarios
        SET estado =
            CASE
                WHEN estado = 1 THEN 0
                ELSE 1
            END
        WHERE id_usuario = @id_usuario

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO

CREATE PROCEDURE sp_ValidarLogin
    @correo     NVARCHAR(100),
    @contrasenia VARBINARY(64)  -- SHA256 = 32 bytes, pero se recibe ya hasheado
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM Usuarios
        WHERE correo = @correo
          AND contrasenia = @contrasenia
          AND estado = 1
    )
        SELECT CAST(1 AS BIT) AS resultado
    ELSE
        SELECT CAST(0 AS BIT) AS resultado
END
GO