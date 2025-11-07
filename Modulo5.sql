-- 2. Creación de la BD y Tablas
CREATE DATABASE gestion_inventario;
USE gestion_inventario;

CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL CHECK (precio > 0),
    cantidad_inventario INT NOT NULL CHECK (cantidad_inventario >= 0)
);

CREATE TABLE proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(255),
    telefono VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE transacciones (
    id_transaccion INT AUTO_INCREMENT PRIMARY KEY,
    tipo ENUM('compra','venta') NOT NULL,
    fecha DATE NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    id_producto INT NOT NULL,
    id_proveedor INT,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 3. Consultas básicas
-- Productos disponibles
SELECT * FROM productos WHERE cantidad_inventario > 0;

-- Proveedores de un producto específico
SELECT DISTINCT p.nombre 
FROM proveedores p
JOIN transacciones t ON p.id_proveedor = t.id_proveedor
WHERE t.tipo = 'compra';

-- Transacciones en una fecha específica
SELECT * FROM transacciones WHERE fecha = '2025-09-18';

-- Total de productos vendidos
SELECT SUM(cantidad) AS total_vendido
FROM transacciones
WHERE tipo = 'venta';

-- 4. Manipulación de Datos (DML)
-- Insertar datos
INSERT INTO productos (nombre, descripcion, precio, cantidad_inventario)
VALUES ('Monitor', 'Monitor LED 24"', 120.00, 10);

INSERT INTO proveedores (nombre, direccion, telefono, email)
VALUES ('Tech Solutions', 'Av. Principal 123', '987654321', 'ventas@tech.com');

INSERT INTO transacciones (tipo, fecha, cantidad, id_producto, id_proveedor)
VALUES ('compra', CURRENT_DATE, 50, 1, 1);

-- Actualizar inventario tras una venta
UPDATE productos SET cantidad_inventario = cantidad_inventario - 2 WHERE id_producto = 1;

-- Eliminar un producto si ya no está disponible
DELETE FROM productos WHERE id_producto = 1 AND cantidad_inventario = 0;


-- 5. Transacciones SQL 
-- Desactivar AUTOCOMMIT para iniciar una transacción manual
SET autocommit = 0;

-- Iniciar la transacción
START TRANSACTION;

-- 1. Insertar la transacción de compra
INSERT INTO transacciones (tipo, fecha, cantidad, id_producto, id_proveedor)
VALUES ('compra', CURRENT_DATE, 50, 1, 2);

-- 2. Actualizar el inventario del producto
UPDATE productos
SET cantidad_inventario = cantidad_inventario + 50
WHERE id_producto = 1;

-- Si todo salió bien, confirmamos los cambios
COMMIT;

-- Si algo sale mal y quieres deshacer el cambio, ejecuta:
ROLLBACK;


-- 6. Consultas complejas
-- Consulta para obtener el total de ventas de un producto en el mes anterior
SELECT 
    p.nombre AS producto,
    SUM(t.cantidad) AS total_vendido
FROM transacciones t
INNER JOIN productos p ON t.id_producto = p.id_producto
WHERE t.tipo = 'venta'
  AND MONTH(t.fecha) = MONTH(CURRENT_DATE - INTERVAL 1 MONTH)
  AND YEAR(t.fecha) = YEAR(CURRENT_DATE - INTERVAL 1 MONTH)
GROUP BY p.nombre;

-- INNER JOIN: Muestra solo productos que tienen transacciones registradas
SELECT 
    p.nombre AS producto,
    pr.nombre AS proveedor,
    t.tipo AS tipo_transaccion,
    t.fecha, t.cantidad
FROM transacciones t
INNER JOIN productos p ON t.id_producto = p.id_producto
INNER JOIN proveedores pr ON t.id_proveedor = pr.id_proveedor;

-- LEFT JOIN: Muestra todos los productos aunque no tengan transacciones
SELECT 
    p.nombre AS producto,
    pr.nombre AS proveedor,
    t.tipo AS tipo_transaccion,
    t.fecha, t.cantidad
FROM productos p
LEFT JOIN transacciones t ON p.id_producto = t.id_producto
LEFT JOIN proveedores pr ON t.id_proveedor = pr.id_proveedor;




