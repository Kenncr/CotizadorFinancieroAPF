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
