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