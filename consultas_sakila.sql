/* =========================================================================
   TRABAJO PRÁCTICO 1: MIGRACIÓN Y CONSULTAS DE SAKILA
   Actividad 3: Consultas Complejas en T-SQL
   Base de Datos: sakila_espanol
   ========================================================================= */

USE [sakila_espanol];
GO

-- =========================================================================
-- 1. RANKING DE CLIENTES
-- Listar los 10 clientes que más dinero han gastado en alquileres.
-- Muestra: ID del cliente, Nombre Completo (concatenado), cantidad de 
-- películas alquiladas y el total pagado.
-- =========================================================================

SELECT TOP 10
    c.cliente_id,
    CONCAT(c.nombre, ' ', c.apellido) AS nombre_completo,
    COUNT(DISTINCT a.alquiler_id) AS cantidad_peliculas_alquiladas,
    SUM(p.monto) AS total_pagado
FROM 
    dbo.cliente c
INNER JOIN 
    dbo.pago p ON c.cliente_id = p.cliente_id
INNER JOIN 
    dbo.alquiler a ON p.alquiler_id = a.alquiler_id
GROUP BY 
    c.cliente_id,
    c.nombre,
    c.apellido
ORDER BY 
    total_pagado DESC;
GO


-- =========================================================================
-- 2. RENDIMIENTO DE CATEGORÍAS POR TIENDA
-- Mostrar el total de ingresos generados por cada categoría de película,
-- desglosado por cada una de las tiendas del negocio.
-- =========================================================================

SELECT 
    t.tienda_id,
    cat.nombre AS categoria,
    SUM(p.monto) AS total_ingresos
FROM 
    dbo.tienda t
INNER JOIN 
    dbo.inventario i ON t.tienda_id = i.tienda_id
INNER JOIN 
    dbo.pelicula_categoria pc ON i.pelicula_id = pc.pelicula_id
INNER JOIN 
    dbo.categoria cat ON pc.categoria_id = cat.categoria_id
INNER JOIN 
    dbo.alquiler a ON i.inventario_id = a.inventario_id
INNER JOIN 
    dbo.pago p ON a.alquiler_id = p.alquiler_id
GROUP BY 
    t.tienda_id,
    cat.nombre
ORDER BY 
    t.tienda_id ASC,
    total_ingresos DESC;
GO


-- =========================================================================
-- 3. ANÁLISIS DE INVENTARIO NO RETORNADO
-- Listar todas las películas (título y id/ubicación de la tienda) que fueron
-- alquiladas hace más de 15 días y que aún no han sido devueltas 
-- (la columna fecha_devolucion está vacía). Incluye datos del cliente.
-- =========================================================================

SELECT 
    p.titulo AS titulo_pelicula,
    t.tienda_id AS tienda,
    a.fecha_alquiler,
    DATEDIFF(DAY, a.fecha_alquiler, GETDATE()) AS dias_transcurridos,
    c.cliente_id,
    CONCAT(c.nombre, ' ', c.apellido) AS nombre_cliente,
    c.email AS email_cliente
FROM 
    dbo.alquiler a
INNER JOIN 
    dbo.inventario i ON a.inventario_id = i.inventario_id
INNER JOIN 
    dbo.pelicula p ON i.pelicula_id = p.pelicula_id
INNER JOIN 
    dbo.tienda t ON i.tienda_id = t.tienda_id
INNER JOIN 
    dbo.cliente c ON a.cliente_id = c.cliente_id
WHERE 
    a.fecha_devolucion IS NULL
    AND DATEDIFF(DAY, a.fecha_alquiler, GETDATE()) > 15
ORDER BY 
    a.fecha_alquiler ASC;
GO


-- =========================================================================
-- 4. ACTORES VERSÁTILES
-- Encontrar aquellos actores que han participado en películas de al menos 
-- 5 categorías diferentes. Mostrar el nombre del actor y la cantidad de 
-- categorías distintas en las que ha actuado.
-- =========================================================================

SELECT 
    act.actor_id,
    CONCAT(act.nombre, ' ', act.apellido) AS nombre_actor,
    COUNT(DISTINCT pc.categoria_id) AS total_categorias_distintas
FROM 
    dbo.actor act
INNER JOIN 
    dbo.pelicula_actor pa ON act.actor_id = pa.actor_id
INNER JOIN 
    dbo.pelicula_categoria pc ON pa.pelicula_id = pc.pelicula_id
GROUP BY 
    act.actor_id,
    act.nombre,
    act.apellido
HAVING 
    COUNT(DISTINCT pc.categoria_id) >= 5
ORDER BY 
    total_categorias_distintas DESC,
    nombre_actor ASC;
GO


-- =========================================================================
-- 5. PELÍCULAS POPULARES VS. NO ALQUILADAS
-- Clasificar las películas en tres categorías según su cantidad de alquileres:
-- - "Alta Demanda" (más de 30 alquileres)
-- - "Demanda Media" (entre 10 y 30 alquileres)
-- - "Baja Demanda / Sin Alquileres" (menos de 10 alquileres)
-- Ordenar el resultado de mayor a menor popularidad.
-- =========================================================================

SELECT 
    p.pelicula_id,
    p.titulo,
    COUNT(a.alquiler_id) AS total_alquileres,
    CASE 
        WHEN COUNT(a.alquiler_id) > 30 THEN 'Alta Demanda'
        WHEN COUNT(a.alquiler_id) BETWEEN 10 AND 30 THEN 'Demanda Media'
        ELSE 'Baja Demanda / Sin Alquileres'
    END AS clasificacion_demanda
FROM 
    dbo.pelicula p
LEFT JOIN 
    dbo.inventario i ON p.pelicula_id = i.pelicula_id
LEFT JOIN 
    dbo.alquiler a ON i.inventario_id = a.inventario_id
GROUP BY 
    p.pelicula_id,
    p.titulo
ORDER BY 
    total_alquileres DESC,
    p.titulo ASC;
GO