
DROP DATABASE IF EXISTS cbras_db;
CREATE DATABASE cbras_db;
USE cbras_db;

CREATE TABLE categorias (
    id_categoria  INT AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(100) NOT NULL,
    descripcion   TEXT);

CREATE TABLE usuarios (
    id_usuario  INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(150) NOT NULL,
    correo      VARCHAR(150) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    telefono    VARCHAR(20),
    rol         ENUM('CLIENTE','ADMIN') NOT NULL DEFAULT 'CLIENTE',
    estado      ENUM('Activo','Inactivo') NOT NULL DEFAULT 'Activo',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE direcciones (
    id_direccion  INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id    INT NOT NULL,
    calle         VARCHAR(255),
    ciudad        VARCHAR(100),
    estado        VARCHAR(100),
    codigo_postal VARCHAR(10),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id_usuario) ON DELETE CASCADE);

CREATE TABLE productos (
    id_producto  INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(200) NOT NULL,
    descripcion  TEXT,
    precio       DECIMAL(10,2) NOT NULL,
    stock        INT NOT NULL DEFAULT 0,
    url_imagen   VARCHAR(500),
    id_categoria INT NULL,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria) ON DELETE SET NULL);

CREATE TABLE carrito (
    id_carrito  INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario  INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad    INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_usuario)  REFERENCES usuarios(id_usuario)   ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE,
    UNIQUE KEY uk_usuario_producto (id_usuario, id_producto));

CREATE TABLE pedidos (
    id_pedido          INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario         INT NOT NULL,
    direccion_envio_id INT,
    total              DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado             ENUM('Pendiente','Enviado','Entregado') NOT NULL DEFAULT 'Pendiente',
    metodo_pago        ENUM('Tarjeta','Transferencia','ContraEntrega') NOT NULL DEFAULT 'Tarjeta',
    fecha_pedido       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario)         REFERENCES usuarios(id_usuario)      ON DELETE CASCADE,
    FOREIGN KEY (direccion_envio_id) REFERENCES direcciones(id_direccion) ON DELETE SET NULL);

CREATE TABLE detalles_pedidos (
    id_detalle      INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido       INT NOT NULL,
    id_producto     INT NOT NULL,
    cantidad        INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_pedido)   REFERENCES pedidos(id_pedido)     ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE);

CREATE TABLE resenas (
    id_resena    INT AUTO_INCREMENT PRIMARY KEY,
    id_producto  INT NOT NULL,
    id_usuario   INT NOT NULL,
    calificacion TINYINT NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    comentario   TEXT,
    fecha        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario)  REFERENCES usuarios(id_usuario)   ON DELETE CASCADE);

-- Datos de Prueba


INSERT INTO categorias (nombre, descripcion) VALUES
    ('Camisetas',  'Camisetas casuales y deportivas'),
    ('Camisas',    'Camisas formales e informales'),
    ('Calzado',    'Zapatos, tenis y sandalias'),
    ('Calcetines', 'Calcetines y medias de todo tipo'),
    ('Accesorios', 'Cinturones, gorras y mas');

--  Admin:   admin@cbras.com   / Admin123!
--  Cliente: cliente@cbras.com / Admin123!
INSERT INTO usuarios (nombre, correo, password, telefono, rol, estado) VALUES
    ('Administrador', 'admin@cbras.com',
     '$2a$12$qSI52ukpZkS.KIuXSGtMau97gHtswMxjE4ZrXZqBFbt4wb/k2kkVS',
     '6441000000', 'ADMIN', 'Activo');
INSERT INTO direcciones (usuario_id, calle, ciudad, estado, codigo_postal)
    VALUES (1, 'Blvd. Garcia Morales S/N', 'Cd. Obregon', 'Sonora', '85000');

INSERT INTO usuarios (nombre, correo, password, telefono, rol, estado) VALUES
    ('Cliente Prueba', 'cliente@cbras.com',
     '$2a$12$qSI52ukpZkS.KIuXSGtMau97gHtswMxjE4ZrXZqBFbt4wb/k2kkVS',
     '6441111111', 'CLIENTE', 'Activo');
INSERT INTO direcciones (usuario_id, calle, ciudad, estado, codigo_postal)
    VALUES (2, 'Calle Reforma 456', 'Cd. Obregon', 'Sonora', '85010');

INSERT INTO productos (nombre, descripcion, precio, stock, url_imagen, id_categoria) VALUES
(
    'Camiseta basica blanca',
    'Camiseta 100% algodon peinado. Disponible en tallas S, M, L, XL. Ideal para uso casual diario.',
    149.00, 50,
    'https://images.unsplash.com/photo-1581655353564-df123a1eb820?w=400&q=80',
    1
),
(
    'Camiseta negra oversize',
    'Camiseta estilo oversize en color negro. Corte holgado y moderno. Unisex. Tallas S a XXL.',
    189.00, 35,
    'https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=400&q=80',
    1
),
(
    'Camiseta grafica estampada',
    'Camiseta con diseno grafico frontal. Tela de algodon suave. Look casual y juvenil.',
    229.00, 25,
    'https://images.unsplash.com/photo-1529374255404-311a2a4f1fd9?w=400&q=80',
    1
),
(
    'Camiseta deportiva azul',
    'Camiseta tecnica de secado rapido. Ideal para gym y deporte. Material poliester transpirable.',
    199.00, 40,
    'https://images.unsplash.com/photo-1562157873-818bc0726f68?w=400&q=80',
    1
),

(
    'Camisa de cuadros slim fit',
    'Camisa con patron de cuadros, corte slim fit. Perfecta para looks casuales y semiformales. 100% algodon.',
    349.00, 20,
    'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80',
    2
),
(
    'Camisa blanca formal',
    'Camisa blanca de corte clasico. 100% algodon. Ideal para oficina o eventos formales.',
    299.00, 25,
    'https://images.unsplash.com/photo-1603251579711-62b44c4f4b6a?w=400&q=80',
    2
),
(
    'Camisa azul manga larga',
    'Camisa en tono azul marino, manga larga. Versatil para casual y semiformal. Corte regular.',
    319.00, 18,
    'https://images.unsplash.com/photo-1598032895397-b9472444bf93?w=400&q=80',
    2
),
(
    'Camisa lino beige',
    'Camisa de lino ligera color beige. Perfecta para clima calido. Corte relajado y comodo.',
    379.00, 15,
    'https://images.unsplash.com/photo-1571945153237-4929e783af4a?w=400&q=80',
    2
),
(
    'Tenis deportivos blancos',
    'Tenis ligeros con suela de goma antideslizante. Superiores de cuero sintetico. Tallas 24 al 30.',
    899.00, 15,
    'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&q=80',
    3
),
(
    'Zapatos casuales cafe',
    'Zapatos de cuero genuino color cafe. Suela de goma. Plantilla acolchada. Tallas 25 al 29.',
    1199.00, 10,
    'https://images.unsplash.com/photo-1614252235316-8c857d38b5f4?w=400&q=80',
    3
),
(
    'Tenis negros urbanos',
    'Tenis estilo urbano en color negro. Suela gruesa. Ideales para uso diario y outfits casuales.',
    799.00, 20,
    'https://images.unsplash.com/photo-1600269452121-4f2416e55c28?w=400&q=80',
    3
),
(
    'Sandalias de cuero',
    'Sandalias comodas de cuero genuino. Ajuste con hebilla. Perfectas para temporada calida. Tallas 23-27.',
    549.00, 12,
    'https://images.unsplash.com/photo-1603487742131-4160ec999306?w=400&q=80',
    3
),

(
    'Calcetines pack x6',
    'Pack de 6 pares de calcetines de algodon. Colores surtidos: blanco, negro y gris. Talla unica.',
    99.00, 100,
    'https://images.unsplash.com/photo-1586350977771-b3b0abd50c82?w=400&q=80',
    4
),
(
    'Calcetines deportivos x3',
    'Pack de 3 pares de calcetines deportivos con refuerzo en talon y puntera. Ideales para deporte.',
    129.00, 80,
    'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400&q=80',
    4
),
(
    'Calcetines termicos x2',
    'Pack de 2 pares de calcetines termicos para climas frios. Material: lana merino 80%. Talla unica.',
    149.00, 50,
    'https://images.unsplash.com/photo-1520903920243-00d872a2d1c9?w=400&q=80',
    4
),

(
    'Gorra negra snapback',
    'Gorra con cierre ajustable tipo snapback. Visera plana. Bordado frontal. Talla unica.',
    249.00, 40,
    'https://images.unsplash.com/photo-1588850561407-ed78c282e89b?w=400&q=80',
    5
),
(
    'Cinturon de cuero negro',
    'Cinturon de cuero genuino con hebilla metalica plateada. Disponible en tallas 32 a 38.',
    349.00, 20,
    'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&q=80',
    5
),
(
    'Mochila casual gris',
    'Mochila estilo casual en color gris. 2 compartimentos. Capacidad 20L. Resistente al agua.',
    599.00, 15,
    'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&q=80',
    5
);

INSERT INTO resenas (id_producto, id_usuario, calificacion, comentario) VALUES
    (1,  2, 5, 'Excelente calidad, muy comoda y el envio fue rapido. La recomiendo.'),
    (1,  2, 4, 'Buena tela, el color es exactamente como en la foto. Muy satisfecho.'),
    (5,  2, 5, 'La camisa de cuadros quedo perfecta, el corte slim fit es justo lo que buscaba.'),
    (9,  2, 5, 'Los tenis son increibles, muy comodos para uso diario. Excelente calidad.'),
    (13, 2, 4, 'Los calcetines son de buena calidad, el pack de 6 vale mucho la pena.');