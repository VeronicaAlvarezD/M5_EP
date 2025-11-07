# Proyecto: Gestión de Inventario - Base de Datos (MySQL)

Este repositorio contiene la implementación SQL de una base de datos relacional para la gestión de inventario en una empresa de ventas. Está pensada para uso académico y como evidencia del portafolio del curso.

## Estructura del repositorio

- `Modulo5.sql` — Archivo principal que contiene:
  - Creación de la base de datos y tablas (`productos`, `proveedores`, `transacciones`).
  - Restricciones (PRIMARY KEY, FOREIGN KEY, CHECK).
  - Ejemplos de consultas básicas, DML (INSERT/UPDATE/DELETE), transacciones (START TRANSACTION/COMMIT/ROLLBACK) y consultas complejas (JOINs, agregaciones y subconsultas).

- `Diseño Conceptual del Modelo Entidad-Relación.drawio` — Diagrama ER (si aplica). 
- `Ev_modulo_5.py`, `M5_Evaluación del módulo.docx`, `Modulo_5.mwb` y `Modulo_5.mwb.bak` — archivos complementarios del proyecto.

> Nota: Asegúrate de subir este README y `Modulo5.sql` a GitHub en una carpeta organizada. Se recomienda realizar al menos tres commits documentando cambios (por ejemplo: `1-init-structure`, `2-add-sql-schema`, `3-add-queries-and-transactions`).

## Resumen del diseño (explicación sencilla)

Entidades principales:
- Productos: almacena los artículos vendidos (id, nombre, descripción, precio, cantidad en inventario).
- Proveedores: información de quienes suministran productos (id, nombre, dirección, teléfono, email).
- Transacciones: registra movimientos de inventario (compra o venta) con referencia a producto y proveedor.

Relaciones:
- `transacciones.id_producto` -> `productos.id_producto` (FK).
- `transacciones.id_proveedor` -> `proveedores.id_proveedor` (FK).

Claves y restricciones:
- Se usan claves primarias autoincrementales para identificar filas.
- Restricciones CHECK para evitar precio <= 0 o inventario negativo.
- Integridad referencial mediante FOREIGN KEYS con `ON UPDATE CASCADE` y `ON DELETE RESTRICT`.

Normalización:
- El modelo está normalizado hasta 3NF: cada tabla representa una entidad y no hay campos repetidos ni dependencias transitivas.

## Cómo ejecutar las consultas (MySQL en Windows)

1. Abrir MySQL Workbench y ejecutar el contenido de `Modulo5.sql`.

O mediante línea de comandos (PowerShell):

```powershell
# Importante: sustituye USER y DB_PASSWORD según tu entorno
mysql -u USER -p DB_PASSWORD < "C:\Users\Veronica\Desktop\FULLSTACK\MODULO #5\M5_Evaluación del módulo\Modulo5.sql"
```

Alternativa para ejecutar paso a paso desde el cliente `mysql`:

```powershell
mysql -u USER -p
# luego en el prompt de mysql:
SOURCE C:/Users/Veronica/Desktop/FULLSTACK/MODULO #5/M5_Evaluación del módulo/Modulo5.sql;
```

## Ejemplos relevantes (qué hacen)

- Recuperar productos disponibles:
  ```sql
  SELECT * FROM productos WHERE cantidad_inventario > 0;
  ```

- Registrar una compra (transacción atómica con control manual):
  ```sql
  SET autocommit = 0;
  START TRANSACTION;
  INSERT INTO transacciones (tipo, fecha, cantidad, id_producto, id_proveedor)
    VALUES ('compra', CURRENT_DATE, 10, 1, 1);
  UPDATE productos SET cantidad_inventario = cantidad_inventario + 10 WHERE id_producto = 1;
  COMMIT;
  ```

- Total de ventas de un producto en el mes anterior:
  ```sql
  SELECT p.nombre, SUM(t.cantidad) AS total_vendido
  FROM transacciones t
  JOIN productos p ON t.id_producto = p.id_producto
  WHERE t.tipo = 'venta'
    AND MONTH(t.fecha) = MONTH(CURRENT_DATE - INTERVAL 1 MONTH)
    AND YEAR(t.fecha) = YEAR(CURRENT_DATE - INTERVAL 1 MONTH)
  GROUP BY p.nombre;
  ```

## Verificación y pruebas recomendadas

1. Crear datos de prueba (INSERT) para al menos 3 productos, 2 proveedores y varias transacciones de compra/venta.
2. Ejecutar consultas de agregación (`SUM`, `COUNT`) para verificar totales.
3. Probar la transacción (START TRANSACTION / ROLLBACK) provocando un error intermedio para comprobar que el ROLLBACK revierte los cambios.
4. Probar eliminación de proveedor/producto con `ON DELETE RESTRICT` para confirmar que las relaciones impiden borrados no deseados.

## Observaciones sobre cumplimiento de requisitos

Lo que está incluido en `Modulo5.sql`:
- Creación de BD y tablas con claves PK/FK y CHECK.
- Consultas básicas (SELECT, WHERE).
- Ejemplos DML: INSERT, UPDATE, DELETE.
- Uso de transacciones: `SET autocommit = 0`, `START TRANSACTION`, `COMMIT`, `ROLLBACK`.
- Consultas complejas con JOINs y agregaciones.

Posibles mejoras para alcanzar una evaluación 10/10 (recomendadas):
- Incluir más datos de ejemplo con un script `seed.sql` que inserte varios registros para pruebas automáticas.
- Añadir índices (CREATE INDEX) si se esperan consultas sobre columnas específicas (por ejemplo, `fecha` o `id_producto`) para mostrar conocimiento de rendimiento.
- Añadir comentarios SQL explicativos dentro de `Modulo5.sql` para cada bloque, detallando intención y resultados esperados.
- Incluir un diagrama ER (exportado como PNG) en la carpeta `docs/` y un `README.md` por carpeta si se separa en subcarpetas.
- Añadir tests simples (un script Python o SQL) que verifiquen que tras registrar una venta el inventario decrece y que las transacciones quedan registradas.

## Sugerencia de commits para GitHub (mínimo 3)

1. `init: add Modulo5.sql and ER diagram`
2. `feat: add queries, DML examples and transactions`
3. `chore: add README and usage instructions`

## Conclusión

He revisado `Modulo5.sql` y contiene la mayoría de los elementos requeridos por la rúbrica. He añadido este `README.md` detallado en la carpeta del proyecto para que puedas subirlo al repositorio como evidencia. Si quieres, puedo:

- Generar el `seed.sql` con datos de prueba (recomendado).
- Añadir un pequeño script en Python para automatizar las pruebas (por ejemplo: insertar datos, ejecutar venta y comprobar inventario).
- Exportar un diagrama ER en PNG desde el archivo `.drawio` si me indicas que lo quieres generado aquí.

Indícame qué prefieres que haga a continuación y lo implemento.
