-- Procedimientos para actualizar los catalogos de la base de datos
/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

*/

CREATE PROCEDURE sp_ActualizarCtgMoneda
    @id_moneda INT,
    @moneda VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF EXISTS (
            SELECT 1
            FROM CatalogoMonedas
            WHERE moneda = @moneda
            AND id_moneda <> @id_moneda
        )
        BEGIN
            RETURN 2
        END

        UPDATE CatalogoMonedas
        SET moneda = @moneda,
            fecha_modificacion = GETDATE()
        WHERE id_moneda = @id_moneda

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

CREATE PROCEDURE sp_ActualizarCtgImpuesto
    @id_impuesto INT,
    @impuesto DECIMAL(5,4)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF EXISTS (
            SELECT 1
            FROM CatalogoImpuestos
            WHERE impuesto = @impuesto
            AND id_impuesto <> @id_impuesto
        )
        BEGIN
            RETURN 2
        END

        UPDATE CatalogoImpuestos
        SET impuesto = @impuesto,
            fecha_modificacion = GETDATE()
        WHERE id_impuesto = @id_impuesto

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

CREATE PROCEDURE sp_ActualizarCtgPlazo
    @id_plazo INT,
    @plazo INT,
    @unidad CHAR(1) -- Vease D = días, M = meses, A = años
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF EXISTS (
            SELECT 1
            FROM CatalogoPlazos
            WHERE plazo = @plazo
            AND id_plazo <> @id_plazo
        )
        BEGIN
            RETURN 2
        END

        UPDATE CatalogoPlazos
        SET plazo = @plazo,
            fecha_modificacion = GETDATE(),
            unidad = @unidad
        WHERE id_plazo = @id_plazo

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO
CREATE PROCEDURE sp_ActualizarCtgRol
    @id_rol INT,
    @rol VARCHAR(225),
    @permisos VARCHAR(MAX) -- NUEVO
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- 1 = OK
        -- 0 = ERROR
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO
        -- 4 = PERMISO_INVALIDO

        -- Validar existencia del rol
        IF NOT EXISTS (
            SELECT 1
            FROM CatalogoRoles
            WHERE id_rol = @id_rol
        )
        BEGIN
            RETURN 3
        END

        -- Validar duplicado
        IF EXISTS (
            SELECT 1
            FROM CatalogoRoles
            WHERE rol = UPPER(LTRIM(RTRIM(@rol)))
            AND id_rol <> @id_rol
        )
        BEGIN
            RETURN 2
        END

        -- Validar permisos inválidos
        IF EXISTS (
            SELECT sp.value
            FROM STRING_SPLIT(@permisos, ',') sp
            LEFT JOIN CatalogoPermisos p
                ON p.permiso = UPPER(LTRIM(RTRIM(sp.value)))
            WHERE p.id_permiso IS NULL
        )
        BEGIN
            RETURN 4
        END

        -- Actualizar rol
        UPDATE CatalogoRoles
        SET rol = UPPER(LTRIM(RTRIM(@rol))),
            fecha_modificacion = GETDATE()
        WHERE id_rol = @id_rol

        -- Reemplazar permisos
        DELETE FROM RolesPermisos
        WHERE id_rol = @id_rol

        INSERT INTO RolesPermisos (id_rol, id_permiso)
        SELECT 
            @id_rol,
            p.id_permiso
        FROM STRING_SPLIT(@permisos, ',') sp
        INNER JOIN CatalogoPermisos p
            ON p.permiso = UPPER(LTRIM(RTRIM(sp.value)))

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH
END
GO

CREATE PROCEDURE sp_ActualizarCtgPermiso
    @id_permiso INT,
    @permiso VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF EXISTS (
            SELECT 1
            FROM CatalogoPermisos
            WHERE permiso = UPPER(LTRIM(RTRIM(@permiso)))
            AND id_permiso <> @id_permiso
        )
        BEGIN
            RETURN 2
        END

        UPDATE CatalogoPermisos
        SET permiso = UPPER(LTRIM(RTRIM(@permiso))),
            fecha_modificacion = GETDATE()
        WHERE id_permiso = @id_permiso

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO
