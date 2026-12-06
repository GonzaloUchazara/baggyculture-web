<?php
class Promocion {
    private $pdo;

    public function __construct($conexion) {
        $this->pdo = $conexion;
    }

    public function obtenerPromocionPorCategoria($id_categoria) {
        $sql = "SELECT id_promocion, titulo, porcentaje 
                FROM promociones_categoria 
                WHERE id_categoria = :id_categoria 
                  AND estado = 'activo' 
                  AND NOW() BETWEEN fecha_inicio AND fecha_fin 
                LIMIT 1";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute([':id_categoria' => $id_categoria]);
        return $stmt->fetch();
    }

    public function aplicarDescuento($precio_original, $porcentaje) {
        $descuento = $precio_original * ($porcentaje / 100);
        $precio_final = $precio_original - $descuento;
        return round($precio_final, 2);
    }
}