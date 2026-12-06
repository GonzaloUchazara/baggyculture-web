<?php 
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
require_once '../config/conexion.php';
require_once '../includes/descuentos.php';
$id_producto = isset($_GET['id_producto']) ? (int)$_GET['id_producto'] : 0;

$stmt = $pdo->prepare("
    SELECT p.*, pr.porcentaje AS promo_porcentaje, pr.titulo AS promo_titulo
    FROM productos p
    LEFT JOIN promociones_categoria pr
           ON p.id_categoria = pr.id_categoria
          AND pr.estado = 'activo'
          AND NOW() BETWEEN pr.fecha_inicio AND pr.fecha_fin
    WHERE p.id_producto = :id AND p.estado = 'activo'
    ORDER BY pr.porcentaje DESC
    LIMIT 1
");

$stmt->execute(['id' => $id_producto]);
$producto = $stmt->fetch(PDO::FETCH_ASSOC);

if(!$producto){
    die("no se encontro tal producto");
}

$precioInfo = calcularPrecioProducto($producto['precio'], $producto['promo_porcentaje'] ?? 0);

$stmtVar = $pdo->prepare("SELECT * FROM variantes_producto WHERE id_producto = :id");
$stmtVar->execute(['id' => $id_producto]);
$variantes = $stmtVar->fetchAll(PDO::FETCH_ASSOC);


$tallas = array_filter(array_unique(array_column($variantes,'talla')));

$ruta_disco = dirname(__DIR__) . '/public/uploads/productos/';
$fotos_galeria = [];
$colores = [];

if (!empty($producto['foto_pro']) && file_exists($ruta_disco . $producto['foto_pro'])) {
    $fotos_galeria[] = $producto['foto_pro'];
}

foreach ($variantes as $v) {
    $color_nombre = trim($v['color']);

    if (!empty($color_nombre) && !in_array($color_nombre, $colores)) {
        $colores[] = $color_nombre;

        if (!empty($v['foto1_pro']) && file_exists($ruta_disco . $v['foto1_pro']) && !in_array($v['foto1_pro'], $fotos_galeria)) {
            $fotos_galeria[] = $v['foto1_pro'];
        }

        if (!empty($v['foto2_pro']) && file_exists($ruta_disco . $v['foto2_pro']) && !in_array($v['foto2_pro'], $fotos_galeria)) {
            $fotos_galeria[] = $v['foto2_pro'];
        }
    }
}

if (empty($fotos_galeria) && !empty($producto['foto_pro'])) {
    $fotos_galeria[] = $producto['foto_pro'];
}

$stmtStats = $pdo->prepare("
    SELECT COUNT(*) AS total_resenas,
           COALESCE(ROUND(AVG(puntuacion), 1), 0) AS promedio
    FROM resenas
    WHERE id_producto = :id
");
$stmtStats->execute(['id' => $id_producto]);
$statsResenas  = $stmtStats->fetch(PDO::FETCH_ASSOC);
$total_resenas = (int)$statsResenas['total_resenas'];
$promedio_real = (float)$statsResenas['promedio'];

$stmtResenas = $pdo->prepare("
    SELECT r.puntuacion, r.comentario, r.fecha_creacion,
           u.nombre, u.apellido, u.foto_perfil
    FROM resenas r
    INNER JOIN usuarios u ON r.id_usuario = u.id_usuario
    WHERE r.id_producto = :id
    ORDER BY r.fecha_creacion DESC
");

$stmtResenas->execute(['id' => $id_producto]);
$resenas = $stmtResenas->fetchAll(PDO::FETCH_ASSOC);
function renderEstrellas($valor) {
    $llenas = (int)round($valor);
    $html = '';
    for ($i = 1; $i <= 5; $i++) {
        $html .= $i <= $llenas ? '<span class="star-filled">★</span>' : '<span class="star-empty">★</span>';
    }
    return $html;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= htmlspecialchars($producto['nombre']) ?></title>
    <link rel="stylesheet" href="../assets/css/detalle.css">
    <link rel="stylesheet" href="../assets/css/navbar.css">
</head>
<body>
    <div class="back-bar">
        <a href="catalogo.php" class="btn-back-catalog">&larr; Volver al Catálogo</a>
    </div>

    <main class="product-detail-container">

        <section class="gallery-col">
            <div class="main-image-wrap">
                <img id="mainImage" src="../public/uploads/productos/<?= htmlspecialchars($producto['foto_pro']) ?>" alt="<?= htmlspecialchars($producto['nombre']) ?>">

            </div>

            <div class="thumbnails-wrap">
                <?php foreach ($fotos_galeria as $index => $foto): ?>

                    <img 
                    src="../public/uploads/productos/<?= htmlspecialchars($foto) ?>" 
                    class="thumb <?= $index === 0 ? 'active' : '' ?>" 
                    onclick="cambiarFoto(this.src)"
                    alt="Vista <?= $index + 1 ?>">
                            
                <?php endforeach; ?>
            </div>
        </section>

        <section class="info-col">
            <span class="category-tag"><?= strtoupper(htmlspecialchars($producto['categoria'])) ?></span>
            <h1 class="product-title"><?= htmlspecialchars($producto['nombre']) ?></h1>
            <a href="#resenas" class="rating-summary-link">
                <span class="rating-stars"><?= renderEstrellas($promedio_real) ?></span>
                <?php if ($total_resenas > 0): ?>
                    <span class="rating-score"><?= number_format($promedio_real, 1) ?></span>
                    <span class="rating-count">(<?= $total_resenas ?> <?= $total_resenas === 1 ? 'reseña' : 'reseñas' ?>)</span>
                <?php else: ?>
                    <span class="rating-count">Sin calificaciones aún</span>
                <?php endif; ?>
            </a>
            <p class="product-desc"><?= nl2br(htmlspecialchars($producto['descripcion'])) ?></p>
            
            <div class="product-price">
                <?php if ($precioInfo['tiene_descuento']): ?>
                    <span class="price-original">Bs. <?= number_format($precioInfo['precio_original'], 2) ?></span>
                    <span class="price-discounted">Bs. <?= number_format($precioInfo['precio_final'], 2) ?></span>
                    <span class="price-discount-badge">-<?= (int)$precioInfo['porcentaje'] ?>%</span>
                <?php else: ?>
                    Bs. <?= number_format($precioInfo['precio_original'], 2) ?>
                <?php endif; ?>
            </div>

            <form action="agregar-carrito.php" method="POST" class="purchase-form">
                <input type="hidden" name="id_producto" value="<?= $producto['id_producto'] ?>">

                <!--colores -->
    <?php if (!empty($colores)): ?>
        <div class="selector-group">
          <label>Color:</label>
          <div class="options-pills">
            <?php foreach ($colores as $index => $color): ?>
              <label class="pill-label">
                <input type="radio" name="color" value="<?= htmlspecialchars($color) ?>" <?= $index === 0 ? 'checked' : '' ?>>
                <span class="pill-btn"><?= htmlspecialchars($color) ?></span>
              </label>
            <?php endforeach; ?>
          </div>
        </div>
      <?php endif; ?>

      <!--talla -->

      <?php if (!empty($tallas)): ?>
        <div class="selector-group">
          <label>Talla:</label>
          <div class="options-pills">
            <?php foreach ($tallas as $index => $talla): ?>
              <label class="pill-label">
                <input type="radio" name="talla" value="<?= htmlspecialchars($talla) ?>" <?= $index === 0 ? 'checked' : '' ?>>
                <span class="pill-btn pill-square"><?= htmlspecialchars($talla) ?></span>
              </label>
            <?php endforeach; ?>
          </div>
        </div>
      <?php endif; ?>

    <button type="submit" class="btn-add-cart">Añadir al carrito</button>
        </form>
    </section>

      




    <section id="resenas" class="reviews-section">
        <div class="reviews-header">
            <div>
                <h2 class="reviews-title">Opiniones de clientes</h2>
                <p class="reviews-note">
                    Solo los clientes con pedidos entregados pueden calificar este producto desde
                    
                </p>
            </div>
            <div class="reviews-average-box">
                <div class="avg-number"><?= $total_resenas > 0 ? number_format($promedio_real, 1) : '0.0' ?></div>
                <div>
                    <div class="rating-stars rating-stars-lg"><?= renderEstrellas($promedio_real) ?></div>
                    <div class="avg-total"><?= $total_resenas ?> <?= $total_resenas === 1 ? 'calificación' : 'calificaciones' ?></div>
                </div>
            </div>
        </div>
        <?php if (empty($resenas)): ?>
            <div class="reviews-empty">
                Este producto todavía no tiene comentarios. ¡Compra y califícalo cuando recibas tu pedido!
            </div>
        <?php else: ?>
            <div class="reviews-list">
                <?php foreach ($resenas as $r): 
                    $fotoUsuario = !empty($r['foto_perfil']) ? $r['foto_perfil'] : 'default_user.jpg';
                ?>
                    <article class="review-card">
                        <div class="review-top">
                            <div class="review-user">
                                <img src="../public/uploads/perfil/<?= htmlspecialchars($fotoUsuario) ?>" alt="Avatar" class="review-avatar">
                                <div>
                                    <div class="review-author">
                                        <?= htmlspecialchars($r['nombre'] . ' ' . $r['apellido']) ?>
                                        <span class="verified-badge">Compra verificada</span>
                                    </div>
                                    <div class="review-date"><?= date('d/m/Y H:i', strtotime($r['fecha_creacion'])) ?></div>
                                </div>
                            </div>
                            <div class="rating-stars"><?= renderEstrellas($r['puntuacion']) ?></div>
                        </div>
                        <?php if (!empty(trim((string)$r['comentario']))): ?>
                            <p class="review-comment"><?= nl2br(htmlspecialchars($r['comentario'])) ?></p>
                        <?php else: ?>
                            <p class="review-comment review-no-text">Calificó sin dejar comentario escrito.</p>
                        <?php endif; ?>
                    </article>
                <?php endforeach; ?>
            </div>
        <?php endif; ?>
    </section>
    </main>

    <script>
function cambiarFoto(nuevaRuta) {
  document.getElementById('mainImage').src = nuevaRuta;
  document.querySelectorAll('.thumb').forEach(el => el.classList.remove('active'));
  if (window.event && window.event.target) {
    window.event.target.classList.add('active');
  }
}
</script>

<script src="../assets/js/carrito.js"></script>
</body>
</html>
