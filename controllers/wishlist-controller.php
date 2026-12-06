<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../includes/descuentos.php';

$action = $_GET['action'] ?? $_POST['action'] ?? '';

if (!isset($_SESSION['id_usuario'])) {
    echo json_encode([
        'status'  => 'auth_required',
        'message' => 'Debes iniciar sesión para usar tu wishlist.'
    ]);
    exit;
}

$id_usuario = (int)$_SESSION['id_usuario'];

try {
    switch ($action) {
        case 'toggle':
            $id_producto = filter_input(INPUT_POST, 'id_producto', FILTER_VALIDATE_INT);

            if (!$id_producto || $id_producto <= 0) {
                echo json_encode([
                    'status'  => 'error',
                    'message' => 'Producto inválido.'
                ]);
                exit;
            }

            // Verificar que el producto exista y esté activo
            $stmtProd = $pdo->prepare("SELECT id_producto FROM productos WHERE id_producto = :id AND estado = 'activo' LIMIT 1");
            $stmtProd->execute([':id' => $id_producto]);
            if (!$stmtProd->fetch()) {
                echo json_encode([
                    'status'  => 'error',
                    'message' => 'El producto no está disponible.'
                ]);
                exit;
            }

            // Verificar si ya está en la wishlist del usuario
            $stmtCheck = $pdo->prepare("SELECT id_wishlist FROM wishlist WHERE id_usuario = :id_usuario AND id_producto = :id_producto LIMIT 1");
            $stmtCheck->execute([
                ':id_usuario'  => $id_usuario,
                ':id_producto' => $id_producto
            ]);
            $existe = $stmtCheck->fetch(PDO::FETCH_ASSOC);

            if ($existe) {
                $stmtDel = $pdo->prepare("DELETE FROM wishlist WHERE id_wishlist = :id_wishlist");
                $stmtDel->execute([':id_wishlist' => $existe['id_wishlist']]);

                echo json_encode([
                    'status'  => 'success',
                    'action'  => 'removed',
                    'message' => 'Producto eliminado de tu wishlist.'
                ]);
            } else {
                $stmtIns = $pdo->prepare("INSERT INTO wishlist (id_usuario, id_producto) VALUES (:id_usuario, :id_producto)");
                $stmtIns->execute([
                    ':id_usuario'  => $id_usuario,
                    ':id_producto' => $id_producto
                ]);

                echo json_encode([
                    'status'  => 'success',
                    'action'  => 'added',
                    'message' => 'Producto guardado en tu wishlist.'
                ]);
            }
            break;

        case 'listar':
            $sql = "
                SELECT 
                    w.id_wishlist,
                    w.creado_en,
                    p.id_producto,
                    p.nombre,
                    p.precio,
                    p.categoria,
                    p.calificacion,
                    p.foto_pro,
                    (SELECT MAX(pr.porcentaje)
                     FROM promociones_categoria pr
                     WHERE pr.id_categoria = p.id_categoria
                       AND pr.estado = 'activo'
                       AND NOW() BETWEEN pr.fecha_inicio AND pr.fecha_fin) AS promo_porcentaje
                FROM wishlist w
                INNER JOIN productos p ON w.id_producto = p.id_producto
                WHERE w.id_usuario = :id_usuario
                  AND p.estado = 'activo'
                ORDER BY w.creado_en DESC
            ";
            $stmt = $pdo->prepare($sql);
            $stmt->execute([':id_usuario' => $id_usuario]);
            $productos = $stmt->fetchAll(PDO::FETCH_ASSOC);

            foreach ($productos as $idx => $item) {
                $precioInfo = calcularPrecioProducto($item['precio'], $item['promo_porcentaje'] ?? 0);
                $productos[$idx]['tiene_descuento'] = $precioInfo['tiene_descuento'];
                $productos[$idx]['porcentaje']      = $precioInfo['porcentaje'];
                $productos[$idx]['precio_original'] = $precioInfo['precio_original'];
                $productos[$idx]['precio_final']    = $precioInfo['precio_final'];
            }

            echo json_encode([
                'status' => 'success',
                'data'   => $productos
            ]);
            break;

        case 'ids':
            $stmt = $pdo->prepare("SELECT id_producto FROM wishlist WHERE id_usuario = :id_usuario");
            $stmt->execute([':id_usuario' => $id_usuario]);
            $ids = $stmt->fetchAll(PDO::FETCH_COLUMN);

            echo json_encode([
                'status' => 'success',
                'data'   => array_map('intval', $ids)
            ]);
            break;

        default:
            echo json_encode([
                'status'  => 'error',
                'message' => 'Acción no reconocida.'
            ]);
            break;
    }
} catch (PDOException $e) {
    echo json_encode([
        'status'  => 'error',
        'message' => 'Error en base de datos: ' . $e->getMessage()
    ]);
}