<?php
/**
 * Calcula el precio final de un producto aplicando el porcentaje de promoción activo.
 */
function calcularPrecioProducto($precioOriginal, $porcentajePromo)
{
    $precioOriginal = (float)$precioOriginal;
    $porcentaje = !empty($porcentajePromo) ? (float)$porcentajePromo : 0.0;

    if ($porcentaje > 0) {
        $descuento = $precioOriginal * ($porcentaje / 100);
        return [
            'tiene_descuento' => true,
            'porcentaje'      => $porcentaje,
            'precio_original' => $precioOriginal,
            'precio_final'    => round($precioOriginal - $descuento, 2),
        ];
    }

    return [
        'tiene_descuento' => false,
        'porcentaje'      => 0.0,
        'precio_original' => $precioOriginal,
        'precio_final'    => $precioOriginal,
    ];
}
