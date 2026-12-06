<?php
/**
 * Calcula los datos del reporte de Ventas e Ingresos (Rendimiento Financiero).
 */
function obtenerReporteFinanciero(PDO $pdo, string $periodo = 'mensual'): array
{
    $periodosValidos = ['diario', 'semanal', 'mensual', 'anual'];
    if (!in_array($periodo, $periodosValidos, true)) {
        $periodo = 'mensual';
    }

    // Rango de fechas y agrupación según período
    switch ($periodo) {
        case 'diario':
            $fechaInicio = date('Y-m-d 00:00:00', strtotime('-13 days'));
            $fechaInicioDate = date('Y-m-d', strtotime('-13 days'));
            $groupExpr = "DATE_FORMAT(p.fecha_pedido, '%Y-%m-%d')";
            $labelExpr = "DATE_FORMAT(p.fecha_pedido, '%d/%m/%Y')";
            break;
        case 'semanal':
            $fechaInicio = date('Y-m-d 00:00:00', strtotime('-11 weeks'));
            $fechaInicioDate = date('Y-m-d', strtotime('-11 weeks'));
            $groupExpr = "DATE_FORMAT(p.fecha_pedido, '%x-W%v')";
            $labelExpr = "CONCAT('Sem ', DATE_FORMAT(p.fecha_pedido, '%v / %x'))";
            break;
        case 'anual':
            $fechaInicio = date('Y-01-01 00:00:00', strtotime('-4 years'));
            $fechaInicioDate = date('Y-01-01', strtotime('-4 years'));
            $groupExpr = "DATE_FORMAT(p.fecha_pedido, '%Y')";
            $labelExpr = "DATE_FORMAT(p.fecha_pedido, '%Y')";
            break;
        case 'mensual':
        default:
            $fechaInicio = date('Y-m-01 00:00:00', strtotime('-11 months'));
            $fechaInicioDate = date('Y-m-01', strtotime('-11 months'));
            $groupExpr = "DATE_FORMAT(p.fecha_pedido, '%Y-%m')";
            $labelExpr = "DATE_FORMAT(p.fecha_pedido, '%m/%Y')";
            break;
    }

    // Subconsulta por pedido para obtener bruto sin duplicar filas por detalle_pedidos
    $sqlSeries = "
        SELECT
            {$groupExpr} AS clave_periodo,
            {$labelExpr} AS etiqueta_periodo,
            COUNT(*) AS cantidad_pedidos,
            COALESCE(SUM(COALESCE(det.bruto_pedido, p.total)), 0) AS ingresos_brutos,
            COALESCE(SUM(GREATEST(COALESCE(det.bruto_pedido, p.total) - p.total, 0)), 0) AS descuentos,
            0.00 AS costos_envio,
            COALESCE(SUM(p.total), 0) AS ingreso_neto
        FROM pedidos p
        LEFT JOIN (
            SELECT
                dp.id_pedido,
                SUM(dp.cantidad * COALESCE(prod.precio, dp.precio_unitario)) AS bruto_pedido
            FROM detalle_pedidos dp
            LEFT JOIN variantes_producto vp ON dp.id_variante = vp.id_variante
            LEFT JOIN productos prod ON vp.id_producto = prod.id_producto
            GROUP BY dp.id_pedido
        ) det ON det.id_pedido = p.id_pedido
        WHERE p.estado IN ('pagado', 'enviado', 'entregado')
          AND p.fecha_pedido >= :fecha_inicio
        GROUP BY clave_periodo, etiqueta_periodo
        ORDER BY clave_periodo ASC
    ";
    $stmtSeries = $pdo->prepare($sqlSeries);
    $stmtSeries->execute([':fecha_inicio' => $fechaInicio]);
    $series = $stmtSeries->fetchAll(PDO::FETCH_ASSOC);

    $ingresosBrutos = 0.0;
    $descuentos = 0.0;
    $costosEnvio = 0.0;
    $ingresoNeto = 0.0;
    $pedidosCompletados = 0;

    foreach ($series as &$fila) {
        $fila['cantidad_pedidos'] = (int)$fila['cantidad_pedidos'];
        $fila['ingresos_brutos']  = round((float)$fila['ingresos_brutos'], 2);
        $fila['descuentos']       = round((float)$fila['descuentos'], 2);
        $fila['costos_envio']     = round((float)$fila['costos_envio'], 2);
        $fila['ingreso_neto']     = round((float)$fila['ingreso_neto'], 2);

        $ingresosBrutos     += $fila['ingresos_brutos'];
        $descuentos         += $fila['descuentos'];
        $costosEnvio        += $fila['costos_envio'];
        $ingresoNeto        += $fila['ingreso_neto'];
        $pedidosCompletados += $fila['cantidad_pedidos'];
    }
    unset($fila);

    $ticketPromedio = $pedidosCompletados > 0 ? round($ingresoNeto / $pedidosCompletados, 2) : 0.0;

    // Ventas por método de pago en el mismo período
    $sqlMetodos = "
        SELECT
            COALESCE(NULLIF(TRIM(metodo_pago), ''), 'No especificado') AS metodo_pago,
            COUNT(*) AS cantidad_pedidos,
            COALESCE(SUM(total), 0) AS total_ventas
        FROM pedidos
        WHERE estado IN ('pagado', 'enviado', 'entregado')
          AND fecha_pedido >= :fecha_inicio
        GROUP BY COALESCE(NULLIF(TRIM(metodo_pago), ''), 'No especificado')
        ORDER BY total_ventas DESC
    ";
    $stmtMetodos = $pdo->prepare($sqlMetodos);
    $stmtMetodos->execute([':fecha_inicio' => $fechaInicio]);
    $metodosPago = $stmtMetodos->fetchAll(PDO::FETCH_ASSOC);

    foreach ($metodosPago as &$m) {
        $m['cantidad_pedidos'] = (int)$m['cantidad_pedidos'];
        $m['total_ventas']     = round((float)$m['total_ventas'], 2);
    }
    unset($m);

    // Visitas para tasa de conversión (maneja el caso en que aún no exista la tabla)
    $visitas = 0;
    try {
        $stmtVisitas = $pdo->prepare("SELECT COUNT(*) FROM visitas_tienda WHERE fecha >= :fecha_inicio");
        $stmtVisitas->execute([':fecha_inicio' => $fechaInicioDate]);
        $visitas = (int)$stmtVisitas->fetchColumn();
    } catch (Throwable $e) {
        $visitas = 0;
    }

    $tasaConversion = $visitas > 0 ? round(($pedidosCompletados / $visitas) * 100, 2) : 0.0;

    return [
        'periodo' => $periodo,
        'resumen' => [
            'ingresos_brutos'     => round($ingresosBrutos, 2),
            'descuentos'          => round($descuentos, 2),
            'costos_envio'        => round($costosEnvio, 2),
            'ingreso_neto'        => round($ingresoNeto, 2),
            'ticket_promedio'     => $ticketPromedio,
            'pedidos_completados' => $pedidosCompletados,
            'visitas'             => $visitas,
            'tasa_conversion'     => $tasaConversion,
        ],
        'serie_periodos' => $series,
        'metodos_pago'   => $metodosPago,
    ];
}
