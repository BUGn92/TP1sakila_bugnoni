-- 1. Crear la base de datos si no existe
IF DB_ID('sakila_espanol') IS NULL
BEGIN
    CREATE DATABASE sakila_espanol;
END;

-- ============================================================
-- 1. TABLAS INDEPENDIENTES (Nivel 1)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[pais] (
    [pais_id]              SMALLINT IDENTITY(1,1) NOT NULL,
    [pais]                 VARCHAR(50) NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_pais] PRIMARY KEY CLUSTERED ([pais_id] ASC)
);

CREATE TABLE [sakila_espanol].[dbo].[categoria] (
    [categoria_id]         TINYINT IDENTITY(1,1) NOT NULL,
    [nombre]               VARCHAR(25) NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_categoria] PRIMARY KEY CLUSTERED ([categoria_id] ASC)
);

CREATE TABLE [sakila_espanol].[dbo].[idioma] (
    [idioma_id]            TINYINT IDENTITY(1,1) NOT NULL,
    [nombre]               CHAR(20) NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_idioma] PRIMARY KEY CLUSTERED ([idioma_id] ASC)
);

CREATE TABLE [sakila_espanol].[dbo].[actor] (
    [actor_id]             INT IDENTITY(1,1) NOT NULL,
    [nombre]               VARCHAR(45) NOT NULL,
    [apellido]             VARCHAR(45) NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_actor] PRIMARY KEY CLUSTERED ([actor_id] ASC)
);
CREATE INDEX [IX_actor_apellido] ON [sakila_espanol].[dbo].[actor]([apellido]);

-- ============================================================
-- 2. TABLAS CON UN NIVEL DE DEPENDENCIA (Nivel 2)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[ciudad] (
    [ciudad_id]            INT IDENTITY(1,1) NOT NULL,
    [ciudad]               VARCHAR(50) NOT NULL,
    [pais_id]              SMALLINT NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_ciudad] PRIMARY KEY CLUSTERED ([ciudad_id] ASC),
    CONSTRAINT [FK_ciudad_pais] FOREIGN KEY ([pais_id])
        REFERENCES [sakila_espanol].[dbo].[pais]([pais_id])
);
CREATE INDEX [IX_ciudad_pais] ON [sakila_espanol].[dbo].[ciudad]([pais_id]);

CREATE TABLE [sakila_espanol].[dbo].[pelicula] (
    [pelicula_id]           INT IDENTITY(1,1) NOT NULL,
    [titulo]                VARCHAR(255) NOT NULL,
    [descripcion]           VARCHAR(MAX) NULL,
    [anio_lanzamiento]      SMALLINT NULL,
    [idioma_id]             TINYINT NOT NULL,
    [idioma_original_id]    TINYINT NULL,
    [duracion_alquiler]     TINYINT NOT NULL DEFAULT 3,
    [tarifa_alquiler]       DECIMAL(4,2) NOT NULL DEFAULT 4.99,
    [duracion]              SMALLINT NULL,
    [costo_reposicion]      DECIMAL(5,2) NOT NULL DEFAULT 19.99,
    [clasificacion]         VARCHAR(10) NOT NULL DEFAULT 'G',
    [caracteristicas_especiales] VARCHAR(255) NULL,
    [ultima_actualizacion]  DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_pelicula] PRIMARY KEY CLUSTERED ([pelicula_id] ASC),
    CONSTRAINT [FK_pelicula_idioma] FOREIGN KEY ([idioma_id])
        REFERENCES [sakila_espanol].[dbo].[idioma]([idioma_id]),
    CONSTRAINT [FK_pelicula_idioma_original] FOREIGN KEY ([idioma_original_id])
        REFERENCES [sakila_espanol].[dbo].[idioma]([idioma_id]),
    CONSTRAINT [CK_pelicula_clasificacion] CHECK ([clasificacion] IN ('G','PG','PG-13','R','NC-17'))
);
CREATE INDEX [IX_pelicula_titulo] ON [sakila_espanol].[dbo].[pelicula]([titulo]);

CREATE TABLE [sakila_espanol].[dbo].[pelicula_texto] (
    [pelicula_id]           INT NOT NULL,
    [titulo]                VARCHAR(255) NOT NULL,
    [descripcion]           VARCHAR(MAX) NULL,
    CONSTRAINT [PK_pelicula_texto] PRIMARY KEY CLUSTERED ([pelicula_id] ASC)
);

-- ============================================================
-- 3. TABLAS CON DOS NIVELES DE DEPENDENCIA (Nivel 3)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[direccion] (
    [direccion_id]         INT IDENTITY(1,1) NOT NULL,
    [direccion]            VARCHAR(50) NOT NULL,
    [direccion2]           VARCHAR(50) NULL,
    [distrito]             VARCHAR(20) NOT NULL,
    [ciudad_id]            INT NOT NULL,
    [codigo_postal]        VARCHAR(10) NULL,
    [telefono]             VARCHAR(20) NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_direccion] PRIMARY KEY CLUSTERED ([direccion_id] ASC),
    CONSTRAINT [FK_direccion_ciudad] FOREIGN KEY ([ciudad_id])
        REFERENCES [sakila_espanol].[dbo].[ciudad]([ciudad_id])
);
CREATE INDEX [IX_direccion_ciudad] ON [sakila_espanol].[dbo].[direccion]([ciudad_id]);

CREATE TABLE [sakila_espanol].[dbo].[pelicula_actor] (
    [actor_id]             INT NOT NULL,
    [pelicula_id]          INT NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_pelicula_actor] PRIMARY KEY CLUSTERED ([actor_id] ASC, [pelicula_id] ASC),
    CONSTRAINT [FK_pelicula_actor_actor] FOREIGN KEY ([actor_id])
        REFERENCES [sakila_espanol].[dbo].[actor]([actor_id]) ON UPDATE CASCADE,
    CONSTRAINT [FK_pelicula_actor_pelicula] FOREIGN KEY ([pelicula_id])
        REFERENCES [sakila_espanol].[dbo].[pelicula]([pelicula_id]) ON UPDATE CASCADE
);

CREATE TABLE [sakila_espanol].[dbo].[pelicula_categoria] (
    [pelicula_id]          INT NOT NULL,
    [categoria_id]         TINYINT NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_pelicula_categoria] PRIMARY KEY CLUSTERED ([pelicula_id] ASC, [categoria_id] ASC),
    CONSTRAINT [FK_pelicula_categoria_pelicula] FOREIGN KEY ([pelicula_id])
        REFERENCES [sakila_espanol].[dbo].[pelicula]([pelicula_id]) ON UPDATE CASCADE,
    CONSTRAINT [FK_pelicula_categoria_categoria] FOREIGN KEY ([categoria_id])
        REFERENCES [sakila_espanol].[dbo].[categoria]([categoria_id]) ON UPDATE CASCADE
);

-- ============================================================
-- 4. TIENDA Y EMPLEADO (Nivel 4 - Relación Circular)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[tienda] (
    [tienda_id]              INT IDENTITY(1,1) NOT NULL,
    [empleado_gerente_id]    INT NULL,
    [direccion_id]           INT NOT NULL,
    [ultima_actualizacion]   DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_tienda] PRIMARY KEY CLUSTERED ([tienda_id] ASC),
    CONSTRAINT [FK_tienda_direccion] FOREIGN KEY ([direccion_id])
        REFERENCES [sakila_espanol].[dbo].[direccion]([direccion_id])
);

CREATE TABLE [sakila_espanol].[dbo].[empleado] (
    [empleado_id]          INT IDENTITY(1,1) NOT NULL,
    [nombre]               VARCHAR(45) NOT NULL,
    [apellido]             VARCHAR(45) NOT NULL,
    [direccion_id]         INT NOT NULL,
    [foto]                 VARBINARY(MAX) NULL,
    [email]                VARCHAR(50) NULL,
    [tienda_id]            INT NOT NULL,
    [activo]               BIT NOT NULL DEFAULT 1,
    [nombre_usuario]       VARCHAR(16) NOT NULL,
    [contrasenia]          VARCHAR(40) NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_empleado] PRIMARY KEY CLUSTERED ([empleado_id] ASC),
    CONSTRAINT [FK_empleado_direccion] FOREIGN KEY ([direccion_id])
        REFERENCES [sakila_espanol].[dbo].[direccion]([direccion_id]),
    CONSTRAINT [FK_empleado_tienda] FOREIGN KEY ([tienda_id])
        REFERENCES [sakila_espanol].[dbo].[tienda]([tienda_id])
);

-- Agregar la clave foránea del gerente en la tabla tienda
ALTER TABLE [sakila_espanol].[dbo].[tienda]
    ADD CONSTRAINT [FK_tienda_empleado] FOREIGN KEY ([empleado_gerente_id])
        REFERENCES [sakila_espanol].[dbo].[empleado]([empleado_id]);

-- ============================================================
-- 5. CLIENTE E INVENTARIO (Nivel 5)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[cliente] (
    [cliente_id]           INT IDENTITY(1,1) NOT NULL,
    [tienda_id]            INT NOT NULL,
    [nombre]               VARCHAR(45) NOT NULL,
    [apellido]             VARCHAR(45) NOT NULL,
    [email]                VARCHAR(50) NULL,
    [direccion_id]         INT NOT NULL,
    [activo]               BIT NOT NULL DEFAULT 1,
    [fecha_alta]           DATETIME2 NOT NULL DEFAULT GETDATE(),
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_cliente] PRIMARY KEY CLUSTERED ([cliente_id] ASC),
    CONSTRAINT [FK_cliente_tienda] FOREIGN KEY ([tienda_id])
        REFERENCES [sakila_espanol].[dbo].[tienda]([tienda_id]),
    CONSTRAINT [FK_cliente_direccion] FOREIGN KEY ([direccion_id])
        REFERENCES [sakila_espanol].[dbo].[direccion]([direccion_id])
);

CREATE TABLE [sakila_espanol].[dbo].[inventario] (
    [inventario_id]        INT IDENTITY(1,1) NOT NULL,
    [pelicula_id]          INT NOT NULL,
    [tienda_id]            INT NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_inventario] PRIMARY KEY CLUSTERED ([inventario_id] ASC),
    CONSTRAINT [FK_inventario_pelicula] FOREIGN KEY ([pelicula_id])
        REFERENCES [sakila_espanol].[dbo].[pelicula]([pelicula_id]),
    CONSTRAINT [FK_inventario_tienda] FOREIGN KEY ([tienda_id])
        REFERENCES [sakila_espanol].[dbo].[tienda]([tienda_id])
);

-- ============================================================
-- 6. ALQUILER Y PAGO (Nivel 6 - Transaccionales)
-- ============================================================

CREATE TABLE [sakila_espanol].[dbo].[alquiler] (
    [alquiler_id]          INT IDENTITY(1,1) NOT NULL,
    [fecha_alquiler]       DATETIME2 NOT NULL,
    [inventario_id]        INT NOT NULL,
    [cliente_id]           INT NOT NULL,
    [fecha_devolucion]     DATETIME2 NULL,
    [empleado_id]          INT NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_alquiler] PRIMARY KEY CLUSTERED ([alquiler_id] ASC),
    CONSTRAINT [FK_alquiler_inventario] FOREIGN KEY ([inventario_id])
        REFERENCES [sakila_espanol].[dbo].[inventario]([inventario_id]),
    CONSTRAINT [FK_alquiler_cliente] FOREIGN KEY ([cliente_id])
        REFERENCES [sakila_espanol].[dbo].[cliente]([cliente_id]),
    CONSTRAINT [FK_alquiler_empleado] FOREIGN KEY ([empleado_id])
        REFERENCES [sakila_espanol].[dbo].[empleado]([empleado_id])
);

CREATE TABLE [sakila_espanol].[dbo].[pago] (
    [pago_id]              INT IDENTITY(1,1) NOT NULL,
    [cliente_id]           INT NOT NULL,
    [empleado_id]          INT NOT NULL,
    [alquiler_id]          INT NULL,
    [monto]                DECIMAL(5,2) NOT NULL,
    [fecha_pago]           DATETIME2 NOT NULL,
    [ultima_actualizacion] DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_pago] PRIMARY KEY CLUSTERED ([pago_id] ASC),
    CONSTRAINT [FK_pago_cliente] FOREIGN KEY ([cliente_id])
        REFERENCES [sakila_espanol].[dbo].[cliente]([cliente_id]),
    CONSTRAINT [FK_pago_empleado] FOREIGN KEY ([empleado_id])
        REFERENCES [sakila_espanol].[dbo].[empleado]([empleado_id]),
    CONSTRAINT [FK_pago_alquiler] FOREIGN KEY ([alquiler_id])
        REFERENCES [sakila_espanol].[dbo].[alquiler]([alquiler_id])
);