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
