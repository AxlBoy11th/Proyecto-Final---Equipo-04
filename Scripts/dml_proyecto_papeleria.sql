-- PROYECTO PAPELERIA - EQUIPO 4
-- Ejecutar despues del DDL, en tablas vacias.
-- Tipo de producto: 1 regalo, 2 papeleria, 3 impresion, 4 recarga.
-- Datos binarios de prueba para las fotografias.

BEGIN;

-- 1. Proveedores
INSERT INTO proveedor (id_proveedor, numero, calle, colonia, cp, estado, nombre_prov, razon_social) VALUES
(1,'125','Insurgentes','Roma Norte','06700','CDMX','Distribuidora Escolar','Distribuidora Escolar SA de CV'),
(2,'45','Reforma','Juarez','06600','CDMX','Papeleria Nacional','Papeleria Nacional SA de CV'),
(3,'78','Universidad','Del Valle','03100','CDMX','Regalos Mexico','Regalos Mexico SA de CV'),
(4,'32','Cuauhtemoc','Narvarte','03020','CDMX','Servicios Digitales','Servicios Digitales SA de CV'),
(5,'150','Tlalpan','Portales','03300','CDMX','Distribuidora Creativa','Distribuidora Creativa SA de CV');

-- 2. Productos (stock de ejemplo)
INSERT INTO producto (id_producto, fecha_compra, codigo_barras, nombre_producto, marca, descripcion, precio_compra, precio_venta, stock, foto, tipo_producto) VALUES
(1,'2026-11-01','750100000001','Cuaderno profesional','Scribe','Cuaderno de 100 hojas',25,45,50,decode('01','hex'),2),
(2,'2026-11-01','750100000002','Lapiz HB','Mirado','Lapiz de grafito',3,8,100,decode('02','hex'),2),
(3,'2026-11-02','750100000003','Boligrafo azul','BIC','Boligrafo de tinta azul',5,12,0,decode('03','hex'),2),
(4,'2026-11-02','750100000004','Oso de peluche','Generic','Peluche mediano',80,150,15,decode('04','hex'),1),
(5,'2026-11-03','750100000005','Bolsa de regalo','Decorart','Bolsa decorativa',10,25,40,decode('05','hex'),1),
(6,'2026-11-03','750100000006','Recarga de 100','Telcel','Recarga telefonica',95,100,50,decode('06','hex'),4),
(7,'2026-11-04','750100000007','Impresion blanco y negro','HP','Impresion por hoja',0.50,2,500,decode('07','hex'),3),
(8,'2026-11-04','750100000008','Impresion a color','HP','Impresion a color por hoja',2,5,500,decode('08','hex'),3),
(9,'2026-11-05','750100000009','Marcadores','Sharpie','Paquete de marcadores',40,75,30,decode('09','hex'),2),
(10,'2026-11-05','750100000010','Tijeras escolares','Maped','Tijeras de punta redonda',15,30,35,decode('0A','hex'),2),
(11,'2026-11-05','750100000011','Goma blanca','Pelikan','Goma escolar',4,8,1,decode('0B','hex'),2),
(12,'2026-11-05','750100000012','Regla 30 cm','Maped','Regla de plastico',8,15,2,decode('0C','hex'),2);

-- 3. Clientes
INSERT INTO cliente (id_cliente, rfc, nombre_cliente, ap_paterno, ap_materno, estado, cp, colonia, numero, calle) VALUES
(1,'GAML000315A01','Luis','Garcia','Martinez','CDMX','03100','Del Valle','25','Amores'),
(2,'LOPA010520B02','Ana','Lopez','Perez','CDMX','03020','Narvarte','40','Xola'),
(3,'HERS990810C03','Sofia','Hernandez','Ramirez','CDMX','06700','Roma Norte','18','Colima'),
(4,'ROMC020112D04','Carlos','Rodriguez','Morales','CDMX','03300','Portales','90','Municipio Libre'),
(5,'TOVE000625E05','Elena','Torres','Vega','CDMX','06600','Juarez','15','Londres');

-- 4. Telefonos de proveedores
INSERT INTO telefono_proveedor (id_proveedor, telefono) VALUES
(1,'5500000001'),(1,'5500000002'),(2,'5500000003'),(3,'5500000004'),(4,'5500000005'),(5,'5500000006'),(5,'5500000007');

-- 5. Correos de clientes
INSERT INTO email_cliente (id_cliente, email) VALUES
(1,'luis.garcia@example.com'),(1,'luis.personal@example.com'),(2,'ana.lopez@example.com'),(3,'sofia.hernandez@example.com'),(4,'carlos.rodriguez@example.com'),(5,'elena.torres@example.com');

-- 6. Relacion proveedor-producto
INSERT INTO surte (id_proveedor, id_producto) VALUES
(1,1),(1,2),(1,3),(2,1),(2,9),(2,10),(3,4),(3,5),(4,6),(4,7),(4,8),(5,5),(5,9),(5,10),(1,11),(2,12);

-- 7. Ventas: num_venta se genera con venta_seq; total_venta inicia en cero.
INSERT INTO venta (id_venta, fecha_venta, id_cliente) VALUES
(1,'2026-11-10',1),(2,'2026-11-11',2),(3,'2026-11-12',3),(4,'2026-11-13',4),(5,'2026-11-14',5),(6,'2026-11-14',1);

-- 8. Detalles: ambos totales se calculan mediante los triggers del DDL.
INSERT INTO incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario) VALUES
(1,1,2,45,25),(2,1,2,8,3),
(4,2,1,150,80),(5,2,1,25,10),
(6,3,1,100,95),
(7,4,10,2,0.50),(8,4,5,5,2),
(9,5,1,75,40),(10,5,2,30,15),
(1,6,1,45,25),(2,6,3,8,3);

COMMIT;
