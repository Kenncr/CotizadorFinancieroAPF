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