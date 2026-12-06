<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

if (!isset($productos)) {
    require_once __DIR__ . '/../config/conexion.php';
    require_once __DIR__ . '/../models/producto.php';
    $productoModel = new Producto($pdo);
    $productos = $productoModel->obtenerActivosSP();
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Probador Virtual | Baggy Culture</title>
    <link rel="stylesheet" href="../assets/css/probador.css">
</head>
<body>
    <?php include __DIR__ . '/../includes/navbar.php'; ?>

    <main class="vton-main-container">
        <section class="vton-sidebar">
            <h2>1. Selecciona una Prenda</h2>
            <div id="vton-products-list" class="vton-grid-items">
                <?php if (!empty($productos)): ?>
                    <?php foreach ($productos as $producto):
                        $foto = !empty($producto['foto_pro']) ? basename($producto['foto_pro']) : 'default.jpg';
                    ?>
                        <div class="vton-card-item" data-id="<?php echo htmlspecialchars($producto['id_producto']); ?>">
                            <img src="../public/uploads/productos/<?php echo htmlspecialchars($foto); ?>" alt="<?php echo htmlspecialchars($producto['nombre']); ?>">
                            <p><?php echo htmlspecialchars($producto['nombre']); ?></p>
                        </div>
                    <?php endforeach; ?>
                <?php else: ?>
                    <p class="vton-empty-msg">No hay prendas disponibles en este momento.</p>
                <?php endif; ?>
            </div>
            

            <h2>Tipo de Prenda</h2>
            <select id="vton-garment-category" name="garment_category" class="vton-category-select" aria-label="Tipo de prenda">
                <option value="upper_body" selected>Parte Superior (Polera / Polerón)</option>
                <option value="lower_body">Parte Inferior (Pantalón / Short)</option>
            </select>


            <h2>2. Sube tu Foto</h2>
            <label for="vton-user-photo" class="vton-upload-box" id="vton-upload-box">
                <input type="file" id="vton-user-photo" accept="image/jpeg,image/png,image/webp" hidden>
                <img id="vton-user-preview" class="vton-user-preview hidden" src="" alt="Vista previa de tu foto">
                <div id="vton-upload-placeholder" class="vton-upload-placeholder">
                    <span class="vton-upload-icon">📷</span>
                    <p>Haz clic para subir tu foto</p>
                    <small>JPG, PNG o WEBP (máx. 10 MB). Usa una foto de frente con buena luz.</small>
                </div>
            </label>

            <button type="button" id="vton-btn-generate" class="vton-submit-btn" disabled>
                Probar Prenda
            </button>
        </section>

        <section class="vton-stage">
            <div id="vton-loading-state" class="vton-loader-box hidden">
                <div class="vton-spinner"></div>
                <p>Generando vista con inteligencia artificial...</p>
                <small>Esto puede tardar entre 20 y 60 segundos según la cola de Hugging Face.</small>
            </div>
            <div id="vton-empty-state" class="vton-display-box">
                <p>Selecciona una prenda del catálogo, sube una foto tuya y presiona <strong>Probar Prenda</strong> para ver cómo te quedaría.</p>
            </div>
            <div id="vton-error-box" class="vton-error-box hidden"></div>
            <div id="vton-result-wrap" class="vton-result-wrap hidden">
                <img id="vton-result-image" class="vton-preview-result" src="" alt="Resultado del probador">
                <a id="vton-download-link" class="vton-download-btn" href="" download>Descargar resultado</a>
            </div>
        </section>
    </main>

    <script src="../assets/js/probador.js"></script>
</body>
</html>
