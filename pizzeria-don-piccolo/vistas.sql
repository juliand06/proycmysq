-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Vistas para reportes

USE pizzeria_don_piccolo;

-- Vista 1: Resumen total por cliente
CREATE OR REPLACE VIEW vista_resumen_clientes AS
SELECT 
    c.id_cliente,
    c.nombre AS nombre_cliente,
    COUNT(p.id_pedido) AS cantidad_pedidos,
    COALESCE(SUM(p.total), 0) AS total_gastado
FROM clientes c
LEFT JOIN pedidos p ON c.id_cliente = p.id_cliente AND p.estado != 'cancelado'
GROUP BY c.id_cliente, c.nombre;

-- Vista 2: Rendimiento y tiempos de los repartidores
CREATE OR REPLACE VIEW vista_desempeno_repartidores AS
SELECT 
    r.id_repartidor,
    r.nombre AS nombre_repartidor,
    r.zona_asignada,
    COUNT(d.id_domicilio) AS numero_entregas,
    COALESCE(ROUND(AVG(TIMESTAMPDIFF(MINUTE, d.hora_salida, d.hora_entrega)), 1), 0) AS tiempo_promedio_minutos
FROM repartidores r
LEFT JOIN domicilios d ON r.id_repartidor = d.id_repartidor AND d.hora_entrega IS NOT NULL
GROUP BY r.id_repartidor, r.nombre, r.zona_asignada;

-- Vista 3: Ingredientes que están por debajo del stock mínimo
CREATE OR REPLACE VIEW vista_alertas_stock AS
SELECT 
    id_ingrediente,
    nombre AS ingrediente,
    stock_actual,
    stock_minimo,
    (stock_minimo - stock_actual) AS cantidad_a_reponer
FROM ingredientes
WHERE stock_actual <= stock_minimo;