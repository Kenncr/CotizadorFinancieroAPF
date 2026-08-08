
/*

Abir el SQL Server Management Studio y ejecutar este script para crear la base de datos y sus objetos.
Usar Modo SQLCMD para que las variables funcionen correctamente. 
Se debe abrir el mismo archivo master.sql dentro del proyecto para que las rutas relativas funcionen correctamente,
o ajustar la variable RutaBase a la ubicación real de la carpeta BD.

*/

:setvar RutaBase "C:\PROGRAMACION 5\CotizadorFinancieroAPF\CotizadorFinancieroAPF\BD"

PRINT '================================='
PRINT ' INICIANDO CREACIÓN DE BD'
PRINT '================================='
GO


PRINT 'Creando base de datos...'
:r $(RutaBase)\Estructura\creacion_db.sql

GO

USE cotizador_fin_apf;
GO

PRINT 'Base de datos seleccionada'
GO


-- =====================================
-- ESTRUCTURA
-- =====================================
PRINT 'Creando estructura...'
GO

:r $(RutaBase)\Estructura\creacion_tablas.sql
GO
:r $(RutaBase)\Estructura\creacion_relaciones.sql
GO
:r $(RutaBase)\Estructura\creacion_restricciones.sql
GO


-- =====================================
-- PROCEDIMIENTOS
-- =====================================
PRINT 'Creando procedimientos almacenados...'
GO

:r $(RutaBase)\ProcedimientosAlmacenados\insertar\insertar_catalogos.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\insertar\insertar_cotizacion.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\insertar\insertar_producto.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\insertar\insertar_tasa.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\insertar\insertar_usuario.sql
GO

:r $(RutaBase)\ProcedimientosAlmacenados\actualizar\actualizar_catalogos.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\actualizar\actualizar_usuario.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\actualizar\actualizar_producto.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\actualizar\actualizar_cotizacion.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\actualizar\actualizar_tasa.sql
GO

:r $(RutaBase)\ProcedimientosAlmacenados\listar\listar_usuarios.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\listar\listar_productos.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\listar\listar_catalogos.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\listar\listar_cotizaciones.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\listar\listar_tasas.sql
GO

:r $(RutaBase)\ProcedimientosAlmacenados\estado\estado_usuario.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\estado\estado_producto.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\estado\estado_catalogos.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\estado\estado_cotizacion.sql
GO
:r $(RutaBase)\ProcedimientosAlmacenados\estado\estado_tasa.sql
GO


-- =====================================
-- DATA INICIAL
-- =====================================
PRINT 'Insertando datos iniciales...'
GO

:r $(RutaBase)\DatosIniciales\permisos.sql
GO
:r $(RutaBase)\DatosIniciales\roles.sql
GO
:r $(RutaBase)\DatosIniciales\usuarios.sql
GO
:r $(RutaBase)\DatosIniciales\monedas.sql
GO
:r $(RutaBase)\DatosIniciales\productos.sql
GO
:r $(RutaBase)\DatosIniciales\plazos.sql
GO
:r $(RutaBase)\DatosIniciales\impuestos.sql
GO


PRINT '================================='
PRINT ' BD CREADA CORRECTAMENTE'
PRINT '================================='
GO