<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../includes/registrar_visita.php';
registrarVisitaTienda($pdo);

$busqueda = isset($_GET['q']) ? trim($_GET['q']) : '';
$orden = isset($_GET['orden']) ? trim($_GET['orden']) : 'destacados';

$sql = "SELECT p.id_producto, p.nombre, p.precio, p.id_categoria, p.categoria, p.calificacion, p.estado, p.foto_pro,
               pr.id_promocion, pr.titulo AS promo_titulo, pr.porcentaje AS promo_porcentaje
        FROM productos p
        LEFT JOIN promociones_categoria pr 
               ON p.id_categoria = pr.id_categoria 
              AND pr.estado = 'activo' 
              AND NOW() BETWEEN pr.fecha_inicio AND pr.fecha_fin
        WHERE p.estado = 'activo'";
$params = [];

if ($busqueda !== '') {
    $sql .= " AND (nombre LIKE :busqueda_nom OR categoria LIKE :busqueda_cat)";
    $params[':busqueda_nom'] = '%' . $busqueda . '%';
    $params[':busqueda_cat'] = '%' . $busqueda . '%';
}

switch ($orden) {
    case 'precio-menor':
        $sql .= " ORDER BY precio ASC";
        break;
    case 'precio-mayor':
        $sql .= " ORDER BY precio DESC";
        break;
    default:
        $sql .= " ORDER BY calificacion DESC, id_producto DESC";
        break;
}

$stmt = $pdo->prepare($sql);
$stmt->execute($params);
$productos = $stmt->fetchAll();
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Catálogo | BaggyCulture</title>
    <link rel="stylesheet" href="../assets/css/navbar.css">
    <link rel="stylesheet" href="../assets/css/login.css">
    <link rel="stylesheet" href="../assets/css/catalogo.css">
</head>
<body>

<?php include __DIR__ . '/../includes/navbar.php'; ?>

<section class="category-hero">
  <div class="category-hero-content">
    <span class="category-hero-tag">COLECCIÓN EXCLUSIVA</span>
    <h1 class="category-hero-title">
        <?php echo ($busqueda !== '') ? htmlspecialchars($busqueda) : 'Catálogo Completo'; ?>
    </h1>
    <p class="category-hero-desc">
      Cortes limpios, materiales premium y estilo contemporáneo diseñados para el uso diario.
    </p>
  </div>
</section>

<div class="catalog-toolbar">
  <div class="catalog-toolbar-container">
    <p class="products-count">Mostrando <?php echo count($productos); ?> productos</p>

    <div class="toolbar-search">
        <form method="GET" action="">
            <input type="hidden" name="orden" value="<?php echo htmlspecialchars($orden); ?>">
            <input type="text" name="q" placeholder="Buscar en catalogo..." value="<?php echo htmlspecialchars($busqueda); ?>"/>
        </form>
    </div>

    <div class="sort-box">
      <form method="GET" action="" id="form-sort">
        <?php if ($busqueda !== ''): ?>
            <input type="hidden" name="q" value="<?php echo htmlspecialchars($busqueda); ?>">
        <?php endif; ?>
        <label for="sort-select">Ordenar por:</label>
        <select id="sort-select" name="orden" class="sort-dropdown" onchange="this.form.submit()">
          <option value="destacados" <?php echo ($orden === 'destacados') ? 'selected' : ''; ?>>Destacados</option>
          <option value="precio-menor" <?php echo ($orden === 'precio-menor') ? 'selected' : ''; ?>>Precio: Menor a Mayor</option>
          <option value="precio-mayor" <?php echo ($orden === 'precio-mayor') ? 'selected' : ''; ?>>Precio: Mayor a Menor</option>
        </select>
      </form>
    </div>
  </div>
</div>

<div class="catalogo-grid"> 
    <?php if (!empty($productos)): ?>
        <?php foreach ($productos as $producto): ?>
            <?php 
            $ruta_imagen = !empty($producto['foto_pro']) ? '../public/uploads/productos/' . $producto['foto_pro'] : '../public/uploads/default.jpg';
            $tiene_descuento = !empty($producto['promo_porcentaje']) && $producto['promo_porcentaje'] > 0;
            $precio_original = (float)$producto['precio'];
            $precio_final = $precio_original;

            if ($tiene_descuento) {
                $descuento = $precio_original * ($producto['promo_porcentaje'] / 100);
                $precio_final = round($precio_original - $descuento, 2);
            }
            ?>

            <div class="card">
                <div class="card-media">
                    <a href="detalles.php?id_producto=<?php echo $producto['id_producto']; ?>">
                        <img src="<?php echo htmlspecialchars($ruta_imagen); ?>" alt="<?php echo htmlspecialchars($producto['nombre']); ?>" class="card-img">
                    </a>

                    <?php if ($tiene_descuento): ?>
                        <span class="badge-promo">-<?php echo intval($producto['promo_porcentaje']); ?>%</span>
                    <?php elseif ($producto['calificacion'] >= 4.5): ?>
                        <span class="badge-bestseller">POPULAR</span>
                    <?php endif; ?>

                    <button class="btn-wishlist" data-id="<?php echo $producto['id_producto']; ?>" aria-label="Añadir a favoritos" type="button">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                        </svg>
                    </button>
                </div>

                <div class="card-content">
                    <div class="card-meta">
                        <span class="category"><?php echo htmlspecialchars($producto['categoria']); ?></span>
                        <div class="rating">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                                <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
                            </svg>
                            <span><?php echo number_format($producto['calificacion'], 1); ?></span>
                        </div>
                    </div>

                    <h3 class="card-title"><?php echo htmlspecialchars($producto['nombre']); ?></h3>
                    <div class="card-price-container">
                        <?php if ($tiene_descuento): ?>
                            <span class="card-price-original"><?php echo number_format($precio_original, 2); ?> Bs</span>
                            <span class="card-price-discounted"><?php echo number_format($precio_final, 2); ?> Bs</span>
                        <?php else: ?>
                            <span class="card-price"><?php echo number_format($precio_original, 2); ?> Bs</span>
                        <?php endif; ?>
                    </div>

                    <button class="btn-add" data-id="<?php echo $producto['id_producto']; ?>" type="button">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M19 6h-2c0-2.76-2.24-5-5-5S7 3.24 7 6H5c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V8c0-1.1-.9-2-2-2zm-7-3c1.66 0 3 1.34 3 3H9c0-1.66 1.34-3 3-3zm7 17H5V8h2v2c0 .55.45 1 1 1s1-.45 1-1V8h6v2c0 .55.45 1 1 1s1-.45 1-1V8h2v12z"/>
                        </svg>
                        <span>Añadir al Carrito</span>
                    </button>
                </div>
            </div>
        <?php endforeach; ?>
    <?php else: ?>
        <p>No se encontraron productos disponibles</p>
    <?php endif; ?>
</div>

    <script src="../assets/js/carrito.js"></script>
    <script src="../assets/js/wishlist.js"></script>
</body>
</html>