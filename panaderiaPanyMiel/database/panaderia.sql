DROP DATABASE IF EXISTS panaderia;
CREATE DATABASE panaderia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE panaderia;

-- ================================
-- TABLA ADMINISTRADOR
-- ================================
CREATE TABLE ADMINISTRADOR (
    id_admin INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(100) NOT NULL UNIQUE,
    contraseña VARCHAR(100) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA CATEGORIA
-- ================================
CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA PRODUCTO
-- ================================
CREATE TABLE PRODUCTO (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    imagen_url VARCHAR(500),
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    id_categoria INT,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('DISPONIBLE', 'AGOTADO', 'INACTIVO') DEFAULT 'DISPONIBLE',
    FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA CLIENTE
-- ================================
CREATE TABLE CLIENTE (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    usuario VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(100),
    direccion VARCHAR(150),
    password VARCHAR(255) NOT NULL,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA PEDIDO
-- ================================
CREATE TABLE PEDIDO (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_admin INT,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega DATETIME,
    subtotal DECIMAL(10,2) DEFAULT 0.00,
    igv DECIMAL(10,2) DEFAULT 0.00,
    total DECIMAL(10,2) DEFAULT 0.00,
    estado ENUM('PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO') DEFAULT 'PENDIENTE',
    tipo_entrega ENUM('RECOJO_TIENDA', 'DELIVERY') DEFAULT 'RECOJO_TIENDA',
    direccion_entrega TEXT,
    observaciones TEXT,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (id_admin) REFERENCES ADMINISTRADOR(id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA DETALLE_PEDIDO
-- ================================
CREATE TABLE DETALLE_PEDIDO (
    id_detalle_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA VENTA
-- ================================
CREATE TABLE VENTA (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT UNIQUE NOT NULL,
    id_admin INT,
    fecha_venta DATETIME DEFAULT CURRENT_TIMESTAMP,
    monto_pagado DECIMAL(10,2) NOT NULL,
    metodo_pago ENUM('EFECTIVO', 'TARJETA', 'YAPE', 'PLIN') DEFAULT 'EFECTIVO',
    tipo_comprobante ENUM('BOLETA', 'FACTURA', 'NINGUNO') DEFAULT 'BOLETA',
    estado ENUM('PAGADO', 'PENDIENTE', 'ANULADO') DEFAULT 'PAGADO',
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (id_admin) REFERENCES ADMINISTRADOR(id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- TABLA ESTADO_PEDIDO (HISTORIAL)
-- ================================
CREATE TABLE ESTADO_PEDIDO (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    estado ENUM('PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO') NOT NULL,
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,
    observaciones TEXT,
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- INSERTAR DATOS INICIALES
-- ============================================================

-- Insertar Administradores
INSERT INTO ADMINISTRADOR (usuario, contraseña, nombre, apellido, estado) VALUES
('admin', '1234', 'Juan', 'Pérez', 'ACTIVO'),
('wasa', '1234', 'Dieguito', 'Cuchito', 'ACTIVO');

-- Insertar Categorías
INSERT INTO CATEGORIA (nombre, estado) VALUES
('Pan', 'ACTIVO'),
('Pastel', 'ACTIVO'),
('Bebidas', 'ACTIVO');

-- Insertar Productos de PAN (id_categoria = 1)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Pan Francés', 'Pan crujiente por fuera y suave por dentro, perfecto para el desayuno', 0.50, 100, 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400', 'DISPONIBLE', 1),
('Pan Integral', 'Pan saludable rico en fibra y nutrientes esenciales', 1.50, 50, 'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=400', 'DISPONIBLE', 1),
('Ciabatta', 'Pan italiano con corteza crujiente y miga esponjosa', 3.00, 30, 'https://images.unsplash.com/photo-1549931319-a545dcf3bc73?w=400', 'DISPONIBLE', 1),
('Pan de Molde', 'Pan suave ideal para sándwiches y tostadas', 2.50, 40, 'https://images.unsplash.com/photo-1598373182133-52452f7691ef?w=400', 'DISPONIBLE', 1),
('Baguette', 'Pan francés tradicional largo y crujiente', 2.00, 35, 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400', 'DISPONIBLE', 1);

-- Insertar Productos de PASTEL (id_categoria = 2)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Torta de Chocolate', 'Deliciosa torta de chocolate húmeda con ganache', 25.00, 10, 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400', 'DISPONIBLE', 2),
('Torta de Fresa', 'Torta esponjosa con crema chantilly y fresas frescas', 30.00, 8, 'https://images.unsplash.com/photo-1565958011703-44f9829ba187?w=400', 'DISPONIBLE', 2),
('Pie de Limón', 'Tarta cremosa de limón con merengue italiano', 18.00, 12, 'https://images.unsplash.com/photo-1519915212116-7cfef71f1d3e?w=400', 'DISPONIBLE', 2),
('Cheesecake', 'Pastel de queso cremoso con base de galleta', 28.00, 6, 'https://images.unsplash.com/photo-1533134242820-b3cd2fc0e7f1?w=400', 'DISPONIBLE', 2),
('Torta Tres Leches', 'Bizcocho empapado en tres tipos de leche', 22.00, 9, 'https://images.unsplash.com/photo-1621303837174-89787a7d4729?w=400', 'DISPONIBLE', 2),
('Brownie', 'Brownie de chocolate con nueces crocantes', 5.00, 25, 'https://images.unsplash.com/photo-1607920591413-4ec007e70023?w=400', 'DISPONIBLE', 2);

-- Insertar Productos de BEBIDAS (id_categoria = 3)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Café Americano', 'Café negro suave preparado con granos selectos', 3.50, 100, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400', 'DISPONIBLE', 3),
('Jugo de Naranja', 'Jugo natural de naranja recién exprimida', 4.00, 50, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400', 'DISPONIBLE', 3),
('Limonada', 'Limonada refrescante con hierbabuena', 3.00, 60, 'https://images.unsplash.com/photo-1523677011781-c91d1bbe2f9e?w=400', 'DISPONIBLE', 3),
('Capuccino', 'Café espresso con leche vaporizada y espuma', 5.00, 80, 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400', 'DISPONIBLE', 3),
('Chocolate Caliente', 'Chocolate cremoso con marshmallows', 4.50, 40, 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?w=400', 'DISPONIBLE', 3),
('Té Helado', 'Té frío con sabor a durazno', 3.50, 45, 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400', 'DISPONIBLE', 3);

-- Insertar Cliente de prueba
INSERT INTO CLIENTE (nombres, apellidos, usuario, email, direccion, password, fecha_registro) VALUES
('Carlos', 'Rodríguez', 'carlos123', 'carlos@email.com', 'Av. Los Próceres 456', '1234', NOW()),
('María', 'González', 'maria456', 'maria@email.com', 'Jr. Lima 789', '1234', NOW());
