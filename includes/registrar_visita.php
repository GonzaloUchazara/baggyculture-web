<?php
/**
 * Registra una visita única por sesión y día para calcular la tasa de conversión.
 */
function registrarVisitaTienda(PDO $pdo): void
{
    try {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }
        $sessionId = session_id();
        if (!$sessionId) {
            return;
        }

        $pdo->exec("
            CREATE TABLE IF NOT EXISTS visitas_tienda (
                id_visita INT AUTO_INCREMENT PRIMARY KEY,
                session_id VARCHAR(128) NOT NULL,
                fecha DATE NOT NULL,
                creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY uq_session_fecha (session_id, fecha)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        ");

        $stmt = $pdo->prepare("INSERT IGNORE INTO visitas_tienda (session_id, fecha) VALUES (:sid, CURDATE())");
        $stmt->execute([':sid' => $sessionId]);
    } catch (Throwable $e) {
        // Silencioso para no afectar la navegación si hubiera un error de permisos
    }
}
