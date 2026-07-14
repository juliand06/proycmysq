-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Triggers del sistema para automatizar tareas

USE pizzeria_don_piccolo;

DROP TRIGGER IF EXISTS trg_actualizar_stock;
DROP TRIGGER IF EXISTS trg_auditoria_precios;
DROP TRIGGER IF EXISTS trg_liberar_repartidor;

DELIMITER //

-- Trigger 1: Restar inventario al vender una pizza
CREATE TRIGGER trg_actualizar_stock
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    UPDATE ingredientes i
    JOIN pizza_ingredientes pi ON i.id_ingrediente = pi.id_ingrediente
    SET i.stock_actual = i.stock_actual - (pi.cantidad_requerida * NEW.cantidad)
    WHERE pi.id_pizza = NEW.id_pizza;
END //

-- Trigger 2: Guardar historial cuando se cambie el precio de una pizza
CREATE TRIGGER trg_auditoria_precios
AFTER UPDATE ON pizzas
FOR EACH ROW
BEGIN
    IF OLD.precio_base <> NEW.precio_base THEN
        INSERT INTO historial_precios (id_pizza, precio_anterior, precio_nuevo, fecha_cambio)
        VALUES (NEW.id_pizza, OLD.precio_base, NEW.precio_base, NOW());
    END IF;
END //

-- Trigger 3: Poner al repartidor disponible apenas termine el domicilio
CREATE TRIGGER trg_liberar_repartidor
AFTER UPDATE ON domicilios
FOR EACH ROW
BEGIN
    IF OLD.hora_entrega IS NULL AND NEW.hora_entrega IS NOT NULL THEN
        UPDATE repartidores 
        SET estado = 'disponible' 
        WHERE id_repartidor = NEW.id_repartidor;
    END IF;
END //

DELIMITER ;