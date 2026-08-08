-- Procedimientos para cambiar el estado de las tablas de catalogos

/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

*/

CREATE PROCEDURE sp_EstadoCtgMoneda
    @id_moneda INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO
    -- 4 = EN_USO (Tiene referencias foráneas)

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1 
            FROM CatalogoMonedas 
            WHERE id_moneda = @id_moneda
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        -- Validar que no exista el registro en estado activo (1) antes de desactivar
        DECLARE @estado_actual INT
        SELECT @estado_actual = estado 
        FROM CatalogoMonedas 
        WHERE id_moneda = @id_moneda

        -- Si está activo y se intenta desactivar, verificar referencias
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM Productos 
                WHERE id_moneda = @id_moneda
            )
            BEGIN
                RETURN 4 -- En uso - no se puede desactivar
            END
        END

        UPDATE CatalogoMonedas
        SET estado = CASE 
                        WHEN estado = 1 THEN 0
                        ELSE 1
                     END
        WHERE id_moneda = @id_moneda

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

CREATE PROCEDURE sp_EstadoCtgImpuesto
    @id_impuesto INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO
    -- 4 = EN_USO (Tiene referencias foráneas)

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1 
            FROM CatalogoImpuestos
            WHERE id_impuesto = @id_impuesto
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        -- Validar que no exista el registro en estado activo (1) antes de desactivar
        DECLARE @estado_actual INT
        SELECT @estado_actual = estado 
        FROM CatalogoImpuestos 
        WHERE id_impuesto = @id_impuesto

        -- Si está activo y se intenta desactivar, verificar referencias
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM Cotizaciones 
                WHERE id_impuesto = @id_impuesto
            )
            BEGIN
                RETURN 4 -- En uso - no se puede desactivar
            END
        END

        UPDATE CatalogoImpuestos
        SET estado = CASE 
                        WHEN estado = 1 THEN 0
                        ELSE 1
                     END
        WHERE id_impuesto = @id_impuesto

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

CREATE PROCEDURE sp_EstadoCtgPlazo
    @id_plazo INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO
    -- 4 = EN_USO (Tiene referencias foráneas)

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1 
            FROM CatalogoPlazos
            WHERE id_plazo = @id_plazo
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        -- Validar que no exista el registro en estado activo (1) antes de desactivar
        DECLARE @estado_actual INT
        SELECT @estado_actual = estado 
        FROM CatalogoPlazos 
        WHERE id_plazo = @id_plazo

        -- Si está activo y se intenta desactivar, verificar referencias
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM Tasas 
                WHERE id_plazo = @id_plazo
            )
            BEGIN
                RETURN 4 -- En uso - no se puede desactivar
            END
        END

        UPDATE CatalogoPlazos
        SET estado = CASE 
                        WHEN estado = 1 THEN 0
                        ELSE 1
                     END
        WHERE id_plazo = @id_plazo

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO

CREATE PROCEDURE sp_EstadoCtgRol
    @id_rol INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 1 = OK
    -- 0 = ERROR
    -- 3 = NO_ENCONTRADO
    -- 4 = EN_USO (Usuarios)

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1 
            FROM CatalogoRoles
            WHERE id_rol = @id_rol
        )
        BEGIN
            RETURN 3
        END

        DECLARE @estado_actual BIT

        SELECT @estado_actual = estado 
        FROM CatalogoRoles 
        WHERE id_rol = @id_rol

        -- Validamos si el rol está activo y se intenta desactivar, verificamos si tiene usuarios asociados
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM Usuarios 
                WHERE id_rol = @id_rol
            )
            BEGIN
                RETURN 4 -- En uso por usuarios
            END
        END

        -- Cambiar estado
        UPDATE CatalogoRoles
        SET estado = CASE 
                        WHEN estado = 1 THEN 0
                        ELSE 1
                     END,
            fecha_modificacion = GETDATE()
        WHERE id_rol = @id_rol

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO



CREATE PROCEDURE sp_EstadoCtgPermiso
    @id_permiso INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO
    -- 4 = EN_USO (Tiene referencias foráneas)

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1 
            FROM CatalogoPermisos
            WHERE id_permiso = @id_permiso
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        -- Validar que no exista el registro en estado activo (1) antes de desactivar
        DECLARE @estado_actual INT
        SELECT @estado_actual = estado 
        FROM CatalogoPermisos 
        WHERE id_permiso = @id_permiso

        -- Si está activo y se intenta desactivar, verificar referencias
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM RolesPermisos 
                WHERE id_permiso = @id_permiso
            )
            BEGIN
                RETURN 4 -- En uso - no se puede desactivar
            END
        END

        UPDATE CatalogoPermisos
        SET estado = CASE 
                        WHEN estado = 1 THEN 0
                        ELSE 1
                     END
        WHERE id_permiso = @id_permiso

        RETURN 1

    END TRY
    BEGIN CATCH
        RETURN 0
    END CATCH

END
GO
