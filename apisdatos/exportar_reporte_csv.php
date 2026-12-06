<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../includes/reporte_financiero_helper.php';

$periodo = $_GET['periodo'] ?? 'mensual';
$reporte = obtenerReporteFinanciero($pdo, $periodo);
$resumen = $reporte['resumen'];

$filename = 'reporte_financiero_' . $reporte['periodo'] . '_' . date('Ymd_His') . '.csv';
header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="' . $filename . '"');

$out = fopen('php://output', 'w');
// BOM UTF-8 para compatibilidad con Excel
fwrite($out, "\xEF\xBB\xBF");

fputcsv($out, ['REPORTE DE VENTAS E INGRESOS (RENDIMIENTO FINANCIERO) - BAGGYCULTURE']);
fputcsv($out, ['Periodo', ucfirst($reporte['periodo']), 'Generado', date('d/m/Y H:i')]);
fputcsv($out, []);

fputcsv($out, ['RESUMEN GENERAL']);
fputcsv($out, ['Ingresos Brutos (Bs.)', number_format($resumen['ingresos_brutos'], 2, '.', '')]);
fputcsv($out, ['Descuentos Aplicados (Bs.)', number_format($resumen['descuentos'], 2, '.', '')]);
fputcsv($out, ['Costos de Envio (Bs.)', number_format($resumen['costos_envio'], 2, '.', '')]);
fputcsv($out, ['Ingreso Neto (Bs.)', number_format($resumen['ingreso_neto'], 2, '.', '')]);
fputcsv($out, ['Ticket Promedio (Bs.)', number_format($resumen['ticket_promedio'], 2, '.', '')]);
fputcsv($out, ['Pedidos Completados', $resumen['pedidos_completados']]);
fputcsv($out, ['Visitas Registradas', $resumen['visitas']]);
fputcsv($out, ['Tasa de Conversion (%)', number_format($resumen['tasa_conversion'], 2, '.', '') . '%']);
fputcsv($out, []);

fputcsv($out, ['VENTAS POR PERIODO']);
fputcsv($out, ['Periodo', 'Pedidos', 'Ingresos Brutos (Bs.)', 'Descuentos (Bs.)', 'Costos Envio (Bs.)', 'Ingreso Neto (Bs.)']);
foreach ($reporte['serie_periodos'] as $fila) {
    fputcsv($out, [
        $fila['etiqueta_periodo'],
        $fila['cantidad_pedidos'],
        number_format($fila['ingresos_brutos'], 2, '.', ''),
        number_format($fila['descuentos'], 2, '.', ''),
        number_format($fila['costos_envio'], 2, '.', ''),
        number_format($fila['ingreso_neto'], 2, '.', ''),
    ]);
}
fputcsv($out, []);

fputcsv($out, ['VENTAS POR METODO DE PAGO']);
fputcsv($out, ['Metodo de Pago', 'Pedidos', 'Total Ventas (Bs.)']);
foreach ($reporte['metodos_pago'] as $m) {
    fputcsv($out, [
        $m['metodo_pago'],
        $m['cantidad_pedidos'],
        number_format($m['total_ventas'], 2, '.', ''),
    ]);
}

fclose($out);
exit;
