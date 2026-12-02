<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/../config/conexion.php';
// usu inc scon
if (!isset($_SESSION['id_usuario'])) {
    http_response_code(401);
    echo json_encode(['status' => 'error', 'message' => 'Debes iniciar sesión para realizar esta acción.']);
    exit;
}

$id_usuario = (int)$_SESSION['id_usuario'];
$action     = $_GET['action'] ?? $_POST['action'] ?? '';

try {
    switch ($action) {
        case 'mis_pedidos':
            $sqlPedidos = "SELECT id_pedido, total, estado, metodo_pago, direccion_envio, fecha_pedido
            FROM pedidos
                           WHERE id_usuario = ?
                           ORDER BY fecha_pedido DESC";
            $stmtPedidos = $pdo->prepare($sqlPedidos);
            $stmtPedidos->execute([$id_usuario]);
            $pedidos = $stmtPedidos->fetchAll();

        $sqlItems = "SELECT d.id_detalle, d.cantidad, d.precio_unitario,
                                pr.id_producto, pr.nombre AS producto_nombre,
                                v.talla, v.color,
                                COALESCE(NULLIF(v.foto1_pro, ''), pr.foto_pro) AS foto,
                                r.id_resena, r.puntuacion AS mi_puntuacion, r.comentario AS mi_comentario
                                FROM detalle_pedidos d
                         INNER JOIN variantes_producto v ON d.id_variante = v.id_variante
                         INNER JOIN productos pr ON v.id_producto = pr.id_producto
                         LEFT JOIN resenas r ON r.id_producto = pr.id_producto AND r.id_usuario = ?
                         WHERE d.id_pedido = ?";

                         $stmtItems = $pdo->prepare($sqlItems);


                         foreach ($pedidos as &$pedido) {
                $stmtItems->execute([$id_usuario, $pedido['id_pedido']]);
                $items = $stmtItems->fetchAll();
                foreach ($items as &$item) {
                    $item['ya_calificado'] = !empty($item['id_resena']);
                }
                $pedido['items'] = $items;
            }
            echo json_encode(['status' => 'success', 'data' => $pedidos]);
            break;
        case 'guardar_resena':
            if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
                echo json_encode(['status' => 'error', 'message' => 'Método no permitido.']);
                exit;
            }

            $id_pedido   = filter_input(INPUT_POST, 'id_pedido', FILTER_VALIDATE_INT);
            $id_producto = filter_input(INPUT_POST, 'id_producto', FILTER_VALIDATE_INT);
            $puntuacion  = filter_input(INPUT_POST, 'puntuacion', FILTER_VALIDATE_INT);
            $comentario  = trim($_POST['comentario'] ?? '');

            if (!$id_pedido || !$id_producto || !$puntuacion || $puntuacion < 1 || $puntuacion > 5) {
                echo json_encode(['status' => 'error', 'message' => 'Datos inválidos. Selecciona entre 1 y 5 estrellas.']);
                exit;
            }

            if (mb_strlen($comentario) > 500) {
                echo json_encode(['status' => 'error', 'message' => 'El comentario no puede superar los 500 caracteres.']);
                exit;
            }

            $sqlValidar = "SELECT p.id_pedido
                           FROM pedidos p
                           INNER JOIN detalle_pedidos dp ON dp.id_pedido = p.id_pedido
                           INNER JOIN variantes_producto vp ON vp.id_variante = dp.id_variante
                           WHERE p.id_pedido = ?
                             AND p.id_usuario = ?
                             AND p.estado = 'entregado'
                             AND vp.id_producto = ?
                           LIMIT 1";
            $stmtValidar = $pdo->prepare($sqlValidar);
            $stmtValidar->execute([$id_pedido, $id_usuario, $id_producto]);
            if (!$stmtValidar->fetch()) {
                echo json_encode([
                    'status'  => 'error',
                    'message' => 'Solo puedes calificar productos de tus pedidos marcados como entregados.'
                ]);
                exit;
            }

            $stmtExiste = $pdo->prepare("SELECT id_resena FROM resenas WHERE id_usuario = ? AND id_producto = ? LIMIT 1");
            $stmtExiste->execute([$id_usuario, $id_producto]);
            if ($stmtExiste->fetch()) {
                echo json_encode(['status' => 'error', 'message' => 'Ya calificaste este producto anteriormente.']);
                exit;
            }

            $pdo->beginTransaction();
            $stmtInsert = $pdo->prepare("INSERT INTO resenas (id_producto, id_usuario, id_pedido, puntuacion, comentario)
                                         VALUES (?, ?, ?, ?, ?)");

            $stmtInsert->execute([
                $id_producto,
                $id_usuario,
                $id_pedido,
                $puntuacion,
                $comentario !== '' ? $comentario : null
            ]);
            $stmtPromedio = $pdo->prepare("SELECT COALESCE(ROUND(AVG(puntuacion), 2), 0) FROM resenas WHERE id_producto = ?");
            $stmtPromedio->execute([$id_producto]);
            $nuevoPromedio = $stmtPromedio->fetchColumn();

            $stmtUpdateProd = $pdo->prepare("UPDATE productos SET calificacion = ? WHERE id_producto = ?");
            $stmtUpdateProd->execute([$nuevoPromedio, $id_producto]);
            $pdo->commit();

            echo json_encode([
                'status'        => 'success',
                'message'       => '¡Gracias por tu calificación y comentario!',
                'nuevo_promedio'=> $nuevoPromedio
            ]);
            break;
        default:
            echo json_encode(['status' => 'error', 'message' => 'Acción no reconocida.']);
            break;
    }
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    echo json_encode(['status' => 'error', 'message' => 'Error del servidor: ' . $e->getMessage()]);
}