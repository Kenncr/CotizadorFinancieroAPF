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