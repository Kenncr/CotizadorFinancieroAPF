GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'CREAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'ELIMINAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'ACTUALIZAR'
GO

EXEC sp_InsertarCtgPermiso
	@permiso = 'LECTURA'
GO


