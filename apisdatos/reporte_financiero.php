<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../includes/reporte_financiero_helper.php';

$periodo = $_GET['periodo'] ?? 'mensual';

try {
    $reporte = obtenerReporteFinanciero($pdo, $periodo);
    echo json_encode([
        'status' => 'success',
        'data'   => $reporte,
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'status'  => 'error',
        'message' => 'Error al generar el reporte financiero: ' . $e->getMessage(),
    ]);
}
