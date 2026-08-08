

-- Plazo de 15 días
EXEC sp_InsertarCtgPlazo @plazo = '15', @unidad = 'D'

-- Plazos del 1 al 24 meses
DECLARE @i INT = 1

WHILE @i <= 24
BEGIN
    EXEC sp_InsertarCtgPlazo @plazo = @i, @unidad = 'M'
    SET @i = @i + 1
END