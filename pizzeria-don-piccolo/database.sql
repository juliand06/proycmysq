-- Proyecto: Sistema de Gestión Pizzería Don Piccolo
-- Materia: MySQL 2
-- Creación de la base de datos, tablas y datos de prueba

DROP DATABASE IF EXISTS pizzeria_don_piccolo;
CREATE DATABASE pizzeria_don_piccolo;
USE pizzeria_don_piccolo;

-- Tabla de clientes
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de ingredientes (se agrega costo unitario para calcular ganancias)
CREATE TABLE ingredientes (
    id_ingrediente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    stock_actual DECIMAL(10, 2) NOT NULL DEFAULT 0,
    stock_minimo DECIMAL(10, 2) NOT NULL DEFAULT 100,
    costo_unitario DECIMAL(10, 2) NOT NULL
);

-- Tabla de pizzas
CREATE TABLE pizzas (
    id_pizza INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    tamano ENUM('Pequeña', 'Mediana', 'Grande') NOT NULL,
    precio_base DECIMAL(10, 2) NOT NULL,
    tipo ENUM('vegetariana', 'especial', 'clasica') NOT NULL
);

-- Tabla intermedia para relacionar qué ingredientes lleva cada pizza
CREATE TABLE pizza_ingredientes (
    id_pizza INT NOT NULL,
    id_ingrediente INT NOT NULL,
    cantidad_requerida DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pizza, id_ingrediente),
    FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza) ON DELETE CASCADE,
    FOREIGN KEY (id_ingrediente) REFERENCES ingredientes(id_ingrediente) ON DELETE RESTRICT
);

-- Tabla de repartidores
CREATE TABLE repartidores (
    id_repartidor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    zona_asignada VARCHAR(50) NOT NULL,
    estado ENUM('disponible', 'no disponible') DEFAULT 'disponible'
);

-- Cabecera de los pedidos
CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_hora DATETIME DEFAULT CURRENT_TIMESTAMP,
    metodo_pago ENUM('efectivo', 'tarjeta', 'app') NOT NULL,
    estado ENUM('pendiente', 'en preparación', 'entregado', 'cancelado') DEFAULT 'pendiente',
    total DECIMAL(10, 2) DEFAULT 0,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE RESTRICT
);

-- Detalle de las pizzas que van en cada pedido
CREATE TABLE detalle_pedido (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_pizza INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza) ON DELETE RESTRICT
);

-- Tabla de domicilios (asociada 1 a 1 con el pedido)
CREATE TABLE domicilios (
    id_domicilio INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT UNIQUE NOT NULL,
    id_repartidor INT NOT NULL,
    hora_salida DATETIME NOT NULL,
    hora_entrega DATETIME NULL,
    distancia_km DECIMAL(5, 2) NOT NULL,
    costo_envio DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_repartidor) REFERENCES repartidores(id_repartidor) ON DELETE RESTRICT
);

-- Tabla para el trigger de auditoría de precios
CREATE TABLE historial_precios (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_pizza INT NOT NULL,
    precio_anterior DECIMAL(10, 2) NOT NULL,
    precio_nuevo DECIMAL(10, 2) NOT NULL,
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_pizza) REFERENCES pizzas(id_pizza) ON DELETE CASCADE
);

-- --- INSERCIÓN DE DATOS DE PRUEBA ---

-- Ingredientes (medidos en gramos o unidades)
INSERT INTO ingredientes (nombre, stock_actual, stock_minimo, costo_unitario) VALUES
('Queso Mozzarella (g)', 5000, 1000, 25),
('Salsa de Tomate (g)', 4000, 800, 15),
('Masa Pizza (unidad)', 100, 20, 1500),
('Pepperoni (g)', 2000, 500, 45),
('Champiñones (g)', 300, 500, 30), -- dejamos este stock bajo para probar la vista
('Jamón (g)', 2500, 600, 35),
('Piña (g)', 1500, 400, 20),
('Pimentón (g)', 800, 300, 18);

-- Pizzas disponibles
INSERT INTO pizzas (nombre, tamano, precio_base, tipo) VALUES
('Margarita', 'Mediana', 25000, 'clasica'),
('Pepperoni Especial', 'Grande', 35000, 'especial'),
('Hawaiana', 'Mediana', 28000, 'clasica'),
('Huerto Verde', 'Grande', 32000, 'vegetariana');

-- Recetas (ingredientes por pizza)
INSERT INTO pizza_ingredientes (id_pizza, id_ingrediente, cantidad_requerida) VALUES
(1, 3, 1), (1, 2, 150), (1, 1, 200),
(2, 3, 1), (2, 2, 200), (2, 1, 250), (2, 4, 150),
(3, 3, 1), (3, 2, 150), (3, 1, 200), (3, 6, 100), (3, 7, 100),
(4, 3, 1), (4, 2, 200), (4, 1, 200), (4, 5, 120), (4, 8, 100);

-- Clientes
INSERT INTO clientes (nombre, telefono, direccion, correo_electronico) VALUES
('Andrés Gómez', '3001112233', 'Carrera 27 # 45-10', 'andres@email.com'),
('Valentina Ríos', '3102223344', 'Calle 56 # 12-30', 'valentina@email.com'),
('Camila Duarte', '3153334455', 'Avenida 33 # 8-15', 'camila@email.com'),
('Santiago Martínez', '3204445566', 'Calle 10 # 5-20', 'santiago@email.com');

-- Repartidores
INSERT INTO repartidores (nombre, zona_asignada, estado) VALUES
('Carlos Pérez', 'Norte', 'disponible'),
('Luis Rodríguez', 'Centro', 'disponible'),
('Jorge Mendoza', 'Sur', 'no disponible');

-- Pedidos (el cliente 1 tiene 6 pedidos para cumplir el requisito de cliente frecuente)
INSERT INTO pedidos (id_cliente, fecha_hora, metodo_pago, estado, total) VALUES
(1, '2026-07-01 12:30:00', 'tarjeta', 'entregado', 35000),
(1, '2026-07-03 19:45:00', 'app', 'entregado', 28000),
(1, '2026-07-05 20:15:00', 'efectivo', 'entregado', 53000),
(1, '2026-07-08 13:00:00', 'tarjeta', 'entregado', 25000),
(1, '2026-07-10 21:00:00', 'app', 'entregado', 60000),
(1, '2026-07-12 18:30:00', 'efectivo', 'entregado', 32000),
(2, '2026-07-02 14:00:00', 'efectivo', 'entregado', 35000),
(3, '2026-07-11 20:00:00', 'tarjeta', 'en preparación', 28000);

-- Detalle de cada pedido
INSERT INTO detalle_pedido (id_pedido, id_pizza, cantidad, precio_unitario) VALUES
(1, 2, 1, 35000),
(2, 3, 1, 28000),
(3, 1, 1, 25000), (3, 3, 1, 28000),
(4, 1, 1, 25000),
(5, 2, 1, 35000), (5, 1, 1, 25000),
(6, 4, 1, 32000),
(7, 2, 1, 35000),
(8, 3, 1, 28000);

-- Domicilios realizados
INSERT INTO domicilios (id_pedido, id_repartidor, hora_salida, hora_entrega, distancia_km, costo_envio) VALUES
(1, 1, '2026-07-01 12:45:00', '2026-07-01 13:10:00', 3.5, 4000),
(2, 2, '2026-07-03 20:00:00', '2026-07-03 20:25:00', 2.0, 3000),
(3, 1, '2026-07-05 20:30:00', '2026-07-05 20:55:00', 4.0, 4500),
(4, 2, '2026-07-08 13:15:00', '2026-07-08 13:35:00', 1.5, 3000),
(5, 1, '2026-07-10 21:15:00', '2026-07-10 21:45:00', 5.0, 5000),
(6, 2, '2026-07-12 18:45:00', '2026-07-12 19:10:00', 2.5, 3500),
(7, 1, '2026-07-02 14:15:00', '2026-07-02 14:40:00', 3.0, 4000),
(8, 3, '2026-07-11 20:20:00', NULL, 6.0, 6000); -- el último pedido todavía no tiene hora de entrega