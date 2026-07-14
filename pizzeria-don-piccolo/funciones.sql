-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Funciones y Procedimientos Almacenados

USE pizzeria_don_piccolo;

DROP FUNCTION IF EXISTS calcular_total_pedido;
DROP FUNCTION IF EXISTS calcular_ganancia_diaria;
DROP PROCEDURE IF EXISTS registrar_entrega_domicilio;

DELIMITER //

-- Función 1: Calcular total del pedido (pizzas + envío + 19% IVA)
CREATE FUNCTION calcular_total_pedido(p_id_pedido INT) 
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_envio DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_total DECIMAL(10, 2) DEFAULT 0;

    -- Sumamos los precios del detalle
    SELECT COALESCE(SUM(cantidad * precio_unitario), 0) 
    INTO v_subtotal
    FROM detalle_pedido 
    WHERE id_pedido = p_id_pedido;

    -- Buscamos el costo de envío si tiene domicilio
    SELECT COALESCE(costo_envio, 0) 
    INTO v_envio
    FROM domicilios 
    WHERE id_pedido = p_id_pedido;

    -- Aplicamos el 19% de IVA
    SET v_total = (v_subtotal + v_envio) * 1.19;

    RETURN v_total;
END //

-- Función 2: Calcular la ganancia diaria (ventas - costo de insumos)
CREATE FUNCTION calcular_ganancia_diaria(p_fecha DATE) 
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_ventas DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_costo DECIMAL(10, 2) DEFAULT 0;

    -- Sumamos las ventas del día que no hayan sido canceladas
    SELECT COALESCE(SUM(total), 0) 
    INTO v_ventas
    FROM pedidos 
    WHERE DATE(fecha_hora) = p_fecha AND estado != 'cancelado';

    -- Calculamos cuánto costaron los ingredientes que se gastaron
    SELECT COALESCE(SUM(dp.cantidad * pi.cantidad_requerida * i.costo_unitario), 0)
    INTO v_costo
    FROM pedidos p
    JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
    JOIN pizza_ingredientes pi ON dp.id_pizza = pi.id_pizza
    JOIN ingredientes i ON pi.id_ingrediente = i.id_ingrediente
    WHERE DATE(p.fecha_hora) = p_fecha AND p.estado != 'cancelado';

    RETURN v_ventas - v_costo;
END //

-- Procedimiento: Guardar la hora de entrega y pasar el pedido a entregado
CREATE PROCEDURE registrar_entrega_domicilio(
    IN p_id_domicilio INT, 
    IN p_hora_entrega DATETIME
)
BEGIN
    DECLARE v_id_pedido INT;

    SELECT id_pedido INTO v_id_pedido 
    FROM domicilios 
    WHERE id_domicilio = p_id_domicilio;

    -- Actualizamos la entrega del domicilio
    UPDATE domicilios 
    SET hora_entrega = p_hora_entrega 
    WHERE id_domicilio = p_id_domicilio;

    -- Cambiamos el estado del pedido
    UPDATE pedidos 
    SET estado = 'entregado' 
    WHERE id_pedido = v_id_pedido;

    -- Actualizamos el total por si las dudas
    UPDATE pedidos 
    SET total = calcular_total_pedido(v_id_pedido) 
    WHERE id_pedido = v_id_pedido;
END //

DELIMITER ;