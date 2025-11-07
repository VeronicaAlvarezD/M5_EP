# Resumen rápido de `Modulo5.sql`

Este archivo implementa una base de datos MySQL para la gestión de inventario con las tablas principales: `productos`, `proveedores` y `transacciones`.

DDL principal (resumen):

```sql
CREATE DATABASE gestion_inventario;
USE gestion_inventario;

CREATE TABLE productos (
  id_producto INT AUTO_INCREMENT PRIMARY KEY,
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
  FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);
```

Ejemplos DML y operaciones clave:

```sql
-- Insertar ejemplo
INSERT INTO productos (nombre, descripcion, precio, cantidad_inventario)
VALUES ('Monitor', 'Monitor LED 24"', 120.00, 10);

INSERT INTO proveedores (nombre, direccion, telefono, email)
VALUES ('Tech Solutions', 'Av. Principal 123', '987654321', 'ventas@tech.com');

-- Registrar transacción (ejemplo corregido: incluye id_proveedor)
INSERT INTO transacciones (tipo, fecha, cantidad, id_producto, id_proveedor)
VALUES ('compra', CURRENT_DATE, 50, 1, 1);

-- Actualizar inventario tras venta
UPDATE productos SET cantidad_inventario = cantidad_inventario - 2 WHERE id_producto = 1;

-- Eliminar producto si sin stock
DELETE FROM productos WHERE id_producto = 1 AND cantidad_inventario = 0;
```

Transacciones (atomización):

```sql
SET autocommit = 0;
START TRANSACTION;
  INSERT INTO transacciones (tipo, fecha, cantidad, id_producto, id_proveedor)
    VALUES ('compra', CURRENT_DATE, 50, 1, 2);
  UPDATE productos SET cantidad_inventario = cantidad_inventario + 50 WHERE id_producto = 1;
COMMIT;
-- ROLLBACK en caso de error
```

Consultas importantes (ejemplos):

```sql
-- Productos disponibles
SELECT * FROM productos WHERE cantidad_inventario > 0;

-- Total vendido por producto (mes anterior)
SELECT p.nombre, SUM(t.cantidad) AS total_vendido
FROM transacciones t
JOIN productos p ON t.id_producto = p.id_producto
WHERE t.tipo = 'venta'
  AND MONTH(t.fecha) = MONTH(CURRENT_DATE - INTERVAL 1 MONTH)
  AND YEAR(t.fecha) = YEAR(CURRENT_DATE - INTERVAL 1 MONTH)
GROUP BY p.nombre;

-- JOIN ejemplo
SELECT t.*, p.nombre AS producto, pr.nombre AS proveedor
FROM transacciones t
INNER JOIN productos p ON t.id_producto = p.id_producto
LEFT JOIN proveedores pr ON t.id_proveedor = pr.id_proveedor;
```

Notas rápidas:
- `id_proveedor` puede ser NULL si se permiten transacciones sin proveedor; si no, agregar NOT NULL.
- Añadir un `seed.sql` con datos de prueba y comentarios en `Modulo5.sql` mejora la entrega para el portafolio.

Archivo: `Modulo5.sql` — contiene los scripts completos. Este README es un resumen para referencia rápida.

