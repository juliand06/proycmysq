-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Consultas SQL requeridas para el proyecto

USE pizzeria_don_piccolo;

-- 1. Clientes con pedidos entre dos fechas (BETWEEN)
SELECT DISTINCT c.id_cliente, c.nombre, c.telefono, p.fecha_hora, p.total
FROM clientes c
JOIN pedidos p ON c.id_cliente = p.id_cliente
WHERE p.fecha_hora BETWEEN '2026-07-01 00:00:00' AND '2026-07-05 23:59:59'
ORDER BY p.fecha_hora DESC;

-- 2. Pizzas más vendidas (GROUP BY y COUNT/SUM)
SELECT 
    pz.nombre AS nombre_pizza,
    pz.tamano,
    COUNT(dp.id_detalle) AS veces_pedida,
    SUM(dp.cantidad) AS total_unidades_vendidas
FROM pizzas pz
JOIN detalle_pedido dp ON pz.id_pizza = dp.id_pizza
JOIN pedidos p ON dp.id_pedido = p.id_pedido
WHERE p.estado != 'cancelado'
GROUP BY pz.id_pizza, pz.nombre, pz.tamano
ORDER BY total_unidades_vendidas DESC;
-- 3. Pedidos por repartidor (JOIN)
SELECT 
    r.nombre AS repartidor,
    r.zona_asignada,
    p.id_pedido,
    c.nombre AS cliente,
    c.direccion,
    d.hora_salida,
    d.hora_entrega
FROM repartidores r
JOIN domicilios d ON r.id_repartidor = d.id_repartidor
JOIN pedidos p ON d.id_pedido = p.id_pedido
JOIN clientes c ON p.id_cliente = c.id_cliente
ORDER BY r.nombre, d.hora_salida DESC;

-- 4. Promedio de entrega por zona (AVG y JOIN)
SELECT 
    r.zona_asignada AS zona,
    COUNT(d.id_domicilio) AS total_domicilios,
    ROUND(AVG(d.distancia_km), 2) AS distancia_promedio_km,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, d.hora_salida, d.hora_entrega)), 1) AS tiempo_promedio_entrega_min
FROM repartidores r
JOIN domicilios d ON r.id_repartidor = d.id_repartidor
WHERE d.hora_entrega IS NOT NULL
GROUP BY r.zona_asignada;

-- 5. Clientes que gastaron más de 50,000 (HAVING)
SELECT 
    c.nombre AS cliente,
    c.telefono,
    COUNT(p.id_pedido) AS total_pedidos,
    SUM(p.total) AS total_gastado
FROM clientes c
JOIN pedidos p ON c.id_cliente = p.id_cliente
WHERE p.estado != 'cancelado'
GROUP BY c.id_cliente, c.nombre, c.telefono
HAVING total_gastado > 50000
ORDER BY total_gastado DESC;

-- 6. Búsqueda por coincidencia de nombre de pizza (LIKE)
SELECT id_pizza, nombre, tamano, precio_base, tipo
FROM pizzas
WHERE nombre LIKE '%Pepperoni%' OR nombre LIKE '%Especial%';


-- 7. Subconsulta: Clientes frecuentes (más de 5 pedidos en el mes)
SELECT c.id_cliente, c.nombre, c.telefono, c.correo_electronico
FROM clientes c
WHERE (
    SELECT COUNT(*) 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente 
      AND MONTH(p.fecha_hora) = 7 
      AND YEAR(p.fecha_hora) = 2026
      AND p.estado != 'cancelado'
) > 5;
