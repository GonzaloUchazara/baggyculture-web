<?php
header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/../config/conexion.php';

$action = $_GET['action'] ?? $_POST['action'] ?? '';
try {
    switch ($action) {
        case 'listar':
            $sql = "SELECT c.id_categoria, c.nombre, c.estado, c.creado_en,
                           COUNT(p.id_producto) AS total_productos
                    FROM categorias c
                    LEFT JOIN productos p ON p.id_categoria = c.id_categoria
                    GROUP BY c.id_categoria
                    ORDER BY c.nombre ASC";
            $stmt = $pdo->query($sql);
            $categorias = $stmt->fetchAll();
            echo json_encode(['status' => 'success', 'data' => $categorias]);
            break;
            case 'listar_activas':
            $stmt = $pdo->query("CALL sp_obtener_categorias_activas()");
            $categorias = $stmt->fetchAll();
            echo json_encode(['status' => 'success', 'data' => $categorias]);
            break;

            case 'agregar':
            $nombre = trim($_POST['nombre'] ?? '');
            if ($nombre === '') {
                echo json_encode(['status' => 'error', 'message' => 'El nombre de la categoría es obligatorio']);
                exit;
            }

            if (mb_strlen($nombre) > 80) {
                echo json_encode(['status' => 'error', 'message' => 'El nombre no puede superar los 80 caracteres']);
                exit;
            }

            $stmtCheck = $pdo->prepare("SELECT id_categoria FROM categorias WHERE LOWER(nombre) = LOWER(?) LIMIT 1");
            $stmtCheck->execute([$nombre]);
            if ($stmtCheck->fetch()) {
                echo json_encode(['status' => 'error', 'message' => 'Ya existe una categoría con ese nombre']);
                exit;
            }

            $stmt = $pdo->prepare("INSERT INTO categorias (nombre) VALUES (?)");
            $stmt->execute([$nombre]);
            $id_categoria = (int)$pdo->lastInsertId();

            echo json_encode([
                'status'       => 'success',
                'message'      => 'Categoría agregada correctamente',
                'id_categoria' => $id_categoria,
                'nombre'       => $nombre
            ]);
            break;

            case 'editar':
            $id_categoria = filter_input(INPUT_POST, 'id_categoria', FILTER_VALIDATE_INT);
            $nombre       = trim($_POST['nombre'] ?? '');
            if (!$id_categoria || $nombre === '') {
                echo json_encode(['status' => 'error', 'message' => 'ID y nombre válido son obligatorios']);
                exit;
            }

            if (mb_strlen($nombre) > 80) {
                echo json_encode(['status' => 'error', 'message' => 'El nombre no puede superar los 80 caracteres']);
                exit;
            }

            $stmtCheck = $pdo->prepare("SELECT id_categoria FROM categorias WHERE LOWER(nombre) = LOWER(?) AND id_categoria <> ? LIMIT 1");
            $stmtCheck->execute([$nombre, $id_categoria]);
            if ($stmtCheck->fetch()) {
                echo json_encode(['status' => 'error', 'message' => 'Ya existe otra categoría con ese nombre']);
                exit;
            }

            $stmt = $pdo->prepare("UPDATE categorias SET nombre = ? WHERE id_categoria = ?");
            $stmt->execute([$nombre, $id_categoria]);
            echo json_encode(['status' => 'success', 'message' => 'Categoría actualizada correctamente']);
            break;

            case 'toggle_estado':
            $id_categoria = filter_input(INPUT_POST, 'id_categoria', FILTER_VALIDATE_INT);
            $estado       = $_POST['estado'] ?? '';
            if (!$id_categoria || !in_array($estado, ['activo', 'inactivo'], true)) {
                echo json_encode(['status' => 'error', 'message' => 'Datos inválidos']);
                exit;
            }
            $nuevoEstado = ($estado === 'activo') ? 'inactivo' : 'activo';
            $stmt = $pdo->prepare("UPDATE categorias SET estado = ? WHERE id_categoria = ?");
            $stmt->execute([$nuevoEstado, $id_categoria]);
            echo json_encode([
                'status'       => 'success',
                'message'      => "Categoría marcada como $nuevoEstado",
                'nuevo_estado' => $nuevoEstado
            ]);
            break;
        default:
            echo json_encode(['status' => 'error', 'message' => 'Acción no reconocida']);
            break;
    }
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        echo json_encode(['status' => 'error', 'message' => 'No se pudo completar por duplicado o relación con productos']);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'Error en base de datos: ' . $e->getMessage()]);
    }
}