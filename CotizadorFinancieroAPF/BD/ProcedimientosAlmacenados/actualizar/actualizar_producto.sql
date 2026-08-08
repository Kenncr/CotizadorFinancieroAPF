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