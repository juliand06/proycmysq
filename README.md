# Sistema de Gestión para Pizzería Don Piccolo

Este proyecto es una base de datos relacional desarrollada para la materia **MySQL 2**. Su objetivo es mejorar el control y la organización de la pizzería, automatizando los pedidos, las entregas a domicilio y el inventario de ingredientes para evitar errores en los registros manuales.

## Archivos del proyecto

Para que el sistema funcione correctamente sin errores de dependencias, los scripts deben ejecutarse en la terminal o en MySQL Workbench en el siguiente orden:

1. `database.sql`: Crea la base de datos, las tablas con sus llaves foráneas y los datos de prueba.
2. `funciones.sql`: Crea las funciones para calcular los precios y ganancias, además de un procedimiento para cerrar domicilios.
3. `triggers.sql`: Activa los disparadores que restan stock y auditan cambios.
4. `vistas.sql`: Genera las vistas para consultar reportes rápidamente.
5. `consultas.sql`: Contiene los ejercicios y consultas analíticas solicitadas.

## Explicación del modelo y tablas

El diseño separa la información para no repetir datos innecesariamente:
- **clientes**: Guarda los datos de contacto y sirve para identificar a los clientes más frecuentes.
- **ingredientes**: Lleva el stock en gramos o unidades. Tiene un campo de costo unitario para calcular cuánto cuesta preparar una pizza.
- **pizzas**: Contiene el catálogo del menú con su tamaño y tipo.
- **pizza_ingredientes**: Es una tabla intermedia que funciona como la receta. Conecta las pizzas con los ingredientes para saber qué cantidad se gasta en cada orden.
- **pedidos**: Es el encabezado de la orden (cliente, fecha, pago y total).
- **detalle_pedido**: Especifica cuántas y cuáles pizzas se llevaron en una orden.
- **repartidores**: Lleva el control del personal de entregas, sus zonas y si están disponibles.
- **domicilios**: Se vincula a un pedido para calcular distancias, costos y tiempos de entrega.
- **historial_precios**: Guarda automáticamente los precios anteriores si alguien cambia el costo de una pizza en el sistema.

## Ejemplos de uso

### 1. Registrar que un domicilio ya fue entregado
En los datos de prueba, el domicilio #8 todavía no tiene hora de entrega. Para marcarlo como completado, ejecutar:
```sql
CALL registrar_entrega_domicilio(8, '2026-07-11 20:45:00');