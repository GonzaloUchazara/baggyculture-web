-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1:3307
-- Tiempo de generación: 05-12-2026 a las 01:25:17
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `baggyculture`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_agregar_categoria` (IN `p_nombre` VARCHAR(80))   BEGIN
    INSERT INTO `categorias` (`nombre`)
    VALUES (TRIM(p_nombre));
    SELECT LAST_INSERT_ID() AS `id_categoria`;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_eliminar_producto` (IN `p_id` INT)   BEGIN
    DELETE FROM productos WHERE id_producto = p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_obtener_categorias_activas` ()   BEGIN
    SELECT `id_categoria`, `nombre`, `estado`, `creado_en`
      FROM `categorias`
     WHERE `estado` = 'activo'
     ORDER BY `nombre` ASC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_obtener_productos_activos` ()   BEGIN
    SELECT p.*, c.nombre AS categoria_nombre
      FROM `productos` p
      LEFT JOIN `categorias` c ON p.id_categoria = c.id_categoria
     WHERE p.estado = 'activo'
     ORDER BY p.nombre ASC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_obtener_subastas_activas` ()   BEGIN
    SELECT s.*, p.nombre, p.descripcion, p.precio AS precio_original,
           p.id_categoria, COALESCE(c.nombre, p.categoria) AS categoria_nombre,
           p.foto_pro, p.foto_pro AS foto,
           (SELECT COUNT(*) FROM pujas pu WHERE pu.id_subasta = s.id_subasta) AS total_pujas
      FROM `subastas` s
      INNER JOIN `productos` p ON s.id_producto = p.id_producto
      LEFT JOIN `categorias` c ON p.id_categoria = c.id_categoria
     WHERE s.estado = 'activa' AND s.fecha_fin > NOW()
     ORDER BY s.fecha_fin ASC;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

CREATE TABLE `auditoria` (
  `id_auditoria` int(11) NOT NULL,
  `nombre_tabla` varchar(50) NOT NULL,
  `operacion` varchar(50) NOT NULL,
  `fecha_operacion` date NOT NULL,
  `usuario_bd` varchar(50) NOT NULL,
  `clave_registro` varchar(50) NOT NULL,
  `momento` varchar(50) NOT NULL,
  `datos_anteriores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_anteriores`)),
  `datos_nuevos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_nuevos`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auditoria`
--

INSERT INTO `auditoria` (`id_auditoria`, `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`) VALUES
(1, 'productos', 'INSERT', '2026-11-16', 'root@localhost', '8', 'AFTER', NULL, '{\"id_producto\": 8, \"nombre\": \"Hoodie Street Classic\", \"descripcion\": \"Polerón oversize de algodón friso premium\", \"precio\": 180, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"hoodie_classic.jpg\"}'),
(2, 'productos', 'DELETE', '2026-11-16', 'root@localhost', '3', 'BEFORE', '{\"id_producto\": 3, \"nombre\": \"prueba3\", \"descripcion\": \"\", \"precio\": 30, \"stock\": 2, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prueba3.jpg\"}', NULL),
(3, 'productos', 'UPDATE', '2026-11-16', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"\", \"precio\": 50, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 3.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(4, 'usuarios', 'INSERT', '2026-11-16', 'root@localhost', '7', 'AFTER', NULL, '{\"id_usuario\": 7, \"nombre\": \"prueba\", \"apellido\": \"insert\", \"email\": \"andrelex6024@gmail.com\", \"password_hash\": \"$2y$10$e9reZUpGwG.xAArRIwm3tOprtC7RUK8gxDqY8Ed2QjFVXXtQ97s5.\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-16 09:38:16\"}'),
(5, 'usuarios', 'DELETE', '2026-11-16', 'root@localhost', '5', 'AFTER', '{\"id_usuario\": 5, \"nombre\": \"andreelex\", \"apellido\": \"flores\", \"email\": \"prueba3@gmail.com\", \"telefono\": null, \"rol\": \"admin\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-07 19:16:09\"}', NULL),
(6, 'productos', 'UPDATE', '2026-11-16', 'root@localhost', '8', 'AFTER', '{\"id_producto\": 8, \"nombre\": \"Hoodie Street Classic\", \"descripcion\": \"Polerón oversize de algodón friso premium\", \"precio\": 180, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"hoodie_classic.jpg\"}', '{\"id_producto\": 8, \"nombre\": \"Hoodie Street Classic\", \"descripcion\": \"Polerón oversize de algodón friso premium\", \"precio\": 180, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prueba3.jpg\"}'),
(7, 'usuarios', 'INSERT', '2026-11-18', 'root@localhost', '8', 'AFTER', NULL, '{\"id_usuario\": 8, \"nombre\": \"subastador\", \"apellido\": \"elsubastador\", \"email\": \"subastador@gmail.com\", \"password_hash\": \"$2y$10$ZjWi4n7Zbax19B9Gpi1v7uARCA7EaEZrxSjF4nHf8ItsgFxPqo8lu\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 07:42:12\"}'),
(8, 'usuarios', 'UPDATE', '2026-11-18', 'root@localhost', '8', 'AFTER', '{\"id_usuario\": 8, \"nombre\": \"subastador\", \"apellido\": \"elsubastador\", \"email\": \"subastador@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 07:42:12\"}', '{\"id_usuario\": 8, \"nombre\": \"subastador\", \"apellido\": \"elsubastador\", \"email\": \"subastador@gmail.com\", \"telefono\": null, \"rol\": \"subastador\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 07:42:12\"}'),
(9, 'usuarios', 'INSERT', '2026-11-18', 'root@localhost', '9', 'AFTER', NULL, '{\"id_usuario\": 9, \"nombre\": \"admin\", \"apellido\": \"admin\", \"email\": \"admin@gmail.com\", \"password_hash\": \"$2y$10$.kD2D72uLh6OgWq/uMg7o.nXFtZNJxz99M4exrJ2qkwVq/dMYcFhK\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 08:46:36\"}'),
(10, 'usuarios', 'UPDATE', '2026-11-18', 'root@localhost', '9', 'AFTER', '{\"id_usuario\": 9, \"nombre\": \"admin\", \"apellido\": \"admin\", \"email\": \"admin@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 08:46:36\"}', '{\"id_usuario\": 9, \"nombre\": \"admin\", \"apellido\": \"admin\", \"email\": \"admin@gmail.com\", \"telefono\": null, \"rol\": \"admin\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 08:46:36\"}'),
(11, 'usuarios', 'INSERT', '2026-11-18', 'root@localhost', '10', 'AFTER', NULL, '{\"id_usuario\": 10, \"nombre\": \"juanito\", \"apellido\": \"torr\", \"email\": \"juan@gmail.com\", \"password_hash\": \"$2y$10$n5n0G/.DITPreNpooiRZm.fx/CpQxnDycb.LArYv1zwHR0YrTSXEy\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-18 08:49:56\"}'),
(12, 'productos', 'DELETE', '2026-11-18', 'root@localhost', '1', 'BEFORE', '{\"id_producto\": 1, \"nombre\": \"prueba1\", \"descripcion\": \"\", \"precio\": 100, \"stock\": 10, \"categoria\": \"prueba\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prueba1.jpg\"}', NULL),
(13, 'productos', 'INSERT', '2026-11-18', 'root@localhost', '9', 'AFTER', NULL, '{\"id_producto\": 9, \"nombre\": \"tenis\", \"descripcion\": \"tenis rojo\", \"precio\": 123, \"stock\": 10, \"categoria\": \"accesorios\", \"calificacion\": 4.50, \"estado\": \"activo\", \"foto_pro\": \"default.jpg\"}'),
(14, 'usuarios', 'UPDATE', '2026-11-18', 'root@localhost', '3', 'AFTER', '{\"id_usuario\": 3, \"nombre\": \"andres\", \"apellido\": \"flores\", \"email\": \"andrelex602@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-06 23:43:37\"}', '{\"id_usuario\": 3, \"nombre\": \"andres\", \"apellido\": \"flores\", \"email\": \"andrelex602@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"user_3_1795006467.jpg\", \"creado_en\": \"2026-11-06 23:43:37\"}'),
(15, 'productos', 'UPDATE', '2026-11-18', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(17, 'subastas', 'INSERT', '2026-11-18', 'root@localhost', '3', 'AFTER', NULL, '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 20:30:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(18, 'subastas', 'UPDATE', '2026-11-18', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 20:30:00\", \"id_ganador\": null, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 20:45:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(19, 'subastas', 'UPDATE', '2026-11-18', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 20:45:00\", \"id_ganador\": null, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 21:00:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(20, 'subastas', 'UPDATE', '2026-11-18', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 21:00:00\", \"id_ganador\": null, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 21:15:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(21, 'productos', 'UPDATE', '2026-11-18', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(22, 'productos', 'UPDATE', '2026-11-18', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(23, 'subastas', 'UPDATE', '2026-11-18', 'root@localhost', '2', 'AFTER', '{\"id_subasta\": 2, \"id_producto\": 2, \"precio_base\": 150.00, \"precio_actual\": 105.00, \"incremento_minimo\": 5.00, \"fecha_inicio\": \"2026-11-18 08:52:00\", \"fecha_fin\": \"2026-11-18 20:03:00\", \"id_ganador\": 8, \"estado\": \"activa\"}', '{\"id_subasta\": 2, \"id_producto\": 2, \"precio_base\": 300.00, \"precio_actual\": 105.00, \"incremento_minimo\": 5.00, \"fecha_inicio\": \"2026-11-18 08:52:00\", \"fecha_fin\": \"2026-11-18 20:03:00\", \"id_ganador\": 8, \"estado\": \"activa\"}'),
(24, 'productos', 'UPDATE', '2026-11-18', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 10, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 9, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(25, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe\", \"precio\": 50, \"stock\": 9, \"categoria\": \"baggy la ropa \", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 9, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(27, 'usuarios', 'INSERT', '2026-11-19', 'root@localhost', '11', 'AFTER', NULL, '{\"id_usuario\": 11, \"nombre\": \"franz\", \"apellido\": \"luna\", \"email\": \"franz@gmail.com\", \"password_hash\": \"$2y$10$.BGp7sS4FkxmmFBsLgriW.f4yJcf5TUriczjv56WsFAkUaE7zlrDG\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-19 09:02:49\"}'),
(28, 'usuarios', 'UPDATE', '2026-11-19', 'root@localhost', '6', 'AFTER', '{\"id_usuario\": 6, \"nombre\": \"baagy\", \"apellido\": \"elbaggy\", \"email\": \"baggycliente@gmai.com\", \"telefono\": \"78842399\", \"rol\": \"cliente\", \"foto_perfil\": \"user_6_1794447693.jpg\", \"creado_en\": \"2026-11-09 11:50:46\"}', '{\"id_usuario\": 6, \"nombre\": \"baagy\", \"apellido\": \"elbaggy\", \"email\": \"baggycliente@gmai.com\", \"telefono\": \"78842399\", \"rol\": \"cliente\", \"foto_perfil\": \"user_6_1794447693.jpg\", \"creado_en\": \"2026-11-09 11:50:46\"}'),
(29, 'productos', 'INSERT', '2026-11-19', 'root@localhost', '10', 'AFTER', NULL, '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(30, 'variantes_producto', 'INSERT', '2026-11-19', 'root@localhost', '18', 'AFTER', NULL, '{\"id_variante\": 18, \"id_producto\": 10, \"talla\": \"S\", \"color\": \"beish\", \"foto1_pro\": \"prod_6afef437301419.29742235.jpg\", \"foto2_pro\": \"prod_6afef43730b729.09500114.jpg\"}'),
(31, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(32, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(33, 'pedidos', 'UPDATE', '2026-11-19', 'root@localhost', '1', 'AFTER', '{\"id_pedido\": 1, \"id_usuario\": 6, \"total\": 50.00, \"estado\": \"pendiente\", \"metodo_pago\": \"Efectivo contra entrega\", \"direccion_envio\": \"zona aenida peru pe\", \"fecha_pedido\": \"2026-11-18 23:10:03\"}', '{\"id_pedido\": 1, \"id_usuario\": 6, \"total\": 50.00, \"estado\": \"entregado\", \"metodo_pago\": \"Efectivo contra entrega\", \"direccion_envio\": \"zona aenida peru pe\", \"fecha_pedido\": \"2026-11-18 23:10:03\"}'),
(34, 'productos', 'INSERT', '2026-11-19', 'root@localhost', '11', 'AFTER', NULL, '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 200, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(35, 'variantes_producto', 'INSERT', '2026-11-19', 'root@localhost', '19', 'AFTER', NULL, '{\"id_variante\": 19, \"id_producto\": 11, \"talla\": \"S\", \"color\": \"beish\", \"foto1_pro\": \"prod_6afef4d88f7bc9.54413232.jpg\", \"foto2_pro\": \"prod_6afef4d89000d8.42361244.jpg\"}'),
(36, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 200, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(37, 'variantes_producto', 'UPDATE', '2026-11-19', 'root@localhost', '19', 'AFTER', '{\"id_variante\": 19, \"id_producto\": 11, \"talla\": \"S\", \"color\": \"beish\", \"foto1_pro\": \"prod_6afef4d88f7bc9.54413232.jpg\", \"foto2_pro\": \"prod_6afef4d89000d8.42361244.jpg\"}', '{\"id_variante\": 19, \"id_producto\": 11, \"talla\": \"S\", \"color\": \"beish\", \"foto1_pro\": \"prod_6afef4d88f7bc9.54413232.jpg\", \"foto2_pro\": \"prod_6afef4d89000d8.42361244.jpg\"}'),
(38, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(39, 'pedidos', 'INSERT', '2026-11-19', 'root@localhost', '2', 'AFTER', NULL, '{\"id_pedido\": 2, \"id_usuario\": 6, \"total\": 67.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona cementerio\", \"fecha_pedido\": \"2026-11-19 09:10:46\"}'),
(40, 'detalle_pedidos', 'INSERT', '2026-11-19', 'root@localhost', '2', 'AFTER', NULL, '{\"id_detalle\": 2, \"id_pedido\": 2, \"id_variante\": 16, \"cantidad\": 1, \"precio_unitario\": 67.00}'),
(41, 'productos', 'UPDATE', '2026-11-19', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 9, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(42, 'usuarios', 'UPDATE', '2026-11-23', 'root@localhost', '11', 'AFTER', '{\"id_usuario\": 11, \"nombre\": \"franz\", \"apellido\": \"luna\", \"email\": \"franz@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-19 09:02:49\"}', '{\"id_usuario\": 11, \"nombre\": \"franz\", \"apellido\": \"luna\", \"email\": \"franz@gmail.com\", \"telefono\": null, \"rol\": \"asesor\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-19 09:02:49\"}'),
(43, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(44, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(45, 'subastas', 'UPDATE', '2026-11-23', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-21 21:15:00\", \"id_ganador\": null, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(46, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(47, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(48, 'productos', 'INSERT', '2026-11-23', 'root@localhost', '12', 'AFTER', NULL, '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}'),
(49, 'variantes_producto', 'INSERT', '2026-11-23', 'root@localhost', '20', 'AFTER', NULL, '{\"id_variante\": 20, \"id_producto\": 12, \"talla\": \"M\", \"color\": \"AZUL\", \"foto1_pro\": \"prod_6b0439baa19ae2.61778868.jpg\", \"foto2_pro\": \"prod_6b0439baa1e098.28816328.jpg\"}'),
(50, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '12', 'AFTER', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}'),
(51, 'variantes_producto', 'INSERT', '2026-11-23', 'root@localhost', '21', 'AFTER', NULL, '{\"id_variante\": 21, \"id_producto\": 12, \"talla\": \"M\", \"color\": \"ROJOS\", \"foto1_pro\": \"default.jpg\", \"foto2_pro\": \"default.jpg\"}'),
(52, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '12', 'AFTER', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}'),
(53, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '12', 'AFTER', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}'),
(54, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(55, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(56, 'pedidos', 'INSERT', '2026-11-23', 'root@localhost', '3', 'AFTER', NULL, '{\"id_pedido\": 3, \"id_usuario\": 6, \"total\": 200.00, \"estado\": \"pendiente\", \"metodo_pago\": \"Efectivo contra entrega\", \"direccion_envio\": \"AVENIDA PRADO\", \"fecha_pedido\": \"2026-11-23 09:13:33\"}'),
(57, 'detalle_pedidos', 'INSERT', '2026-11-23', 'root@localhost', '3', 'AFTER', NULL, '{\"id_detalle\": 3, \"id_pedido\": 3, \"id_variante\": 18, \"cantidad\": 1, \"precio_unitario\": 200.00}'),
(58, 'productos', 'UPDATE', '2026-11-23', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 25, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 24, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(59, 'subastas', 'UPDATE', '2026-11-23', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 200.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": null, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 300.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}'),
(60, 'pujas', 'INSERT', '2026-11-23', 'root@localhost', '7', 'AFTER', NULL, '{\"id_puja\": 7, \"id_subasta\": 3, \"id_usuario\": 6, \"monto\": 300.00, \"fecha_puja\": \"2026-11-23 09:14:05\"}'),
(61, 'usuarios', 'INSERT', '2026-11-23', 'root@localhost', '12', 'AFTER', NULL, '{\"id_usuario\": 12, \"nombre\": \"sofia\", \"apellido\": \"ibanes\", \"email\": \"sofia@gmail.com\", \"password_hash\": \"$2y$10$tafoJEf48IpF05hvkKYEg.kb4utfWHqmlQgLV3gc3yXkulSllfmKu\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-23 09:15:58\"}'),
(62, 'subastas', 'UPDATE', '2026-11-23', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 300.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 400.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 12, \"estado\": \"activa\"}'),
(63, 'pujas', 'INSERT', '2026-11-23', 'root@localhost', '8', 'AFTER', NULL, '{\"id_puja\": 8, \"id_subasta\": 3, \"id_usuario\": 12, \"monto\": 400.00, \"fecha_puja\": \"2026-11-23 09:16:59\"}'),
(64, 'subastas', 'UPDATE', '2026-11-23', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 400.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 12, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 450.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}'),
(65, 'pujas', 'INSERT', '2026-11-23', 'root@localhost', '9', 'AFTER', NULL, '{\"id_puja\": 9, \"id_subasta\": 3, \"id_usuario\": 6, \"monto\": 450.00, \"fecha_puja\": \"2026-11-23 09:17:11\"}'),
(66, 'pedidos', 'INSERT', '2026-11-25', 'root@localhost', '4', 'AFTER', NULL, '{\"id_pedido\": 4, \"id_usuario\": 6, \"total\": 300.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona prado\", \"fecha_pedido\": \"2026-11-25 07:51:15\"}'),
(67, 'detalle_pedidos', 'INSERT', '2026-11-25', 'root@localhost', '4', 'AFTER', NULL, '{\"id_detalle\": 4, \"id_pedido\": 4, \"id_variante\": 19, \"cantidad\": 1, \"precio_unitario\": 300.00}'),
(68, 'productos', 'UPDATE', '2026-11-25', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 14, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(69, 'subastas', 'UPDATE', '2026-11-25', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 450.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 470.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}'),
(70, 'pujas', 'INSERT', '2026-11-25', 'root@localhost', '10', 'AFTER', NULL, '{\"id_puja\": 10, \"id_subasta\": 3, \"id_usuario\": 6, \"monto\": 470.00, \"fecha_puja\": \"2026-11-25 07:53:24\"}'),
(71, 'usuarios', 'UPDATE', '2026-11-25', 'root@localhost', '12', 'AFTER', '{\"id_usuario\": 12, \"nombre\": \"sofia\", \"apellido\": \"ibanes\", \"email\": \"sofia@gmail.com\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-23 09:15:58\"}', '{\"id_usuario\": 12, \"nombre\": \"sofia\", \"apellido\": \"ibanes\", \"email\": \"sofia@gmail.com\", \"telefono\": null, \"rol\": \"asesor\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-23 09:15:58\"}'),
(72, 'usuarios', 'UPDATE', '2026-11-25', 'root@localhost', '6', 'AFTER', '{\"id_usuario\": 6, \"nombre\": \"baagy\", \"apellido\": \"elbaggy\", \"email\": \"baggycliente@gmai.com\", \"telefono\": \"78842399\", \"rol\": \"cliente\", \"foto_perfil\": \"user_6_1794447693.jpg\", \"creado_en\": \"2026-11-09 11:50:46\"}', '{\"id_usuario\": 6, \"nombre\": \"baagy\", \"apellido\": \"elbaggy\", \"email\": \"baggycliente@gmai.com\", \"telefono\": \"78842399\", \"rol\": \"cliente\", \"foto_perfil\": \"user_6_1795607932.jpg\", \"creado_en\": \"2026-11-09 11:50:46\"}'),
(73, 'usuarios', 'UPDATE', '2026-11-25', 'root@localhost', '12', 'AFTER', '{\"id_usuario\": 12, \"nombre\": \"sofia\", \"apellido\": \"ibanes\", \"email\": \"sofia@gmail.com\", \"telefono\": null, \"rol\": \"asesor\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-23 09:15:58\"}', '{\"id_usuario\": 12, \"nombre\": \"sofia\", \"apellido\": \"ibanes\", \"email\": \"sofia@gmail.com\", \"telefono\": null, \"rol\": \"asesor\", \"foto_perfil\": \"user_12_1795608005.jpg\", \"creado_en\": \"2026-11-23 09:15:58\"}'),
(74, 'productos', 'INSERT', '2026-11-25', 'root@localhost', '13', 'AFTER', NULL, '{\"id_producto\": 13, \"nombre\": \"baggy cargo\", \"descripcion\": \"pantalon de tela\", \"precio\": 450, \"stock\": 0, \"categoria\": \"1\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b06ced5872f37.59661547.jpg\"}'),
(75, 'variantes_producto', 'INSERT', '2026-11-25', 'root@localhost', '22', 'AFTER', NULL, '{\"id_variante\": 22, \"id_producto\": 13, \"talla\": \"?\", \"color\": \"negro\", \"foto1_pro\": \"prod_6b06ced58970d7.35013968.jpg\", \"foto2_pro\": \"prod_6b06ced589bc73.97497540.jpg\"}'),
(76, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '13', 'AFTER', '{\"id_producto\": 13, \"nombre\": \"baggy cargo\", \"descripcion\": \"pantalon de tela\", \"precio\": 450, \"stock\": 0, \"categoria\": \"1\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b06ced5872f37.59661547.jpg\"}', '{\"id_producto\": 13, \"nombre\": \"baggy cargo\", \"descripcion\": \"pantalon de tela\", \"precio\": 450, \"stock\": 0, \"categoria\": \"1\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b06ced5872f37.59661547.jpg\"}'),
(77, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '9', 'AFTER', '{\"id_producto\": 9, \"nombre\": \"tenis\", \"descripcion\": \"tenis rojo\", \"precio\": 123, \"stock\": 10, \"categoria\": \"accesorios\", \"calificacion\": 4.50, \"estado\": \"activo\", \"foto_pro\": \"default.jpg\"}', '{\"id_producto\": 9, \"nombre\": \"tenis\", \"descripcion\": \"tenis rojo\", \"precio\": 123, \"stock\": 10, \"categoria\": \"accesorios\", \"calificacion\": 4.50, \"estado\": \"activo\", \"foto_pro\": \"default.jpg\"}'),
(78, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '12', 'AFTER', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}', '{\"id_producto\": 12, \"nombre\": \"baggy pant\", \"descripcion\": \"negros\", \"precio\": 200, \"stock\": 5, \"categoria\": \"baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0439baa02552.70927532.jpg\"}'),
(79, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(80, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '8', 'AFTER', '{\"id_producto\": 8, \"nombre\": \"Hoodie Street Classic\", \"descripcion\": \"Polerón oversize de algodón friso premium\", \"precio\": 180, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prueba3.jpg\"}', '{\"id_producto\": 8, \"nombre\": \"Hoodie Street Classic\", \"descripcion\": \"Polerón oversize de algodón friso premium\", \"precio\": 180, \"stock\": 15, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prueba3.jpg\"}'),
(81, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 24, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 24, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(82, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '11', 'AFTER', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 14, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}', '{\"id_producto\": 11, \"nombre\": \"prenda de prueba\", \"descripcion\": \"tela de seda\", \"precio\": 300, \"stock\": 14, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4d88d66b8.34118961.jpg\"}'),
(92, 'pedidos', 'INSERT', '2026-12-01', 'root@localhost', '5', 'AFTER', NULL, '{\"id_pedido\": 5, \"id_usuario\": 6, \"total\": 200.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona avenida peru\", \"fecha_pedido\": \"2026-12-01 18:22:01\"}'),
(93, 'detalle_pedidos', 'INSERT', '2026-12-01', 'root@localhost', '5', 'AFTER', NULL, '{\"id_detalle\": 5, \"id_pedido\": 5, \"id_variante\": 18, \"cantidad\": 1, \"precio_unitario\": 200.00}'),
(94, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 24, \"id_categoria\": 3, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 23, \"id_categoria\": 3, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(95, 'pedidos', 'UPDATE', '2026-12-01', 'root@localhost', '5', 'AFTER', '{\"id_pedido\": 5, \"id_usuario\": 6, \"total\": 200.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona avenida peru\", \"fecha_pedido\": \"2026-12-01 18:22:01\"}', '{\"id_pedido\": 5, \"id_usuario\": 6, \"total\": 200.00, \"estado\": \"entregado\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona avenida peru\", \"fecha_pedido\": \"2026-12-01 18:22:01\"}'),
(96, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '10', 'AFTER', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 23, \"id_categoria\": 3, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}', '{\"id_producto\": 10, \"nombre\": \"producto prueba\", \"descripcion\": \"de tela\", \"precio\": 200, \"stock\": 23, \"id_categoria\": 3, \"categoria\": \"hoodies\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6afef4372f0017.45073073.jpg\"}'),
(97, 'productos', 'UPDATE', '2026-12-01', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"id_categoria\": 6, \"categoria\": \"baggy la ropa\", \"calificacion\": 4.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"id_categoria\": 6, \"categoria\": \"baggy la ropa\", \"calificacion\": 3.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(98, 'categorias', 'INSERT', '2026-12-01', 'root@localhost', '10', 'AFTER', NULL, '{\"id_categoria\": 10, \"nombre\": \"chaquetas\", \"estado\": \"activo\", \"creado_en\": \"2026-12-01 18:50:13\"}'),
(99, 'productos', 'INSERT', '2026-12-01', 'root@localhost', '17', 'AFTER', NULL, '{\"id_producto\": 17, \"nombre\": \"prueba categoria\", \"descripcion\": \"tela de algodon\", \"precio\": 67, \"stock\": 30, \"id_categoria\": 10, \"categoria\": \"chaquetas\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b0f4f4ebf6c66.04312901.jpg\"}'),
(100, 'variantes_producto', 'INSERT', '2026-12-01', 'root@localhost', '23', 'AFTER', NULL, '{\"id_variante\": 23, \"id_producto\": 17, \"talla\": \"s\", \"color\": \"negro\", \"foto1_pro\": \"prod_6b0f4f4ec13446.94466965.jpg\", \"foto2_pro\": \"prod_6b0f4f4ec1ac51.87910435.jpg\"}'),
(101, 'usuarios', 'INSERT', '2026-12-01', 'root@localhost', '13', 'AFTER', NULL, '{\"id_usuario\": 13, \"nombre\": \"pruebaconexion\", \"apellido\": \"conexion\", \"email\": \"prueba@gmail.com\", \"password_hash\": \"$2y$10$xiz98EZUQZj84RBbb8hIuuPoExmOKkJU7SlioCkugzdtt4q.lr4kK\", \"telefono\": null, \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-12-01 21:09:59\"}'),
(102, 'categorias', 'UPDATE', '2026-12-02', 'root@localhost', '7', 'AFTER', '{\"id_categoria\": 7, \"nombre\": \"1\", \"estado\": \"activo\", \"creado_en\": \"2026-12-01 17:15:40\"}', '{\"id_categoria\": 7, \"nombre\": \"1\", \"estado\": \"inactivo\", \"creado_en\": \"2026-12-01 17:15:40\"}'),
(103, 'categorias', 'UPDATE', '2026-12-02', 'root@localhost', '7', 'AFTER', '{\"id_categoria\": 7, \"nombre\": \"1\", \"estado\": \"inactivo\", \"creado_en\": \"2026-12-01 17:15:40\"}', '{\"id_categoria\": 7, \"nombre\": \"1\", \"estado\": \"activo\", \"creado_en\": \"2026-12-01 17:15:40\"}'),
(104, 'productos', 'INSERT', '2026-12-02', 'root@localhost', '18', 'AFTER', NULL, '{\"id_producto\": 18, \"nombre\": \"baggy chompa\", \"descripcion\": \"chompa de bagggy\", \"precio\": 56, \"stock\": 10, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b1008d08e9df0.40921415.jpg\"}'),
(105, 'variantes_producto', 'INSERT', '2026-12-02', 'root@localhost', '24', 'AFTER', NULL, '{\"id_variante\": 24, \"id_producto\": 18, \"talla\": \"M\", \"color\": \"beish\", \"foto1_pro\": \"prod_6b1008d0909206.75364090.jpg\", \"foto2_pro\": \"prod_6b1008d0918438.53027137.png\"}'),
(106, 'pedidos', 'INSERT', '2026-12-02', 'root@localhost', '6', 'AFTER', NULL, '{\"id_pedido\": 6, \"id_usuario\": 6, \"total\": 67.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona el prado\", \"fecha_pedido\": \"2026-12-02 08:40:30\"}'),
(107, 'detalle_pedidos', 'INSERT', '2026-12-02', 'root@localhost', '6', 'AFTER', NULL, '{\"id_detalle\": 6, \"id_pedido\": 6, \"id_variante\": 14, \"cantidad\": 1, \"precio_unitario\": 67.00}'),
(108, 'productos', 'UPDATE', '2026-12-02', 'root@localhost', '2', 'AFTER', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 8, \"id_categoria\": 6, \"categoria\": \"baggy la ropa\", \"calificacion\": 3.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}', '{\"id_producto\": 2, \"nombre\": \"prueba2\", \"descripcion\": \"ropa de prueba de muestra pe prueba de cambios editar crud\", \"precio\": 67, \"stock\": 7, \"id_categoria\": 6, \"categoria\": \"baggy la ropa\", \"calificacion\": 3.00, \"estado\": \"activo\", \"foto_pro\": \"prueba2.jpg\"}'),
(109, 'subastas', 'UPDATE', '2026-12-02', 'root@localhost', '3', 'AFTER', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 470.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-11-25 21:15:00\", \"id_ganador\": 6, \"estado\": \"activa\"}', '{\"id_subasta\": 3, \"id_producto\": 2, \"precio_base\": 200.00, \"precio_actual\": 470.00, \"incremento_minimo\": 10.00, \"fecha_inicio\": \"2026-11-18 20:30:00\", \"fecha_fin\": \"2026-12-03 08:43:06\", \"id_ganador\": 6, \"estado\": \"activa\"}'),
(110, 'subastas', 'INSERT', '2026-12-02', 'root@localhost', '4', 'AFTER', NULL, '{\"id_subasta\": 4, \"id_producto\": 13, \"precio_base\": 67.00, \"precio_actual\": 67.00, \"incremento_minimo\": 5.00, \"fecha_inicio\": \"2026-12-02 08:43:00\", \"fecha_fin\": \"2026-12-16 08:43:00\", \"id_ganador\": null, \"estado\": \"activa\"}'),
(111, 'productos', 'INSERT', '2026-12-02', 'root@localhost', '19', 'AFTER', NULL, '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"uploads/productos/default.webp\"}'),
(112, 'variantes_producto', 'INSERT', '2026-12-02', 'root@localhost', '25', 'AFTER', NULL, '{\"id_variante\": 25, \"id_producto\": 19, \"talla\": \"3XL\", \"color\": \"beish\", \"foto1_pro\": \"default.jpg\", \"foto2_pro\": \"default.jpg\"}'),
(113, 'productos', 'UPDATE', '2026-12-02', 'root@localhost', '19', 'AFTER', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"uploads/productos/default.webp\"}', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b101e5fcb7bc7.69476733.jpg\"}'),
(114, 'variantes_producto', 'UPDATE', '2026-12-02', 'root@localhost', '25', 'AFTER', '{\"id_variante\": 25, \"id_producto\": 19, \"talla\": \"3XL\", \"color\": \"beish\", \"foto1_pro\": \"default.jpg\", \"foto2_pro\": \"default.jpg\"}', '{\"id_variante\": 25, \"id_producto\": 19, \"talla\": \"3XL\", \"color\": \"beish\", \"foto1_pro\": \"default.jpg\", \"foto2_pro\": \"default.jpg\"}'),
(115, 'productos', 'UPDATE', '2026-12-02', 'root@localhost', '19', 'AFTER', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b101e5fcb7bc7.69476733.jpg\"}', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6b101e5fcb7bc7.69476733.jpg\"}'),
(116, 'productos', 'UPDATE', '2026-12-02', 'root@localhost', '19', 'AFTER', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"desactivado\", \"foto_pro\": \"prod_6b101e5fcb7bc7.69476733.jpg\"}', '{\"id_producto\": 19, \"nombre\": \"ropafachera\", \"descripcion\": \"tela\", \"precio\": 175, \"stock\": 4, \"id_categoria\": 5, \"categoria\": \"Baggy\", \"calificacion\": 5.00, \"estado\": \"activo\", \"foto_pro\": \"prod_6b101e5fcb7bc7.69476733.jpg\"}'),
(117, 'pedidos', 'UPDATE', '2026-12-02', 'root@localhost', '4', 'AFTER', '{\"id_pedido\": 4, \"id_usuario\": 6, \"total\": 300.00, \"estado\": \"pendiente\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona prado\", \"fecha_pedido\": \"2026-11-25 07:51:15\"}', '{\"id_pedido\": 4, \"id_usuario\": 6, \"total\": 300.00, \"estado\": \"\", \"metodo_pago\": \"QR / Transferencia\", \"direccion_envio\": \"zona prado\", \"fecha_pedido\": \"2026-11-25 07:51:15\"}'),
(118, 'usuarios', 'UPDATE', '2026-12-02', 'root@localhost', '4', 'AFTER', '{\"id_usuario\": 4, \"nombre\": \"admin\", \"apellido\": \"istradorpro\", \"email\": \"andre@baggy.com\", \"telefono\": \"45456432\", \"rol\": \"admin\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-07 17:59:54\"}', '{\"id_usuario\": 4, \"nombre\": \"admin\", \"apellido\": \"istradorpro\", \"email\": \"andre@baggy.com\", \"telefono\": \"45456432\", \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-11-07 17:59:54\"}'),
(119, 'usuarios', 'INSERT', '2026-12-04', 'root@localhost', '14', 'AFTER', NULL, '{\"id_usuario\": 14, \"nombre\": \"gfdgfdg\", \"apellido\": \"gvhfh\", \"email\": \"andrles@gmail.com\", \"password_hash\": \"$2y$10$GQ4FNEtJzF0xnVe4Yv2JVe0yvIYeu/acrbmqYHBtCKuocxyVyCey.\", \"telefono\": \"5664\", \"rol\": \"cliente\", \"foto_perfil\": \"default_user.jpg\", \"creado_en\": \"2026-12-04 20:11:50\"}');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria_subastas`
--

CREATE TABLE `auditoria_subastas` (
  `id_auditoria` int(11) NOT NULL,
  `id_subasta` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `precio_anterior` decimal(10,2) NOT NULL,
  `precio_nuevo` decimal(10,2) NOT NULL,
  `accion` varchar(50) DEFAULT 'NUEVA_PUJA',
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auditoria_subastas`
--

INSERT INTO `auditoria_subastas` (`id_auditoria`, `id_subasta`, `id_usuario`, `precio_anterior`, `precio_nuevo`, `accion`, `fecha_registro`) VALUES
(1, 1, 3, 10.00, 15.00, 'INCREMENTO_PRECIO', '2026-11-09 15:33:45'),
(2, 1, 3, 15.00, 65.00, 'INCREMENTO_PRECIO', '2026-11-09 15:35:27'),
(3, 1, 3, 65.00, 70.00, 'INCREMENTO_PRECIO', '2026-11-09 15:51:35'),
(4, 1, 3, 70.00, 89.00, 'INCREMENTO_PRECIO', '2026-11-09 15:52:39'),
(5, 2, 3, 50.00, 100.00, 'INCREMENTO_PRECIO', '2026-11-18 12:53:44'),
(6, 2, 8, 100.00, 105.00, 'INCREMENTO_PRECIO', '2026-11-18 23:55:45'),
(7, 3, 6, 200.00, 300.00, 'INCREMENTO_PRECIO', '2026-11-23 13:14:05'),
(8, 3, 12, 300.00, 400.00, 'INCREMENTO_PRECIO', '2026-11-23 13:16:59'),
(9, 3, 6, 400.00, 450.00, 'INCREMENTO_PRECIO', '2026-11-23 13:17:11'),
(10, 3, 6, 450.00, 470.00, 'INCREMENTO_PRECIO', '2026-11-25 11:53:24');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `carritos`
--

CREATE TABLE `carritos` (
  `id_carrito` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `carritos`
--

INSERT INTO `carritos` (`id_carrito`, `id_usuario`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(2, 6, '2026-11-19 02:45:10', '2026-11-19 02:45:10'),
(3, 8, '2026-11-23 12:23:24', '2026-11-23 12:23:24'),
(4, 9, '2026-12-05 00:05:48', '2026-12-05 00:05:48');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categorias`
--

CREATE TABLE `categorias` (
  `id_categoria` int(11) NOT NULL,
  `nombre` varchar(80) NOT NULL,
  `estado` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `categorias`
--

INSERT INTO `categorias` (`id_categoria`, `nombre`, `estado`, `creado_en`) VALUES
(1, 'Poleras', 'activo', '2026-12-01 21:15:40'),
(2, 'Pantalones', 'activo', '2026-12-01 21:15:40'),
(3, 'Hoodies', 'activo', '2026-12-01 21:15:40'),
(4, 'Accesorios', 'activo', '2026-12-01 21:15:40'),
(5, 'Baggy', 'activo', '2026-12-01 21:15:40'),
(6, 'baggy la ropa', 'activo', '2026-12-01 21:15:40'),
(7, '1', 'activo', '2026-12-01 21:15:40'),
(10, 'chaquetas', 'activo', '2026-12-01 22:50:13');

--
-- Disparadores `categorias`
--
DELIMITER $$
CREATE TRIGGER `delete_categoria` AFTER DELETE ON `categorias` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'categorias', 'DELETE', NOW(), USER(), OLD.id_categoria, 'AFTER',
        JSON_OBJECT(
            'id_categoria', OLD.id_categoria,
            'nombre', OLD.nombre,
            'estado', OLD.estado,
            'creado_en', OLD.creado_en
        ),
        NULL
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_categoria` AFTER INSERT ON `categorias` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'categorias', 'INSERT', NOW(), USER(), NEW.id_categoria, 'AFTER', NULL,
        JSON_OBJECT(
            'id_categoria', NEW.id_categoria,
            'nombre', NEW.nombre,
            'estado', NEW.estado,
            'creado_en', NEW.creado_en
        )
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_categoria` AFTER UPDATE ON `categorias` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'categorias', 'UPDATE', NOW(), USER(), NEW.id_categoria, 'AFTER',
        JSON_OBJECT(
            'id_categoria', OLD.id_categoria,
            'nombre', OLD.nombre,
            'estado', OLD.estado,
            'creado_en', OLD.creado_en
        ),
        JSON_OBJECT(
            'id_categoria', NEW.id_categoria,
            'nombre', NEW.nombre,
            'estado', NEW.estado,
            'creado_en', NEW.creado_en
        )
    );

    IF NEW.nombre <> OLD.nombre THEN
        UPDATE `productos`
           SET `categoria` = NEW.nombre
         WHERE `id_categoria` = NEW.id_categoria;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_pedidos`
--

CREATE TABLE `detalle_pedidos` (
  `id_detalle` int(11) NOT NULL,
  `id_pedido` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_pedidos`
--

INSERT INTO `detalle_pedidos` (`id_detalle`, `id_pedido`, `id_variante`, `cantidad`, `precio_unitario`) VALUES
(1, 1, 16, 1, 50.00),
(2, 2, 16, 1, 67.00),
(3, 3, 18, 1, 200.00),
(4, 4, 19, 1, 300.00),
(5, 5, 18, 1, 200.00),
(6, 6, 14, 1, 67.00);

--
-- Disparadores `detalle_pedidos`
--
DELIMITER $$
CREATE TRIGGER `delete_detalle_pedido` AFTER DELETE ON `detalle_pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'detalle_pedidos', 'DELETE', NOW(), USER(), OLD.id_detalle, 'AFTER',
            JSON_OBJECT(
                'id_detalle', OLD.id_detalle,
                'id_pedido', OLD.id_pedido,
                'id_variante', OLD.id_variante,
                'cantidad', OLD.cantidad,
                'precio_unitario', OLD.precio_unitario
            ),
            NULL
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_detalle_pedido` AFTER INSERT ON `detalle_pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'detalle_pedidos', 'INSERT', NOW(), USER(), NEW.id_detalle, 'AFTER', NULL,
            JSON_OBJECT(
                'id_detalle', NEW.id_detalle,
                'id_pedido', NEW.id_pedido,
                'id_variante', NEW.id_variante,
                'cantidad', NEW.cantidad,
                'precio_unitario', NEW.precio_unitario
            )
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_detalle_pedido` AFTER UPDATE ON `detalle_pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'detalle_pedidos', 'UPDATE', NOW(), USER(), NEW.id_detalle, 'AFTER',
            JSON_OBJECT(
                'id_detalle', OLD.id_detalle,
                'id_pedido', OLD.id_pedido,
                'id_variante', OLD.id_variante,
                'cantidad', OLD.cantidad,
                'precio_unitario', OLD.precio_unitario
            ),
            JSON_OBJECT(
                'id_detalle', NEW.id_detalle,
                'id_pedido', NEW.id_pedido,
                'id_variante', NEW.id_variante,
                'cantidad', NEW.cantidad,
                'precio_unitario', NEW.precio_unitario
            )
        );
    END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `items_carrito`
--

CREATE TABLE `items_carrito` (
  `id_item` int(11) NOT NULL,
  `id_carrito` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `fecha_agregado` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `items_carrito`
--

INSERT INTO `items_carrito` (`id_item`, `id_carrito`, `id_variante`, `cantidad`, `fecha_agregado`) VALUES
(11, 2, 24, 1, '2026-12-02 13:32:12'),
(12, 4, 15, 1, '2026-12-05 00:05:48');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id_pedido` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `estado` enum('pendiente','pagado','enviado','entregado','cancelado') DEFAULT 'pendiente',
  `metodo_pago` varchar(50) NOT NULL,
  `direccion_envio` text NOT NULL,
  `fecha_pedido` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id_pedido`, `id_usuario`, `total`, `estado`, `metodo_pago`, `direccion_envio`, `fecha_pedido`) VALUES
(1, 6, 50.00, 'entregado', 'Efectivo contra entrega', 'zona aenida peru pe', '2026-11-19 03:10:03'),
(2, 6, 67.00, 'pendiente', 'QR / Transferencia', 'zona cementerio', '2026-11-19 13:10:46'),
(3, 6, 200.00, 'pendiente', 'Efectivo contra entrega', 'AVENIDA PRADO', '2026-11-23 13:13:33'),
(4, 6, 300.00, '', 'QR / Transferencia', 'zona prado', '2026-11-25 11:51:15'),
(5, 6, 200.00, 'entregado', 'QR / Transferencia', 'zona avenida peru', '2026-12-01 22:22:01'),
(6, 6, 67.00, 'pendiente', 'QR / Transferencia', 'zona el prado', '2026-12-02 12:40:30');

--
-- Disparadores `pedidos`
--
DELIMITER $$
CREATE TRIGGER `delete_pedido` AFTER DELETE ON `pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'pedidos', 'DELETE', NOW(), USER(), OLD.id_pedido, 'AFTER',
            JSON_OBJECT(
                'id_pedido', OLD.id_pedido,
                'id_usuario', OLD.id_usuario,
                'total', OLD.total,
                'estado', OLD.estado,
                'metodo_pago', OLD.metodo_pago,
                'direccion_envio', OLD.direccion_envio,
                'fecha_pedido', OLD.fecha_pedido
            ),
            NULL
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_pedido` AFTER INSERT ON `pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'pedidos', 'INSERT', NOW(), USER(), NEW.id_pedido, 'AFTER', NULL,
            JSON_OBJECT(
                'id_pedido', NEW.id_pedido,
                'id_usuario', NEW.id_usuario,
                'total', NEW.total,
                'estado', NEW.estado,
                'metodo_pago', NEW.metodo_pago,
                'direccion_envio', NEW.direccion_envio,
                'fecha_pedido', NEW.fecha_pedido
            )
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_pedido` AFTER UPDATE ON `pedidos` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'pedidos', 'UPDATE', NOW(), USER(), NEW.id_pedido, 'AFTER',
            JSON_OBJECT(
                'id_pedido', OLD.id_pedido,
                'id_usuario', OLD.id_usuario,
                'total', OLD.total,
                'estado', OLD.estado,
                'metodo_pago', OLD.metodo_pago,
                'direccion_envio', OLD.direccion_envio,
                'fecha_pedido', OLD.fecha_pedido
            ),
            JSON_OBJECT(
                'id_pedido', NEW.id_pedido,
                'id_usuario', NEW.id_usuario,
                'total', NEW.total,
                'estado', NEW.estado,
                'metodo_pago', NEW.metodo_pago,
                'direccion_envio', NEW.direccion_envio,
                'fecha_pedido', NEW.fecha_pedido
            )
        );
    END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `productos`
--

CREATE TABLE `productos` (
  `id_producto` int(240) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `descripcion` text NOT NULL,
  `precio` int(250) NOT NULL,
  `stock` int(11) NOT NULL,
  `id_categoria` int(11) NOT NULL DEFAULT 0,
  `categoria` varchar(255) NOT NULL DEFAULT '',
  `calificacion` decimal(3,2) NOT NULL,
  `estado` enum('activo','desactivado','agotado') NOT NULL DEFAULT 'activo',
  `foto_pro` varchar(250) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `productos`
--

INSERT INTO `productos` (`id_producto`, `nombre`, `descripcion`, `precio`, `stock`, `id_categoria`, `categoria`, `calificacion`, `estado`, `foto_pro`) VALUES
(2, 'prueba2', 'ropa de prueba de muestra pe prueba de cambios editar crud', 67, 7, 6, 'baggy la ropa', 3.00, 'activo', 'prueba2.jpg'),
(8, 'Hoodie Street Classic', 'Polerón oversize de algodón friso premium', 180, 15, 3, 'hoodies', 5.00, 'activo', 'prueba3.jpg'),
(9, 'tenis', 'tenis rojo', 123, 10, 4, 'accesorios', 4.50, 'activo', 'default.jpg'),
(10, 'producto prueba', 'de tela', 200, 23, 3, 'hoodies', 5.00, 'activo', 'prod_6afef4372f0017.45073073.jpg'),
(11, 'prenda de prueba', 'tela de seda', 300, 14, 3, 'hoodies', 5.00, 'activo', 'prod_6afef4d88d66b8.34118961.jpg'),
(12, 'baggy pant', 'negros', 200, 5, 5, 'baggy', 5.00, 'activo', 'prod_6b0439baa02552.70927532.jpg'),
(13, 'baggy cargo', 'pantalon de tela', 450, 0, 7, '1', 5.00, 'activo', 'prod_6b06ced5872f37.59661547.jpg'),
(17, 'prueba categoria', 'tela de algodon', 67, 30, 10, 'chaquetas', 5.00, 'activo', 'prod_6b0f4f4ebf6c66.04312901.jpg'),
(18, 'baggy chompa', 'chompa de bagggy', 56, 10, 5, 'Baggy', 5.00, 'activo', 'prod_6b1008d08e9df0.40921415.jpg'),
(19, 'ropafachera', 'tela', 175, 4, 5, 'Baggy', 5.00, 'activo', 'prod_6b101e5fcb7bc7.69476733.jpg');

--
-- Disparadores `productos`
--
DELIMITER $$
CREATE TRIGGER `insert_producto` AFTER INSERT ON `productos` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'productos', 'INSERT', NOW(), USER(), NEW.id_producto, 'AFTER', NULL,
        JSON_OBJECT(
            'id_producto', NEW.id_producto,
            'nombre', NEW.nombre,
            'descripcion', NEW.descripcion,
            'precio', NEW.precio,
            'stock', NEW.stock,
            'id_categoria', NEW.id_categoria,
            'categoria', NEW.categoria,
            'calificacion', NEW.calificacion,
            'estado', NEW.estado,
            'foto_pro', NEW.foto_pro
        )
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `productos_delete` BEFORE DELETE ON `productos` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'productos', 'DELETE', NOW(), USER(), OLD.id_producto, 'BEFORE',
        JSON_OBJECT(
            'id_producto', OLD.id_producto,
            'nombre', OLD.nombre,
            'descripcion', OLD.descripcion,
            'precio', OLD.precio,
            'stock', OLD.stock,
            'id_categoria', OLD.id_categoria,
            'categoria', OLD.categoria,
            'calificacion', OLD.calificacion,
            'estado', OLD.estado,
            'foto_pro', OLD.foto_pro
        ),
        NULL
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `productos_sync_categoria_insert` BEFORE INSERT ON `productos` FOR EACH ROW BEGIN
    DECLARE v_id INT DEFAULT NULL;
    DECLARE v_nombre VARCHAR(80) DEFAULT NULL;

    IF (NEW.id_categoria IS NULL OR NEW.id_categoria = 0) AND TRIM(COALESCE(NEW.categoria, '')) <> '' THEN
        SELECT `id_categoria`, `nombre`
          INTO v_id, v_nombre
          FROM `categorias`
         WHERE LOWER(`nombre`) = LOWER(TRIM(NEW.categoria))
         LIMIT 1;

        IF v_id IS NULL THEN
            INSERT INTO `categorias` (`nombre`) VALUES (TRIM(NEW.categoria));
            SET v_id = LAST_INSERT_ID();
            SET v_nombre = TRIM(NEW.categoria);
        END IF;

        SET NEW.id_categoria = v_id;
        SET NEW.categoria = v_nombre;
    ELSEIF NEW.id_categoria > 0 AND TRIM(COALESCE(NEW.categoria, '')) = '' THEN
        SELECT `nombre`
          INTO v_nombre
          FROM `categorias`
         WHERE `id_categoria` = NEW.id_categoria
         LIMIT 1;

        IF v_nombre IS NOT NULL THEN
            SET NEW.categoria = v_nombre;
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `productos_sync_categoria_update` BEFORE UPDATE ON `productos` FOR EACH ROW BEGIN
    DECLARE v_id INT DEFAULT NULL;
    DECLARE v_nombre VARCHAR(80) DEFAULT NULL;

    IF NEW.id_categoria = OLD.id_categoria
       AND LOWER(TRIM(COALESCE(NEW.categoria, ''))) <> LOWER(TRIM(COALESCE(OLD.categoria, '')))
       AND TRIM(COALESCE(NEW.categoria, '')) <> '' THEN

        SELECT `id_categoria`, `nombre`
          INTO v_id, v_nombre
          FROM `categorias`
         WHERE LOWER(`nombre`) = LOWER(TRIM(NEW.categoria))
         LIMIT 1;

        IF v_id IS NULL THEN
            INSERT INTO `categorias` (`nombre`) VALUES (TRIM(NEW.categoria));
            SET v_id = LAST_INSERT_ID();
            SET v_nombre = TRIM(NEW.categoria);
        END IF;

        SET NEW.id_categoria = v_id;
        SET NEW.categoria = v_nombre;
    ELSEIF NEW.id_categoria <> OLD.id_categoria
           AND TRIM(COALESCE(NEW.categoria, '')) = TRIM(COALESCE(OLD.categoria, '')) THEN
        SELECT `nombre`
          INTO v_nombre
          FROM `categorias`
         WHERE `id_categoria` = NEW.id_categoria
         LIMIT 1;

        IF v_nombre IS NOT NULL THEN
            SET NEW.categoria = v_nombre;
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_producto` AFTER UPDATE ON `productos` FOR EACH ROW BEGIN
    INSERT INTO `auditoria` (
        `nombre_tabla`, `operacion`, `fecha_operacion`, `usuario_bd`, `clave_registro`, `momento`, `datos_anteriores`, `datos_nuevos`
    ) VALUES (
        'productos', 'UPDATE', NOW(), USER(), NEW.id_producto, 'AFTER',
        JSON_OBJECT(
            'id_producto', OLD.id_producto,
            'nombre', OLD.nombre,
            'descripcion', OLD.descripcion,
            'precio', OLD.precio,
            'stock', OLD.stock,
            'id_categoria', OLD.id_categoria,
            'categoria', OLD.categoria,
            'calificacion', OLD.calificacion,
            'estado', OLD.estado,
            'foto_pro', OLD.foto_pro
        ),
        JSON_OBJECT(
            'id_producto', NEW.id_producto,
            'nombre', NEW.nombre,
            'descripcion', NEW.descripcion,
            'precio', NEW.precio,
            'stock', NEW.stock,
            'id_categoria', NEW.id_categoria,
            'categoria', NEW.categoria,
            'calificacion', NEW.calificacion,
            'estado', NEW.estado,
            'foto_pro', NEW.foto_pro
        )
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pujas`
--

CREATE TABLE `pujas` (
  `id_puja` int(11) NOT NULL,
  `id_subasta` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `fecha_puja` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pujas`
--

INSERT INTO `pujas` (`id_puja`, `id_subasta`, `id_usuario`, `monto`, `fecha_puja`) VALUES
(5, 2, 3, 100.00, '2026-11-18 12:53:44'),
(6, 2, 8, 105.00, '2026-11-18 23:55:45'),
(7, 3, 6, 300.00, '2026-11-23 13:14:05'),
(8, 3, 12, 400.00, '2026-11-23 13:16:59'),
(9, 3, 6, 450.00, '2026-11-23 13:17:11'),
(10, 3, 6, 470.00, '2026-11-25 11:53:24');

--
-- Disparadores `pujas`
--
DELIMITER $$
CREATE TRIGGER `actualizar_subasta_tras_puja` AFTER INSERT ON `pujas` FOR EACH ROW BEGIN
UPDATE subastas 
    SET precio_actual = NEW.monto,
        id_ganador = NEW.id_usuario
    WHERE id_subasta = NEW.id_subasta;
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `delete_puja_auditoria` AFTER DELETE ON `pujas` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'pujas', 'DELETE', NOW(), USER(), OLD.id_puja, 'AFTER',
            JSON_OBJECT(
                'id_puja', OLD.id_puja,
                'id_subasta', OLD.id_subasta,
                'id_usuario', OLD.id_usuario,
                'monto', OLD.monto,
                'fecha_puja', OLD.fecha_puja
            ),
            NULL
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_puja_auditoria` AFTER INSERT ON `pujas` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'pujas', 'INSERT', NOW(), USER(), NEW.id_puja, 'AFTER', NULL,
            JSON_OBJECT(
                'id_puja', NEW.id_puja,
                'id_subasta', NEW.id_subasta,
                'id_usuario', NEW.id_usuario,
                'monto', NEW.monto,
                'fecha_puja', NEW.fecha_puja
            )
        );
    END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `resenas`
--

CREATE TABLE `resenas` (
  `id_resena` int(11) NOT NULL,
  `id_producto` int(240) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `id_pedido` int(11) NOT NULL,
  `puntuacion` tinyint(1) NOT NULL CHECK (`puntuacion` between 1 and 5),
  `comentario` text DEFAULT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `resenas`
--

INSERT INTO `resenas` (`id_resena`, `id_producto`, `id_usuario`, `id_pedido`, `puntuacion`, `comentario`, `fecha_creacion`) VALUES
(1, 10, 6, 5, 5, 'q buena tela lo volveria a comprar fan de la compra', '2026-12-01 22:46:21'),
(2, 2, 6, 1, 3, 'mala tela', '2026-12-01 22:49:04');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `subastas`
--

CREATE TABLE `subastas` (
  `id_subasta` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `precio_base` decimal(10,2) NOT NULL,
  `precio_actual` decimal(10,2) NOT NULL,
  `incremento_minimo` decimal(10,2) DEFAULT 5.00,
  `fecha_inicio` datetime NOT NULL,
  `fecha_fin` datetime NOT NULL,
  `id_ganador` int(11) DEFAULT NULL,
  `estado` enum('activa','finalizada','cancelada') DEFAULT 'activa'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `subastas`
--

INSERT INTO `subastas` (`id_subasta`, `id_producto`, `precio_base`, `precio_actual`, `incremento_minimo`, `fecha_inicio`, `fecha_fin`, `id_ganador`, `estado`) VALUES
(2, 2, 300.00, 105.00, 5.00, '2026-11-18 08:52:00', '2026-11-18 20:03:00', 8, 'activa'),
(3, 2, 200.00, 470.00, 10.00, '2026-11-18 20:30:00', '2026-12-03 08:43:06', 6, 'activa'),
(4, 13, 67.00, 67.00, 5.00, '2026-12-02 08:43:00', '2026-12-16 08:43:00', NULL, 'activa');

--
-- Disparadores `subastas`
--
DELIMITER $$
CREATE TRIGGER `auditoria_subasta_precio` BEFORE UPDATE ON `subastas` FOR EACH ROW BEGIN
    IF OLD.precio_actual <> NEW.precio_actual THEN
        INSERT INTO auditoria_subastas (
            id_subasta, 
            id_usuario, 
            precio_anterior, 
            precio_nuevo, 
            accion
        ) VALUES (
            OLD.id_subasta, 
            NEW.id_ganador, 
            OLD.precio_actual, 
            NEW.precio_actual, 
            'INCREMENTO_PRECIO'
        );
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `delete_subasta` AFTER DELETE ON `subastas` FOR EACH ROW BEGIN 
        INSERT INTO `auditoria` (
            `nombre_tabla`,
            `operacion`,
            `fecha_operacion`,
            `usuario_bd`,
            `clave_registro`,
            `momento`,
            `datos_anteriores`,
            `datos_nuevos`
        )
        VALUES (
            'subastas',
            'DELETE',
            NOW(),
            USER(),
            OLD.id_subasta, 
            'AFTER',
            JSON_OBJECT(
                'id_subasta', OLD.id_subasta,
                'id_producto', OLD.id_producto,
                'precio_base', OLD.precio_base,
                'precio_actual', OLD.precio_actual,
                'incremento_minimo', OLD.incremento_minimo,
                'fecha_inicio', OLD.fecha_inicio,
                'fecha_fin', OLD.fecha_fin,
                'id_ganador', OLD.id_ganador,
                'estado', OLD.estado
            ),
            NULL
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_subasta` AFTER INSERT ON `subastas` FOR EACH ROW BEGIN 
        INSERT INTO `auditoria` (
            `nombre_tabla`,
            `operacion`,
            `fecha_operacion`,
            `usuario_bd`,
            `clave_registro`,
            `momento`,
            `datos_anteriores`,
            `datos_nuevos`
        )
        VALUES (
            'subastas',
            'INSERT',
            NOW(),
            USER(),
            NEW.id_subasta, 
            'AFTER',
            NULL,
            JSON_OBJECT(
                'id_subasta', NEW.id_subasta,
                'id_producto', NEW.id_producto,
                'precio_base', NEW.precio_base,
                'precio_actual', NEW.precio_actual,
                'incremento_minimo', NEW.incremento_minimo,
                'fecha_inicio', NEW.fecha_inicio,
                'fecha_fin', NEW.fecha_fin,
                'id_ganador', NEW.id_ganador,
                'estado', NEW.estado
            )
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_subasta` AFTER UPDATE ON `subastas` FOR EACH ROW BEGIN 
        INSERT INTO `auditoria` (
            `nombre_tabla`,
            `operacion`,
            `fecha_operacion`,
            `usuario_bd`,
            `clave_registro`,
            `momento`,
            `datos_anteriores`,
            `datos_nuevos`
        )
        VALUES (
            'subastas',
            'UPDATE',
            NOW(),
            USER(),
            NEW.id_subasta, 
            'AFTER',
            JSON_OBJECT(
                'id_subasta', OLD.id_subasta,
                'id_producto', OLD.id_producto,
                'precio_base', OLD.precio_base,
                'precio_actual', OLD.precio_actual,
                'incremento_minimo', OLD.incremento_minimo,
                'fecha_inicio', OLD.fecha_inicio,
                'fecha_fin', OLD.fecha_fin,
                'id_ganador', OLD.id_ganador,
                'estado', OLD.estado
            ),
            JSON_OBJECT(
                'id_subasta', NEW.id_subasta,
                'id_producto', NEW.id_producto,
                'precio_base', NEW.precio_base,
                'precio_actual', NEW.precio_actual,
                'incremento_minimo', NEW.incremento_minimo,
                'fecha_inicio', NEW.fecha_inicio,
                'fecha_fin', NEW.fecha_fin,
                'id_ganador', NEW.id_ganador,
                'estado', NEW.estado
            )
        );
    END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `apellido` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `rol` enum('cliente','admin','asesor','subastador','inactivo') DEFAULT 'cliente',
  `foto_perfil` varchar(250) NOT NULL DEFAULT 'default_user.jpg',
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nombre`, `apellido`, `email`, `password_hash`, `telefono`, `rol`, `foto_perfil`, `creado_en`) VALUES
(3, 'andres', 'flores', 'andrelex602@gmail.com', '$2y$10$7SHK3sV.SizGCKsdVasCk.Wa4g7JHaeHeUU/0BUb9jmRt9YVnwMri', NULL, 'cliente', 'user_3_1795006467.jpg', '2026-11-07 03:43:37'),
(4, 'admin', 'istradorpro', 'andre@baggy.com', '$2y$10$PTnNr7sd8QgBef7ovDQqGuJtlBiJ98d5MyBZr7Y3Qf6aenkxUvjDu', '45456432', 'cliente', 'default_user.jpg', '2026-11-07 21:59:54'),
(6, 'baagy', 'elbaggy', 'baggycliente@gmai.com', '$2y$10$26FITacntRneSvREmSs8aOKanjacpI4ysjK8JdcjKgHXb0bK5snn6', '78842399', 'cliente', 'user_6_1795607932.jpg', '2026-11-09 15:50:46'),
(7, 'prueba', 'insert', 'andrelex6024@gmail.com', '$2y$10$e9reZUpGwG.xAArRIwm3tOprtC7RUK8gxDqY8Ed2QjFVXXtQ97s5.', NULL, 'cliente', 'default_user.jpg', '2026-11-16 13:38:16'),
(8, 'subastador', 'elsubastador', 'subastador@gmail.com', '$2y$10$ZjWi4n7Zbax19B9Gpi1v7uARCA7EaEZrxSjF4nHf8ItsgFxPqo8lu', NULL, 'subastador', 'default_user.jpg', '2026-11-18 11:42:12'),
(9, 'admin', 'admin', 'admin@gmail.com', '$2y$10$.kD2D72uLh6OgWq/uMg7o.nXFtZNJxz99M4exrJ2qkwVq/dMYcFhK', NULL, 'admin', 'default_user.jpg', '2026-11-18 12:46:36'),
(10, 'juanito', 'torr', 'juan@gmail.com', '$2y$10$n5n0G/.DITPreNpooiRZm.fx/CpQxnDycb.LArYv1zwHR0YrTSXEy', NULL, 'cliente', 'default_user.jpg', '2026-11-18 12:49:56'),
(11, 'franz', 'luna', 'franz@gmail.com', '$2y$10$.BGp7sS4FkxmmFBsLgriW.f4yJcf5TUriczjv56WsFAkUaE7zlrDG', NULL, 'asesor', 'default_user.jpg', '2026-11-19 13:02:49'),
(12, 'sofia', 'ibanes', 'sofia@gmail.com', '$2y$10$tafoJEf48IpF05hvkKYEg.kb4utfWHqmlQgLV3gc3yXkulSllfmKu', NULL, 'asesor', 'user_12_1795608005.jpg', '2026-11-23 13:15:58'),
(13, 'pruebaconexion', 'conexion', 'prueba@gmail.com', '$2y$10$xiz98EZUQZj84RBbb8hIuuPoExmOKkJU7SlioCkugzdtt4q.lr4kK', NULL, 'cliente', 'default_user.jpg', '2026-12-02 01:09:59'),
(14, 'gfdgfdg', 'gvhfh', 'andrles@gmail.com', '$2y$10$GQ4FNEtJzF0xnVe4Yv2JVe0yvIYeu/acrbmqYHBtCKuocxyVyCey.', '5664', 'cliente', 'default_user.jpg', '2026-12-05 00:11:50');

--
-- Disparadores `usuarios`
--
DELIMITER $$
CREATE TRIGGER `delete_usuario` AFTER DELETE ON `usuarios` FOR EACH ROW BEGIN
    INSERT INTO auditoria (
        nombre_tabla,
        operacion,
        fecha_operacion,
        usuario_bd,
        clave_registro,
        momento,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        'usuarios',
        'DELETE',
        NOW(),
        USER(),
        OLD.id_usuario,
        'AFTER',
        JSON_OBJECT(
            'id_usuario', OLD.id_usuario,
            'nombre', OLD.nombre,
            'apellido', OLD.apellido,
            'email', OLD.email,
            'telefono', OLD.telefono,
            'rol', OLD.rol,
            'foto_perfil', OLD.foto_perfil,
            'creado_en', OLD.creado_en
        ),
        NULL
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_usuarios` AFTER INSERT ON `usuarios` FOR EACH ROW BEGIN 
    INSERT INTO auditoria (
        nombre_tabla,
        operacion,
        fecha_operacion,
        usuario_bd,
        clave_registro,
        momento,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        'usuarios',
        'INSERT',
        NOW(),
        USER(),
        NEW.id_usuario, 
        'AFTER',
        NULL,
        JSON_OBJECT(
            'id_usuario', NEW.id_usuario,
            'nombre', NEW.nombre,
            'apellido', NEW.apellido,
            'email', NEW.email,
            'password_hash', NEW.password_hash,
            'telefono', NEW.telefono,
            'rol', NEW.rol,
            'foto_perfil', NEW.foto_perfil,
            'creado_en', NEW.creado_en
        )
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_usuario` AFTER UPDATE ON `usuarios` FOR EACH ROW BEGIN
    INSERT INTO auditoria (
        nombre_tabla,
        operacion,
        fecha_operacion,
        usuario_bd,
        clave_registro,
        momento,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        'usuarios',
        'UPDATE',
        NOW(),
        USER(),
        NEW.id_usuario,
        'AFTER',
        JSON_OBJECT(
            'id_usuario', OLD.id_usuario,
            'nombre', OLD.nombre,
            'apellido', OLD.apellido,
            'email', OLD.email,
            'telefono', OLD.telefono,
            'rol', OLD.rol,
            'foto_perfil', OLD.foto_perfil,
            'creado_en', OLD.creado_en
        ),
        JSON_OBJECT(
            'id_usuario', NEW.id_usuario,
            'nombre', NEW.nombre,
            'apellido', NEW.apellido,
            'email', NEW.email,
            'telefono', NEW.telefono,
            'rol', NEW.rol,
            'foto_perfil', NEW.foto_perfil,
            'creado_en', NEW.creado_en
        )
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `variantes_producto`
--

CREATE TABLE `variantes_producto` (
  `id_variante` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `talla` varchar(10) NOT NULL,
  `color` varchar(30) DEFAULT NULL,
  `foto1_pro` varchar(250) NOT NULL,
  `foto2_pro` varchar(250) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `variantes_producto`
--

INSERT INTO `variantes_producto` (`id_variante`, `id_producto`, `talla`, `color`, `foto1_pro`, `foto2_pro`) VALUES
(14, 2, 'S', 'Negro', 'pantalon_negro_front.jpg', 'pantalon_negro_back.jpg'),
(15, 2, 'M', 'Negro', 'pantalon_negro_front.jpg', 'pantalon_negro_back.jpg'),
(16, 2, 'S', 'Azul', 'pantalon_azul_front.jpg', 'pantalon_azul_back.jpg'),
(17, 2, 'M', 'Azul', 'pantalon_azul_front.jpg', 'pantalon_azul_back.jpg'),
(18, 10, 'S', 'beish', 'prod_6afef437301419.29742235.jpg', 'prod_6afef43730b729.09500114.jpg'),
(19, 11, 'S', 'beish', 'prod_6afef4d88f7bc9.54413232.jpg', 'prod_6afef4d89000d8.42361244.jpg'),
(20, 12, 'M', 'AZUL', 'prod_6b0439baa19ae2.61778868.jpg', 'prod_6b0439baa1e098.28816328.jpg'),
(21, 12, 'M', 'ROJOS', 'default.jpg', 'default.jpg'),
(22, 13, '?', 'negro', 'prod_6b06ced58970d7.35013968.jpg', 'prod_6b06ced589bc73.97497540.jpg'),
(23, 17, 's', 'negro', 'prod_6b0f4f4ec13446.94466965.jpg', 'prod_6b0f4f4ec1ac51.87910435.jpg'),
(24, 18, 'M', 'beish', 'prod_6b1008d0909206.75364090.jpg', 'prod_6b1008d0918438.53027137.png'),
(25, 19, '3XL', 'beish', 'default.jpg', 'default.jpg');

--
-- Disparadores `variantes_producto`
--
DELIMITER $$
CREATE TRIGGER `delete_variante` AFTER DELETE ON `variantes_producto` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'variantes_producto', 'DELETE', NOW(), USER(), OLD.id_variante, 'AFTER',
            JSON_OBJECT(
                'id_variante', OLD.id_variante,
                'id_producto', OLD.id_producto,
                'talla', OLD.talla,
                'color', OLD.color,
                'foto1_pro', OLD.foto1_pro,
                'foto2_pro', OLD.foto2_pro
            ),
            NULL
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_variante` AFTER INSERT ON `variantes_producto` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'variantes_producto', 'INSERT', NOW(), USER(), NEW.id_variante, 'AFTER', NULL,
            JSON_OBJECT(
                'id_variante', NEW.id_variante,
                'id_producto', NEW.id_producto,
                'talla', NEW.talla,
                'color', NEW.color,
                'foto1_pro', NEW.foto1_pro,
                'foto2_pro', NEW.foto2_pro
            )
        );
    END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_variante` AFTER UPDATE ON `variantes_producto` FOR EACH ROW BEGIN 
        INSERT INTO auditoria (
            nombre_tabla, operacion, fecha_operacion, usuario_bd, clave_registro, momento, datos_anteriores, datos_nuevos
        ) VALUES (
            'variantes_producto', 'UPDATE', NOW(), USER(), NEW.id_variante, 'AFTER',
            JSON_OBJECT(
                'id_variante', OLD.id_variante,
                'id_producto', OLD.id_producto,
                'talla', OLD.talla,
                'color', OLD.color,
                'foto1_pro', OLD.foto1_pro,
                'foto2_pro', OLD.foto2_pro
            ),
            JSON_OBJECT(
                'id_variante', NEW.id_variante,
                'id_producto', NEW.id_producto,
                'talla', NEW.talla,
                'color', NEW.color,
                'foto1_pro', NEW.foto1_pro,
                'foto2_pro', NEW.foto2_pro
            )
        );
    END
$$
DELIMITER ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indices de la tabla `auditoria_subastas`
--
ALTER TABLE `auditoria_subastas`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indices de la tabla `carritos`
--
ALTER TABLE `carritos`
  ADD PRIMARY KEY (`id_carrito`),
  ADD UNIQUE KEY `id_usuario` (`id_usuario`),
  ADD KEY `idx_carritos_usuario_id` (`id_usuario`);

--
-- Indices de la tabla `categorias`
--
ALTER TABLE `categorias`
  ADD PRIMARY KEY (`id_categoria`),
  ADD UNIQUE KEY `uq_categorias_nombre` (`nombre`);

--
-- Indices de la tabla `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `idx_detalle_pedidos_pedido_id` (`id_pedido`),
  ADD KEY `idx_detalle_pedidos_variante_id` (`id_variante`);

--
-- Indices de la tabla `items_carrito`
--
ALTER TABLE `items_carrito`
  ADD PRIMARY KEY (`id_item`),
  ADD UNIQUE KEY `uq_carrito_variante` (`id_carrito`,`id_variante`),
  ADD KEY `idx_items_carrito_carrito_id` (`id_carrito`),
  ADD KEY `idx_items_carrito_producto_id` (`id_item`),
  ADD KEY `idx_items_carrito_variante_id` (`id_variante`);

--
-- Indices de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id_pedido`),
  ADD KEY `idx_pedidos_usuario_id` (`id_usuario`),
  ADD KEY `idx_pedidos_fecha` (`fecha_pedido`),
  ADD KEY `idx_pedidos_estado` (`estado`);

--
-- Indices de la tabla `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id_producto`),
  ADD KEY `idx_productos_categoria` (`id_categoria`);

--
-- Indices de la tabla `pujas`
--
ALTER TABLE `pujas`
  ADD PRIMARY KEY (`id_puja`),
  ADD KEY `pujas` (`id_puja`),
  ADD KEY `idx_pujas_subasta_id` (`id_subasta`),
  ADD KEY `idx_pujas_subastas_id` (`id_subasta`),
  ADD KEY `idx_pujas_usuario_id` (`id_usuario`),
  ADD KEY `idx_pujas_subasta_monto` (`id_subasta`,`monto`);

--
-- Indices de la tabla `resenas`
--
ALTER TABLE `resenas`
  ADD PRIMARY KEY (`id_resena`),
  ADD UNIQUE KEY `uq_resena_usuario_producto` (`id_usuario`,`id_producto`),
  ADD KEY `idx_resenas_producto` (`id_producto`),
  ADD KEY `idx_resenas_pedido` (`id_pedido`);

--
-- Indices de la tabla `subastas`
--
ALTER TABLE `subastas`
  ADD PRIMARY KEY (`id_subasta`),
  ADD KEY `id_producto` (`id_producto`),
  ADD KEY `id_ganador` (`id_ganador`),
  ADD KEY `idx_subastas_fecha_fin` (`fecha_fin`),
  ADD KEY `idx_subastas_estado_fin` (`estado`,`fecha_fin`),
  ADD KEY `idx_subastas_estado` (`estado`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indices de la tabla `variantes_producto`
--
ALTER TABLE `variantes_producto`
  ADD PRIMARY KEY (`id_variante`),
  ADD KEY `id_producto` (`id_producto`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=120;

--
-- AUTO_INCREMENT de la tabla `auditoria_subastas`
--
ALTER TABLE `auditoria_subastas`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `carritos`
--
ALTER TABLE `carritos`
  MODIFY `id_carrito` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `categorias`
--
ALTER TABLE `categorias`
  MODIFY `id_categoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `items_carrito`
--
ALTER TABLE `items_carrito`
  MODIFY `id_item` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id_pedido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `productos`
--
ALTER TABLE `productos`
  MODIFY `id_producto` int(240) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT de la tabla `pujas`
--
ALTER TABLE `pujas`
  MODIFY `id_puja` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `resenas`
--
ALTER TABLE `resenas`
  MODIFY `id_resena` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `subastas`
--
ALTER TABLE `subastas`
  MODIFY `id_subasta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT de la tabla `variantes_producto`
--
ALTER TABLE `variantes_producto`
  MODIFY `id_variante` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `carritos`
--
ALTER TABLE `carritos`
  ADD CONSTRAINT `carritos_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE;

--
-- Filtros para la tabla `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  ADD CONSTRAINT `detalle_pedidos_ibfk_1` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE CASCADE,
  ADD CONSTRAINT `detalle_pedidos_ibfk_2` FOREIGN KEY (`id_variante`) REFERENCES `variantes_producto` (`id_variante`);

--
-- Filtros para la tabla `items_carrito`
--
ALTER TABLE `items_carrito`
  ADD CONSTRAINT `items_carrito_ibfk_1` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`) ON DELETE CASCADE,
  ADD CONSTRAINT `items_carrito_ibfk_2` FOREIGN KEY (`id_variante`) REFERENCES `variantes_producto` (`id_variante`) ON DELETE CASCADE;

--
-- Filtros para la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`);

--
-- Filtros para la tabla `productos`
--
ALTER TABLE `productos`
  ADD CONSTRAINT `fk_productos_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `pujas`
--
ALTER TABLE `pujas`
  ADD CONSTRAINT `pujas_ibfk_1` FOREIGN KEY (`id_subasta`) REFERENCES `subastas` (`id_subasta`) ON DELETE CASCADE,
  ADD CONSTRAINT `pujas_ibfk_2` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE;

--
-- Filtros para la tabla `resenas`
--
ALTER TABLE `resenas`
  ADD CONSTRAINT `fk_resenas_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_resenas_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_resenas_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE;

--
-- Filtros para la tabla `subastas`
--
ALTER TABLE `subastas`
  ADD CONSTRAINT `subastas_ibfk_1` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE,
  ADD CONSTRAINT `subastas_ibfk_2` FOREIGN KEY (`id_ganador`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL;

--
-- Filtros para la tabla `variantes_producto`
--
ALTER TABLE `variantes_producto`
  ADD CONSTRAINT `variantes_producto_ibfk_1` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
