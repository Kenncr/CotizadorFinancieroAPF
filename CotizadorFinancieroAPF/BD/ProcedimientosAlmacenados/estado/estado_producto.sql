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
