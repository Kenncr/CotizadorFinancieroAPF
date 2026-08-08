
-- =========================================
-- INICIO: actualizar_catalogos.sql
-- =========================================

-- Procedimientos para actualizar los catalogos de la base de datos
/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

*/
USE cotizador_fin_apf;
GO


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


-- =========================================
-- FIN: actualizar_catalogos.sql
-- =========================================


-- =========================================
-- INICIO: actualizar_cotizacion.sql
-- =========================================
GO
CREATE PROCEDURE sp_ActualizarCotizacion
    @id_cotizacion INT,
    @id_usuario INT,
    @id_tasa INT,
    @id_impuesto INT,
    @monto DECIMAL(18,2),
    @interes_bruto_total DECIMAL(18,2),
    @impuesto_total DECIMAL(18,2),
    @neto_total DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF NOT EXISTS (
            SELECT 1
            FROM Cotizaciones
            WHERE id_cotizacion = @id_cotizacion
        )
        BEGIN
            RETURN 3
        END

        UPDATE Cotizaciones
        SET
            id_usuario = @id_usuario,
            id_tasa = @id_tasa,
            id_impuesto = @id_impuesto,
            monto = @monto,
            interes_bruto_total = @interes_bruto_total,
            impuesto_total = @impuesto_total,
            neto_total = @neto_total,
            fecha_modificacion = GETDATE()
        WHERE id_cotizacion = @id_cotizacion

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO
-- =========================================
-- FIN: actualizar_cotizacion.sql
-- =========================================


-- =========================================
-- INICIO: actualizar_producto.sql
-- =========================================

CREATE PROCEDURE sp_ActualizarProducto
    @id_producto INT,
    @id_moneda INT,
    @nombre_producto VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF NOT EXISTS (
            SELECT 1
            FROM Productos
            WHERE id_producto = @id_producto
        )
        BEGIN
            RETURN 3
        END

        IF EXISTS (
            SELECT 1
            FROM Productos
            WHERE nombre_producto = @nombre_producto
            AND id_moneda = @id_moneda
            AND id_producto <> @id_producto
        )
        BEGIN
            RETURN 2
        END

        UPDATE Productos
        SET
            id_moneda = @id_moneda,
            nombre_producto = @nombre_producto,
            fecha_modificacion = GETDATE()
        WHERE id_producto = @id_producto

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END

-- =========================================
-- FIN: actualizar_producto.sql
-- =========================================


-- =========================================
-- INICIO: actualizar_tasa.sql
-- =========================================

GO
CREATE PROCEDURE sp_ActualizarTasa
    @id_tasa INT,
    @id_producto INT,
    @id_plazo INT,
    @tasa DECIMAL(10,4)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF NOT EXISTS (
            SELECT 1
            FROM Tasas
            WHERE id_tasa = @id_tasa
        )
        BEGIN
            RETURN 3
        END

        -- Validar duplicado
        IF EXISTS (
            SELECT 1
            FROM Tasas
            WHERE id_producto = @id_producto
            AND id_plazo = @id_plazo
            AND id_tasa <> @id_tasa
        )
        BEGIN
            RETURN 2
        END

        UPDATE Tasas
        SET
            id_producto = @id_producto,
            id_plazo = @id_plazo,
            tasa = @tasa,
            fecha_modificacion = GETDATE()
        WHERE id_tasa = @id_tasa

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO

-- =========================================
-- FIN: actualizar_tasa.sql
-- =========================================


-- =========================================
-- INICIO: actualizar_usuario.sql
-- =========================================

CREATE PROCEDURE sp_ActualizarUsuario
    @id_usuario INT,
    @id_rol INT,
    @nombre_usuario VARCHAR(225),
    @contrasenia VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Convención de códigos de retorno:
        -- 1 = OK
        -- 0 = ERROR_SISTEMA
        -- 2 = DUPLICADO
        -- 3 = NO_ENCONTRADO

        IF NOT EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE id_usuario = @id_usuario
        )
        BEGIN
            RETURN 3
        END

        -- Validar duplicado
        IF EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE nombre_usuario = @nombre_usuario
            AND id_usuario <> @id_usuario
        )
        BEGIN
            RETURN 2
        END

        UPDATE Usuarios
        SET
            id_rol = @id_rol,
            nombre_usuario = @nombre_usuario,
            contrasenia =    HASHBYTES('SHA2_256', @contrasenia),
            fecha_modificacion = GETDATE()
        WHERE id_usuario = @id_usuario

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END

-- =========================================
-- FIN: actualizar_usuario.sql
-- =========================================


-- =========================================
-- INICIO: estado_catalogos.sql
-- =========================================

-- Procedimientos para cambiar el estado de las tablas de catalogos

/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

*/
GO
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


-- =========================================
-- FIN: estado_catalogos.sql
-- =========================================


-- =========================================
-- INICIO: estado_cotizacion.sql
-- =========================================

CREATE PROCEDURE sp_EstadoCotizacion
    @id_cotizacion INT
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
            FROM Cotizaciones
            WHERE id_cotizacion = @id_cotizacion
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        UPDATE Cotizaciones
        SET estado =
            CASE
                WHEN estado = 1 THEN 0
                ELSE 1
            END
        WHERE id_cotizacion = @id_cotizacion

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END


-- =========================================
-- FIN: estado_cotizacion.sql
-- =========================================


-- =========================================
-- INICIO: estado_producto.sql
-- =========================================
GO
CREATE PROCEDURE sp_EstadoProducto
    @id_producto INT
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
            FROM Productos
            WHERE id_producto = @id_producto
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        -- Validar que no exista el registro en estado activo (1) antes de desactivar
        DECLARE @estado_actual INT
        SELECT @estado_actual = estado 
        FROM Productos 
        WHERE id_producto = @id_producto

        -- Si está activo y se intenta desactivar, verificar referencias
        IF @estado_actual = 1
        BEGIN
            IF EXISTS (
                SELECT 1 
                FROM Tasas 
                WHERE id_producto = @id_producto
            )
            BEGIN
                RETURN 4 -- En uso - no se puede desactivar
            END
        END

        UPDATE Productos
        SET estado =
            CASE
                WHEN estado = 1 THEN 0
                ELSE 1
            END
        WHERE id_producto = @id_producto

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END


-- =========================================
-- FIN: estado_producto.sql
-- =========================================


-- =========================================
-- INICIO: estado_tasa.sql
-- =========================================

GO
CREATE PROCEDURE sp_EstadoTasa
    @id_tasa INT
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
            FROM Tasas
            WHERE id_tasa = @id_tasa
        )
        BEGIN
            RETURN 3 -- No encontrado
        END

        UPDATE Tasas
        SET estado =
            CASE
                WHEN estado = 1 THEN 0
                ELSE 1
            END
        WHERE id_tasa = @id_tasa

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO

-- =========================================
-- FIN: estado_tasa.sql
-- =========================================


-- =========================================
-- INICIO: estado_usuario.sql
-- =========================================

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

-- =========================================
-- FIN: estado_usuario.sql
-- =========================================


-- =========================================
-- INICIO: insertar_catalogos.sql
-- =========================================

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


-- =========================================
-- FIN: insertar_catalogos.sql
-- =========================================


-- =========================================
-- INICIO: insertar_cotizacion.sql
-- =========================================

-- Convención de códigos de retorno:
-- 1 = OK
-- 0 = ERROR_SISTEMA
-- 2 = DUPLICADO

CREATE PROCEDURE sp_InsertarCotizacion
    @id_tasa INT,
    @id_impuesto INT,
    @monto DECIMAL(18,2),
    @interes_bruto_total DECIMAL(18,2),
    @impuesto_total DECIMAL(18,2),
    @neto_total DECIMAL(18,2),
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        INSERT INTO Cotizaciones
        (
            id_usuario,
            id_tasa,
            id_impuesto,
            monto,
            interes_bruto_total,
            impuesto_total,
            neto_total

        )
        VALUES
        (
            @id_usuario,
            @id_tasa,
            @id_impuesto,
            @monto,
            @interes_bruto_total,
            @impuesto_total,
            @neto_total
    
    
        )

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO
-- =========================================
-- FIN: insertar_cotizacion.sql
-- =========================================


-- =========================================
-- INICIO: insertar_producto.sql
-- =========================================

-- Convención de códigos de retorno:
-- 1 = OK
-- 0 = ERROR_SISTEMA
-- 2 = DUPLICADO

CREATE PROCEDURE sp_InsertarProducto
    @id_moneda INT,
    @nombre_producto VARCHAR(225)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS (
            SELECT 1
            FROM Productos
            WHERE nombre_producto = @nombre_producto
            AND id_moneda = @id_moneda
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO Productos
        (
            id_moneda,
            nombre_producto
          
        )
        VALUES
        (
            @id_moneda,
             UPPER(LTRIM(RTRIM(@nombre_producto))) -- Convertir a mayúsculas para evitar duplicados por diferencias de mayúsculas/minúsculas
      
        )

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO

-- =========================================
-- FIN: insertar_producto.sql
-- =========================================


-- =========================================
-- INICIO: insertar_tasa.sql
-- =========================================

-- Convención de códigos de retorno:
-- 1 = OK
-- 0 = ERROR_SISTEMA
-- 2 = DUPLICADO

CREATE PROCEDURE sp_InsertarTasa
    @id_producto INT,
    @id_plazo INT,
    @tasa DECIMAL(10,4)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Validar duplicado
        IF EXISTS (
            SELECT 1
            FROM Tasas
            WHERE id_producto = @id_producto
            AND id_plazo = @id_plazo
        )
        BEGIN
            RETURN 2
        END

        INSERT INTO Tasas
        (
            id_producto,
            id_plazo,
            tasa
         
        )
        VALUES
        (
            @id_producto,
            @id_plazo,
            @tasa
           
        )

        RETURN 1

    END TRY
    BEGIN CATCH

        RETURN 0

    END CATCH

END
GO
-- =========================================
-- FIN: insertar_tasa.sql
-- =========================================


-- =========================================
-- INICIO: insertar_usuario.sql
-- =========================================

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
GO
-- =========================================
-- FIN: insertar_usuario.sql
-- =========================================


-- =========================================
-- INICIO: listar_catalogos.sql
-- =========================================

-- Procedimientos para listar los catalogos de la base de datos
/*

catalogos:

- monedas
- plazos
- impuestos
- roles
- permisos

*/

CREATE PROCEDURE sp_ListarCtgMonedas
AS
BEGIN
    SET NOCOUNT ON;

    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    SELECT
        id_moneda,
        moneda,
                fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoMonedas
    WHERE estado = 1
END
GO

CREATE PROCEDURE sp_ObtenerCtgMonedaPorId
    @id_moneda INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_moneda,
        moneda,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoMonedas
    WHERE estado = 1
      AND id_moneda = @id_moneda
END
GO

CREATE PROCEDURE sp_ListarCtgImpuestos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_impuesto,
        impuesto,
                fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoImpuestos
    WHERE estado = 1
END
GO

CREATE PROCEDURE sp_ObtenerCtgImpuestoPorId
    @id_impuesto INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_impuesto,
        impuesto,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoImpuestos
    WHERE estado = 1
      AND id_impuesto = @id_impuesto
END
GO

CREATE PROCEDURE sp_ListarCtgPlazos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_plazo,
        plazo,
        unidad,
                fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoPlazos
    WHERE estado = 1
END
GO

CREATE PROCEDURE sp_ObtenerCtgPlazoPorId
    @id_plazo INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    IF NOT EXISTS (
        SELECT 1 FROM CatalogoPlazos
        WHERE estado = 1
        AND id_plazo = @id_plazo
    )
    BEGIN
        RETURN 3
    END

    SELECT
        id_plazo,
        plazo,
        unidad,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoPlazos
    WHERE estado = 1
      AND id_plazo = @id_plazo
END
GO

CREATE PROCEDURE sp_ListarCtgRoles
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_rol,
        rol,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoRoles
    WHERE estado = 1
END
GO

CREATE PROCEDURE sp_ObtenerCtgRolPorId
    @id_rol INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_rol,
        rol,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoRoles
    WHERE estado = 1
      AND id_rol = @id_rol
END
GO

CREATE PROCEDURE sp_ListarCtgPermisos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_permiso,
        permiso,
        fecha_creacion,
        fecha_modificacion,
        estado
    FROM CatalogoPermisos
    WHERE estado = 1
END
GO


-- =========================================
-- FIN: listar_catalogos.sql
-- =========================================


-- =========================================
-- INICIO: listar_cotizaciones.sql
-- =========================================

/*

Muestra todas las cotizaciones activas en la base de datos.

Datos que muestra la consulta:
Cotización|	Cliente    |	Producto    |	Plazo   |	Monto     |	Neto
1      	  | Juan Pérez |	Colon Crece |	6 meses |	50,000,000|	891,750

*/

CREATE PROCEDURE sp_ListarCotizaciones
AS
BEGIN
    SET NOCOUNT ON;

    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    SELECT
        c.id_cotizacion,
        u.nombre_usuario,
        p.nombre_producto,
        pl.plazo,
        c.monto,
        c.interes_bruto_total,
        c.impuesto_total,
        c.neto_total,
        c.fecha_creacion,
        c.fecha_modificacion,
        c.estado
    FROM Cotizaciones c
    INNER JOIN Usuarios u
        ON c.id_usuario = u.id_usuario
    INNER JOIN Tasas t
        ON c.id_tasa = t.id_tasa
    INNER JOIN Productos p
        ON t.id_producto = p.id_producto
    INNER JOIN CatalogoPlazos pl
        ON t.id_plazo = pl.id_plazo
    WHERE c.estado = 1
    ORDER BY c.fecha_creacion DESC

END
GO

-- Listar por id_cotizacion

CREATE PROCEDURE sp_ObtenerCotizacionPorId
    @id_cotizacion INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    IF NOT EXISTS (
        SELECT 1 FROM Cotizaciones
        WHERE id_cotizacion = @id_cotizacion
        AND estado = 1
    )
    BEGIN
        RETURN 3
    END

    SELECT
        c.id_cotizacion,
        cl.nombre_cliente,
        p.nombre_producto,
        pl.plazo,
        c.monto,
        c.interes_bruto_total,
        c.impuesto_total,
        c.neto_total,
        u.nombre_usuario,
        c.fecha_creacion,
        c.estado
    FROM Cotizaciones c
    INNER JOIN Clientes cl       ON c.id_cliente = cl.id_cliente
    INNER JOIN Tasas t           ON c.id_tasa    = t.id_tasa
    INNER JOIN Productos p       ON t.id_producto = p.id_producto
    INNER JOIN CatalogoPlazos pl ON t.id_plazo   = pl.id_plazo
    INNER JOIN Usuarios u        ON c.id_usuario = u.id_usuario
    WHERE c.id_cotizacion = @id_cotizacion
      AND c.estado = 1;
END
GO



-- =========================================
-- FIN: listar_cotizaciones.sql
-- =========================================


-- =========================================
-- INICIO: listar_productos.sql
-- =========================================

   -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

CREATE PROCEDURE sp_ListarProductos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.id_producto,
        p.nombre_producto,
        p.id_moneda,
        m.moneda,
        p.estado
    FROM Productos p
    INNER JOIN CatalogoMonedas m
        ON p.id_moneda = m.id_moneda
    WHERE p.estado = 1
    ORDER BY p.nombre_producto

END
GO

CREATE PROCEDURE sp_ObtenerProductoPorId
    @id_producto INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.id_producto,
        p.nombre_producto,
        p.id_moneda,
        m.moneda,
        p.estado
    FROM Productos p
    INNER JOIN CatalogoMonedas m
        ON p.id_moneda = m.id_moneda
    WHERE p.id_producto = @id_producto

END
GO
-- =========================================
-- FIN: listar_productos.sql
-- =========================================


-- =========================================
-- INICIO: listar_tasas.sql
-- =========================================

CREATE PROCEDURE sp_ListarTasas
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        t.id_tasa,
        p.id_producto,
        p.nombre_producto,
        pl.id_plazo,
        pl.plazo,
        t.tasa,
        t.estado
    FROM Tasas t
    INNER JOIN Productos p
        ON t.id_producto = p.id_producto
    INNER JOIN CatalogoPlazos pl
        ON t.id_plazo = pl.id_plazo
    WHERE t.estado = 1
    ORDER BY p.nombre_producto, pl.plazo

END
GO

-- Obtener una tasa especifica por ID

CREATE PROCEDURE sp_ObtenerTasaPorId
    @id_tasa INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        t.id_tasa,
        p.id_producto,
        p.nombre_producto,
        pl.id_plazo,
        pl.plazo,
        t.tasa,
        t.fecha_creacion,
        t.fecha_modificacion,
        t.estado
    FROM Tasas t
    INNER JOIN Productos p
        ON t.id_producto = p.id_producto
    INNER JOIN CatalogoPlazos pl
        ON t.id_plazo = pl.id_plazo
    WHERE t.id_tasa = @id_tasa
END

GO

-- Obtener una tasa especifica por producto y plazo

CREATE PROCEDURE sp_ObtenerTasaPorProductoYPlazo
    @id_producto INT,
    @id_plazo INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Convención de códigos de retorno:
    -- 1 = OK
    -- 0 = ERROR_SISTEMA
    -- 2 = DUPLICADO
    -- 3 = NO_ENCONTRADO

    IF NOT EXISTS (
        SELECT 1 FROM Tasas
        WHERE estado = 1
        AND id_producto = @id_producto
        AND id_plazo = @id_plazo
    )
    BEGIN
        RETURN 3
    END

    SELECT tasa, id_tasa
    FROM Tasas
    WHERE 
        estado = 1
        AND id_producto = @id_producto
        AND id_plazo = @id_plazo
END
GO

-- ==========G===============================
-- FIN: listar_tasas.sql
-- =========================================


-- =========================================
-- INICIO: listar_usuarios.sql
-- =========================================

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

-- =========================================
-- FIN: listar_usuarios.sql
-- =========================================

-- =========================================
-- INICIO: datos_iniciales.sql
-- =========================================

GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'CREAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'ELIMINAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'ACTUALIZAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'LECTURA'
GO


EXEC sp_InsertarCtgImpuesto @impuesto = 0.1300
GO

EXEC sp_InsertarCtgMoneda
	@moneda = 'Dólar'
GO

EXEC sp_InsertarCtgMoneda
	@moneda = 'Colón'
GO


-- Plazo de 15 días
EXEC sp_InsertarCtgPlazo @plazo = '15', @unidad = 'D'

-- Plazos del 1 al 24 meses
DECLARE @i INT = 1

WHILE @i <= 24
BEGIN
    EXEC sp_InsertarCtgPlazo @plazo = @i, @unidad = 'M'
    SET @i = @i + 1
END

--


EXEC sp_InsertarProducto
	@nombre_producto = 'Dólar Seguro',
	@id_moneda = 1
GO

EXEC sp_InsertarCtgRol
	@rol = 'ADMIN',
	@permisos = 'CREAR,LECTURA,ACTUALIZAR,ELIMINAR'
GO
EXEC sp_InsertarCtgRol
	@rol = 'USUARIO',
	@permisos = 'LECTURA'
GO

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
