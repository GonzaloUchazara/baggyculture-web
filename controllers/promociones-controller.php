<?php
header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/../config/conexion.php';

$action = $_GET['action'] ?? $_POST['action'] ?? '';

function normalizarFechaMysql($valor) {
    $valor = trim((string)$valor);
    if ($valor === '') {
        return null;
    }
    $valor = str_replace('T', ' ', $valor);
    $ts = strtotime($valor);
    if ($ts === false) {
        return null;
    }
    return date('Y-m-d H:i:s', $ts);
}

try {
    switch ($action) {
        case 'listar':
            $sql = "SELECT pr.id_promocion, pr.id_categoria, pr.titulo, pr.porcentaje,
                           pr.fecha_inicio, pr.fecha_fin, pr.estado,
                           c.nombre AS categoria_nombre
                    FROM promociones_categoria pr
                    INNER JOIN categorias c ON pr.id_categoria = c.id_categoria
                    ORDER BY pr.id_promocion DESC";
            $stmt = $pdo->query($sql);
            $promociones = $stmt->fetchAll(PDO::FETCH_ASSOC);
            echo json_encode(['status' => 'success', 'data' => $promociones]);
            break;

        case 'guardar':
            $id_promocion = filter_input(INPUT_POST, 'id_promocion', FILTER_VALIDATE_INT);
            $id_categoria = filter_input(INPUT_POST, 'id_categoria', FILTER_VALIDATE_INT);
            $titulo       = trim($_POST['titulo'] ?? '');
            $porcentaje   = filter_input(INPUT_POST, 'porcentaje', FILTER_VALIDATE_FLOAT);
            $fecha_inicio = normalizarFechaMysql($_POST['fecha_inicio'] ?? '');
            $fecha_fin    = normalizarFechaMysql($_POST['fecha_fin'] ?? '');
            $estado       = $_POST['estado'] ?? 'activo';

            if (!$id_categoria || $titulo === '' || $porcentaje === false) {
                echo json_encode(['status' => 'error', 'message' => 'Categoría, título y porcentaje son obligatorios']);
                exit;
            }

            if (mb_strlen($titulo) > 100) {
                echo json_encode(['status' => 'error', 'message' => 'El título no puede superar los 100 caracteres']);
                exit;
            }

            if ($porcentaje <= 0 || $porcentaje >= 100) {
                echo json_encode(['status' => 'error', 'message' => 'El porcentaje debe ser mayor a 0 y menor a 100']);
                exit;
            }

            if (!$fecha_inicio || !$fecha_fin) {
                echo json_encode(['status' => 'error', 'message' => 'Las fechas de inicio y fin son obligatorias']);
                exit;
            }

            if (strtotime($fecha_fin) < strtotime($fecha_inicio)) {
                echo json_encode(['status' => 'error', 'message' => 'La fecha de fin no puede ser menor a la fecha de inicio']);
                exit;
            }

            if (!in_array($estado, ['activo', 'inactivo'], true)) {
                echo json_encode(['status' => 'error', 'message' => 'Estado inválido']);
                exit;
            }

            if ($estado === 'activo') {
                $sqlSolape = "SELECT id_promocion, titulo
                              FROM promociones_categoria
                              WHERE id_categoria = :id_cat
                                AND estado = 'activo'
                                AND fecha_inicio <= :fecha_fin
                                AND fecha_fin >= :fecha_inicio";
                $paramsSolape = [
                    ':id_cat'       => $id_categoria,
                    ':fecha_inicio' => $fecha_inicio,
                    ':fecha_fin'    => $fecha_fin,
                ];
                if ($id_promocion) {
                    $sqlSolape .= " AND id_promocion <> :id_promo";
                    $paramsSolape[':id_promo'] = $id_promocion;
                }
                $sqlSolape .= " LIMIT 1";
                $stmtSolape = $pdo->prepare($sqlSolape);
                $stmtSolape->execute($paramsSolape);
                if ($otra = $stmtSolape->fetch(PDO::FETCH_ASSOC)) {
                    echo json_encode([
                        'status'  => 'error',
                        'message' => 'Ya existe una promoción activa en esa categoría para esas fechas (' . $otra['titulo'] . ')'
                    ]);
                    exit;
                }
            }

            if ($id_promocion) {
                $sql = "UPDATE promociones_categoria
                        SET id_categoria = :id_categoria,
                            titulo       = :titulo,
                            porcentaje   = :porcentaje,
                            fecha_inicio = :fecha_inicio,
                            fecha_fin    = :fecha_fin,
                            estado       = :estado
                        WHERE id_promocion = :id_promocion";
                $stmt = $pdo->prepare($sql);
                $stmt->execute([
                    ':id_categoria' => $id_categoria,
                    ':titulo'       => $titulo,
                    ':porcentaje'   => $porcentaje,
                    ':fecha_inicio' => $fecha_inicio,
                    ':fecha_fin'    => $fecha_fin,
                    ':estado'       => $estado,
                    ':id_promocion' => $id_promocion,
                ]);
                echo json_encode(['status' => 'success', 'message' => 'Promoción actualizada correctamente']);
            } else {
                $sql = "INSERT INTO promociones_categoria (id_categoria, titulo, porcentaje, fecha_inicio, fecha_fin, estado)
                        VALUES (:id_categoria, :titulo, :porcentaje, :fecha_inicio, :fecha_fin, :estado)";
                $stmt = $pdo->prepare($sql);
                $stmt->execute([
                    ':id_categoria' => $id_categoria,
                    ':titulo'       => $titulo,
                    ':porcentaje'   => $porcentaje,
                    ':fecha_inicio' => $fecha_inicio,
                    ':fecha_fin'    => $fecha_fin,
                    ':estado'       => $estado,
                ]);
                echo json_encode(['status' => 'success', 'message' => 'Promoción creada correctamente']);
            }
            break;

        case 'toggle_estado':
            $id_promocion = filter_input(INPUT_POST, 'id_promocion', FILTER_VALIDATE_INT);
            $estado       = $_POST['estado'] ?? '';
            if (!$id_promocion || !in_array($estado, ['activo', 'inactivo'], true)) {
                echo json_encode(['status' => 'error', 'message' => 'Datos inválidos']);
                exit;
            }
            $nuevoEstado = ($estado === 'activo') ? 'inactivo' : 'activo';
            $stmt = $pdo->prepare("UPDATE promociones_categoria SET estado = ? WHERE id_promocion = ?");
            $stmt->execute([$nuevoEstado, $id_promocion]);
            echo json_encode([
                'status'       => 'success',
                'message'      => "Promoción marcada como $nuevoEstado",
                'nuevo_estado' => $nuevoEstado,
            ]);
            break;

        default:
            echo json_encode(['status' => 'error', 'message' => 'Acción no reconocida']);
            break;
    }
} catch (PDOException $e) {
    echo json_encode(['status' => 'error', 'message' => 'Error en base de datos: ' . $e->getMessage()]);
}
