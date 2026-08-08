EXEC sp_InsertarCtgRol
	@rol = 'ADMIN',
	@permisos = 'CREAR,LECTURA,ACTUALIZAR,ELIMINAR'
GO
EXEC sp_InsertarCtgRol
	@rol = 'USUARIO',
	@permisos = 'LECTURA'
GO
