-- SCRIPT UNIFICADO

-- =====================
-- ESTRUCTURA
-- =====================

-- Archivo: creacion_db.sql
CREATE DATABASE cotizador_fin_apf;
GO


USE cotizador_fin_apf;
GO

-- Archivo: creacion_tablas.sql
CREATE TABLE CatalogoRoles (
    id_rol INT IDENTITY(1,1) PRIMARY KEY,
    rol VARCHAR(225) NOT NULL UNIQUE,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE CatalogoMonedas (
    id_moneda INT IDENTITY(1,1) PRIMARY KEY,
    moneda VARCHAR(225) NOT NULL UNIQUE,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE CatalogoImpuestos (
    id_impuesto INT IDENTITY(1,1) PRIMARY KEY,
    impuesto DECIMAL(6,4) NOT NULL UNIQUE,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE CatalogoPlazos (
    id_plazo INT IDENTITY(1,1) PRIMARY KEY,
    plazo INT NOT NULL,
    unidad CHAR(1) NOT NULL CHECK (unidad IN ('D', 'M', 'A')),
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE Usuarios (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    id_rol INT NOT NULL,
    identificacion VARCHAR(50) NOT NULL,
    nombre_usuario VARCHAR(100) NOT NULL,
    contrasenia VARBINARY(256) NOT NULL,
    telefono VARCHAR(50) NOT NULL UNIQUE,
    correo VARCHAR(150) NOT NULL UNIQUE,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME NULL
);

CREATE TABLE Productos (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    id_moneda INT NOT NULL,
    nombre_producto VARCHAR(225) UNIQUE NOT NULL,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);


CREATE TABLE Tasas (
    id_tasa INT IDENTITY(1,1) PRIMARY KEY,
    id_producto INT NOT NULL,
    id_plazo INT NOT NULL,
    tasa DECIMAL(5,4) NOT NULL,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE Cotizaciones (
    id_cotizacion INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_tasa INT NOT NULL,
    id_impuesto INT NOT NULL,
    monto DECIMAL(18,2) NOT NULL,
    interes_bruto_total DECIMAL(18,2) NOT NULL,
    impuesto_total DECIMAL(18,2) NOT NULL,
    neto_total DECIMAL(18,2) NOT NULL,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME
);

CREATE TABLE CatalogoPermisos (
    id_permiso INT IDENTITY(1,1) PRIMARY KEY,
    permiso VARCHAR(255) NOT NULL UNIQUE,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME NULL
);

CREATE TABLE RolesPermisos (
    id_roles_permisos INT IDENTITY(1,1) PRIMARY KEY,
    id_rol INT NOT NULL,
    id_permiso INT NOT NULL,
    estado BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_modificacion DATETIME NULL
);

-- Relaciones (FK)

ALTER TABLE Usuarios
ADD CONSTRAINT fk_Usuarios_Roles
FOREIGN KEY (id_rol)
REFERENCES CatalogoRoles(id_rol);

ALTER TABLE Productos
ADD CONSTRAINT fk_Productos_Monedas
FOREIGN KEY (id_moneda)
REFERENCES CatalogoMonedas(id_moneda);

ALTER TABLE Tasas
ADD CONSTRAINT fk_Tasas_Productos
FOREIGN KEY (id_producto)
REFERENCES Productos(id_producto);

ALTER TABLE Tasas
ADD CONSTRAINT fk_Tasas_Plazos
FOREIGN KEY (id_plazo)
REFERENCES CatalogoPlazos(id_plazo);

ALTER TABLE Cotizaciones
ADD CONSTRAINT fk_Cotizaciones_Tasas
FOREIGN KEY (id_tasa)
REFERENCES Tasas(id_tasa);

ALTER TABLE Cotizaciones
ADD CONSTRAINT fk_Cotizaciones_Impuestos
FOREIGN KEY (id_impuesto)
REFERENCES CatalogoImpuestos(id_impuesto);

ALTER TABLE Cotizaciones
ADD CONSTRAINT fk_Cotizaciones_Usuarios
FOREIGN KEY (id_usuario)
REFERENCES Usuarios(id_usuario);

ALTER TABLE RolesPermisos
ADD CONSTRAINT fk_RolesPermisos_Roles
FOREIGN KEY (id_rol)
REFERENCES CatalogoRoles(id_rol);

ALTER TABLE RolesPermisos
ADD CONSTRAINT fk_RolesPermisos_Permisos
FOREIGN KEY (id_permiso)
REFERENCES CatalogoPermisos(id_permiso);

-- Unique

-- Restricción que garantizará que no haya duplicados en esa combinación específica.
ALTER TABLE Tasas
ADD CONSTRAINT uq_producto_plazo UNIQUE (id_producto, id_plazo);

-- Restriccion que evita dublicados en combinaciones
ALTER TABLE CatalogoPlazos
ADD CONSTRAINT uq_plazo_unidad UNIQUE (plazo, unidad);

-- Restricción que garantizará que no haya duplicados en esa combinación específica.
ALTER TABLE RolesPermisos
ADD CONSTRAINT uq_RolesPermisos_RolPermiso
UNIQUE (id_rol, id_permiso);