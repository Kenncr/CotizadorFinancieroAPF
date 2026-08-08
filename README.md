# CotizadorFinancieroAPF

Aplicación web ASP.NET para el cálculo de cotizaciones financieras y la gestión de catálogos asociados.

## Descripción

CotizadorFinancieroAPF es un sistema web desarrollado en ASP.NET con .NET Framework 4.7.2. Permite administrar y calcular cotizaciones financieras usando tablas de productos, tasas, plazos, impuestos, monedas y permisos de usuario.

## Características principales

- Gestión de productos financieros.
- Administración de tasas, plazos, impuestos y monedas.
- Control de usuarios, roles y permisos.
- Cálculo de cotizaciones y resultados financieros.
- Reportes y generación de datos mediante librerías como EPPlus e iText.
- Base de datos preparada con scripts para estructuras, datos iniciales y procedimientos almacenados.

## Estructura del proyecto

- `Controladores/` - Controladores de aplicación para manejar solicitudes HTTP.
- `Modelos/` - Clases de modelo que representan entidades del dominio.
- `Vistas/` - Vistas de interfaz de usuario para cada módulo.
- `BD/` - Scripts SQL para crear la base de datos, tablas, datos iniciales y procedimientos almacenados.
- `Estilos/` - Archivos CSS para el estilo de la aplicación.
- `Scripts/` - Archivos JavaScript de soporte.
- `Utilidades/` - Utilidades y clases auxiliares.

## Requisitos

- Visual Studio compatible con ASP.NET Web Forms/MVC .NET Framework 4.7.2.
- IIS Express o servidor web compatible.
- SQL Server para ejecutar las scripts de base de datos.

## Instalación y ejecución

1. Abrir `CotizadorFinancieroAPF.sln` o el archivo de proyecto `CotizadorFinancieroAPF.csproj` en Visual Studio.
2. Restaurar paquetes NuGet si es necesario.
3. Configurar la cadena de conexión en `Web.config` para apuntar a la instancia de SQL Server.
4. Ejecutar el proyecto con IIS Express.

## Base de datos

Los scripts de base de datos se encuentran en la carpeta `BD/`:

- `BD/Estructura/` - Scripts para crear tablas y relaciones.
- `BD/DatosIniciales/` - Datos básicos como tasas, monedas, plazos, productos y usuarios.
- `BD/ProcedimientosAlmacenados/` - Procedimientos de actualización y consulta.
- `BD/crear_db.sql` - Script principal de creación de base de datos.

## Dependencias principales

- .NET Framework 4.7.2
- `Newtonsoft.Json`
- `EPPlus`
- `iText`
- `Microsoft.Extensions.DependencyInjection`

## Notas

- Verificar la configuración de seguridad y permisos de SQL Server antes de ejecutar los scripts.
- Asegurar que la ruta de paquetes NuGet y referencias están actualizadas en el proyecto.
