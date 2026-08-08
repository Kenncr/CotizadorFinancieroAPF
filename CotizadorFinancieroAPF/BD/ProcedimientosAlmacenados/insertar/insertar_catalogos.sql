-- Procedimientos almacenados para insertar datos en los catálogos 
/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

* UPPER(LTRIM(RTRIM(@variable))) para evitar problemas con espacios y mayúsculas/minúsculas al insertar o comparar datos en los catálogos.

*/

-- Convención de códigos de retorno:
-- 1 = OK
-- 0 = ERROR_SISTEMA
-- 2 = DUPLICADO

GO
CREATE PROCEDURE sp_InsertarCtgMoneda
    @moneda VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS (
            SELECT 1 
            FROM CatalogoMonedas 
            WHERE moneda = UPPER(LTRIM(RTRIM(@moneda)))
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO CatalogoMonedas (moneda)
        VALUES (UPPER(LTRIM(RTRIM(@moneda))))

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

GO
CREATE PROCEDURE sp_InsertarCtgImpuesto
    @impuesto DECIMAL(6,4)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS (
            SELECT 1
            FROM CatalogoImpuestos
            WHERE impuesto = @impuesto
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO CatalogoImpuestos (impuesto)
        VALUES (@impuesto)

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO


GO
CREATE PROCEDURE sp_InsertarCtgPlazo
    @plazo VARCHAR(225),
    @unidad CHAR(1) -- D=días, M=meses, A=años
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS (
            SELECT 1
            FROM CatalogoPlazos
            WHERE plazo = @plazo
            AND unidad = @unidad
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO CatalogoPlazos (plazo, unidad)
        VALUES (@plazo, @unidad)

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

GO
CREATE PROCEDURE sp_InsertarCtgRol
    @rol VARCHAR(225),
    @permisos VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @id_rol INT;

        -- Validar duplicado
        IF EXISTS (
            SELECT 1
            FROM CatalogoRoles
            WHERE rol = UPPER(LTRIM(RTRIM(@rol)))
        )
        BEGIN
            ROLLBACK;
            RETURN 2;
        END

        -- Insertar rol
        INSERT INTO CatalogoRoles (rol)
        VALUES (UPPER(LTRIM(RTRIM(@rol))));

        SET @id_rol = SCOPE_IDENTITY();

        -- Insertar permisos válidos
        INSERT INTO RolesPermisos (id_rol, id_permiso)
        SELECT 
            @id_rol,
            p.id_permiso
        FROM STRING_SPLIT(@permisos, ',') sp
        INNER JOIN CatalogoPermisos p
            ON UPPER(LTRIM(RTRIM(p.permiso))) = UPPER(LTRIM(RTRIM(sp.value)));

        -- Validar que se insertaron permisos
        IF NOT EXISTS (
            SELECT 1 FROM RolesPermisos WHERE id_rol = @id_rol
        )
        BEGIN
            ROLLBACK;
            RETURN 3; -- Sin permisos válidos
        END

        COMMIT;
        RETURN 1;

    END TRY
    BEGIN CATCH
        ROLLBACK;
        RETURN 0;
    END CATCH
END
GO

GO
CREATE PROCEDURE sp_InsertarCtgPermiso
    @permiso VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS (
            SELECT 1
            FROM CatalogoPermisos
            WHERE permiso = UPPER(LTRIM(RTRIM(@permiso)))
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO CatalogoPermisos (permiso)
        VALUES (UPPER(LTRIM(RTRIM(@permiso))))

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO
