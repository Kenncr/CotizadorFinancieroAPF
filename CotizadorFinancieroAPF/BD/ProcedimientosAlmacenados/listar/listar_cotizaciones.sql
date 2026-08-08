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

