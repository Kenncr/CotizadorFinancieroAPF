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
