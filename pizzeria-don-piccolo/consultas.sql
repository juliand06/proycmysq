-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Consultas SQL requeridas para el proyecto

USE pizzeria_don_piccolo;

-- 1. Clientes con pedidos entre dos fechas (BETWEEN)
select 
p.id_pedido,
    c.nombre AS cliente,
    c.telefono,
    p.estado,
    p.fecha_pedido
from pedidos p
JOIN pedidos p ON c.id_cliente = p.id_cliente
WHERE p.fecha_hora BETWEEN '2026-07-01 00:00:00' AND '2026-07-05 23:59:59'
ORDER BY p.fecha_hora DESC;

-- 2. Pizzas más vendidas (GROUP BY y COUNT/SUM)
SELECT 
    p.id_pedido,
    c.nombre AS cliente,
    pz.nombre AS pizza,
    dp.cantidad,
    dp.precio_historico AS precio_unitario,
    (dp.cantidad * dp.precio_historico) AS subtotal
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
WHERE p.estado IN ('pendiente', 'en preparacion')
ORDER BY p.fecha_pedido ASC;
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
JOIN clientes c ON p.id_cliente = c.id_cliente
JOIN detalle_pedidos dp ON p.id_pedido = dp.id_pedido
JOIN pizzas pz ON dp.id_pizza = pz.id_pizza
WHERE p.id_pedido = 1;

-- 5. Clientes que gastaron más de 50,000 (HAVING)
SELECT 
    p.metodo_pago,
    COUNT(DISTINCT p.id_pedido) AS total_pedidos_entregados,
    SUM(dp.cantidad * dp.precio_historico) AS ingresos_totales
FROM pedidos p
JOIN pedidos p ON c.id_cliente = p.id_cliente
WHERE p.estado != 'cancelado'
GROUP BY c.id_cliente, c.nombre, c.telefono
HAVING total_gastado > 50000
ORDER BY total_gastado DESC;

-- 6. Búsqueda por coincidencia de nombre de pizza (LIKE)
SELECT id_pizza, nombre, tamano, precio_base, tipo
FROM pizzas
JOIN detalle_pedidos dp ON p.id_pedido = dp.id_pedido
WHERE p.estado = 'entregado'
GROUP BY p.metodo_pago;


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
--actualizar el estado del pedido #3 de 'pendiente' a 'en preparacion'
UPDATE pedidos 
SET estado = 'en preparacion' 
WHERE id_pedido = 3;