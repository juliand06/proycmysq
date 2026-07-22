--uso la misma base de datos que en el proyecto 
use pizzeria_don_piccolo

--limpio las tablas

DROP TABLE IF EXISTS detalle_pedidos;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS pizzas;
DROP TABLE IF EXISTS clientes;
--tabla clientes: registro de clientes en la pizzeria
create table clientes(
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE
)

-- Tabla Pizzas: Catálogo de productos ofrecidos con su precio base
CREATE TABLE pizzas (
    id_pizza INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    descripcion TEXT,
    precio_unitario DECIMAL(10, 2) NOT NULL
);

-- Tabla Pedidos: Registrar la información general de la orden
CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metodo_pago ENUM('Efectivo', 'Tarjeta', 'Transferencia') NOT NULL,
    estado ENUM('pendiente', 'en preparacion', 'entregado', 'cancelado') NOT NULL DEFAULT 'pendiente',
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE CASCADE
);

-- Tabla Detalle_Pedidos: Relación N:M entre Pedidos y Pizzas
CREATE TABLE detalle_pedidos (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_pizza INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_historico DECIMAL(10, 2) NOT NULL, -- Guarda el precio al momento de la compra
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza) ON DELETE CASCADE
);

--insertar datos

-- Insertar Clientes
INSERT INTO clientes (nombre, telefono, direccion, email) VALUES
('Carlos Mendoza', '3101234567', 'Calle 45 # 22-10', 'carlos@mail.com'),
('María Rodríguez', '3209876543', 'Carrera 15 # 8-30', 'maria@mail.com'),
('Andrés Gómez', '3005554433', 'Avenida 19 # 100-05', 'andres@mail.com');

--insertar datos de la tabla pizzas
INSERT INTO pizzas (nombre, descripcion, precio_unitario) VALUES
('Hawaiana', 'Jamón, piña y queso mozzarella', 25000.00),
('Pepperoni', 'Doble pepperoni y queso mozzarella', 28000.00),
('Cuatro Quesos', 'Mozzarella, parmesano, gorgonzola y provolone', 32000.00),
('Carnes', 'Pepperoni, jamón, tocineta y carne molida', 35000.00);

-- Insertar datos de la tabla de pedidos
INSERT INTO pedidos (id_cliente, fecha_pedido, metodo_pago, estado) VALUES
(1, '2026-07-22 18:30:00', 'Efectivo', 'entregado'),
(2, '2026-07-22 19:10:00', 'Tarjeta', 'en preparacion'),
(3, '2026-07-22 19:25:00', 'Transferencia', 'pendiente'),
(1, '2026-07-22 19:40:00', 'Efectivo', 'cancelado');

--insertar datos de la tabla detalle_pedidos
INSERT INTO detalle_pedidos (id_pedido, id_pizza, cantidad, precio_historico) VALUES
(1, 1, 2, 25000.00), -- Pedido 1: 2 Hawaianas
(1, 2, 1, 28000.00), -- Pedido 1: 1 Pepperoni
(2, 3, 1, 32000.00), -- Pedido 2: 1 Cuatro Quesos
(3, 4, 1, 35000.00), -- Pedido 3: 1 Carnes
(3, 2, 1, 28000.00), -- Pedido 3: 1 Pepperoni
(4, 1, 1, 25000.00); -- Pedido 4: 1 Hawaiana


-- !!CREACION DE CONSULTAS!!
--consulta muestra las órdenes pendientes o en preparación ordenadas por fecha para prioridad de atención.
select 
p.id_pedido,
    c.nombre AS cliente,
    c.telefono,
    p.estado,
    p.fecha_pedido

from pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
WHERE p.estado IN ('pendiente', 'en preparacion')
ORDER BY p.fecha_pedido ASC;

--consulta calcula el subtotal por pizza y el gran total acumulado
SELECT 
    p.id_pedido,
    c.nombre AS cliente,
    pz.nombre AS pizza,
    dp.cantidad,
    dp.precio_historico AS precio_unitario,
    (dp.cantidad * dp.precio_historico) AS subtotal
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
JOIN detalle_pedidos dp ON p.id_pedido = dp.id_pedido
JOIN pizzas pz ON dp.id_pizza = pz.id_pizza
WHERE p.id_pedido = 1;

-- consulta agrupa los ingresos según el método de pago para control de caja.
SELECT 
    p.metodo_pago,
    COUNT(DISTINCT p.id_pedido) AS total_pedidos_entregados,
    SUM(dp.cantidad * dp.precio_historico) AS ingresos_totales
FROM pedidos p
JOIN detalle_pedidos dp ON p.id_pedido = dp.id_pedido
WHERE p.estado = 'entregado'
GROUP BY p.metodo_pago;

-- consulta cambia el estado del pedido #3 de 'pendiente' a 'en preparacion'
UPDATE pedidos 
SET estado = 'en preparacion' 
WHERE id_pedido = 3;