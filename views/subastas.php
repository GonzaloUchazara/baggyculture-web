<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../models/subasta.php';
$modeloSubasta = new subasta($pdo);
$subastas = $modeloSubasta->obtenerSubastasPublicas();

$conteos = [
    'activas' => 0,
    'proximas' => 0,
    'finalizadas' => 0,
];
foreach ($subastas as $subItem) {
    $clave = $subItem['estado_visual'] ?? 'activas';
    if (isset($conteos[$clave])) {
        $conteos[$clave]++;
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link rel="stylesheet" href="../assets/css/subastas.css">
    <link rel="stylesheet" href="../assets/css/navbar.css">
    <link rel="stylesheet" href="../assets/css/login.css">
</head>
<body>

<?php include __DIR__ . '/../includes/navbar.php'; ?>
    <header class="hero-section">
    <div class="hero-overlay"></div>
    <div class="hero-content">

    <div class="hero-badge">
        <span class="badge-dot"></span>
        <span>BAGGY CULTURE • PIEZAS ÚNICAS & PROTOTIPOS</span>
      </div>

      <h1 class="hero-title">Subastas en Tiempo Real</h1>

      <p class="hero-description">
        Consigue prendas exclusivas de edición limitada, muestras de pasarela y colaboraciones únicas. Puja directo en bolivianos (Bs).
      </p>

      <div class="hero-features">
        <div class="feature-item">
          <i class="fa-solid fa-gavel"></i>
          <span>Pujas Transparentes</span>
        </div>
        <div class="feature-item">
          <i class="fa-solid fa-shield-halved"></i>
          <span>Autenticidad Garantizada</span>
        </div>
        <div class="feature-item">
          <i class="fa-solid fa-box"></i>
          <span>Envío Asegurado</span>
        </div>
      </div>

    </div>
  </header>

  <section class="filter-bar-section">
    <div class="filter-bar-container">
        
    <div class="filter-tabs">
        <button type="button" class="tab-btn active" data-tab="activas">Activas Ahora (<?= $conteos['activas'] ?>)</button>
        <button type="button" class="tab-btn" data-tab="proximas">Próximas (<?= $conteos['proximas'] ?>)</button>
        <button type="button" class="tab-btn" data-tab="finalizadas">Finalizadas (<?= $conteos['finalizadas'] ?>)</button>
      </div>

      <div class="filter-info">
        Incremento mínimo de puja: <strong>20 Bs</strong>
      </div>

    </div>
  </section>


  <div class="contenedor-subastas-grid">
    <?php if (!empty($subastas)): ?>
      <?php foreach ($subastas as $sub): ?>
        <?php 
          $foto_nombre = !empty($sub['foto_pro']) ? $sub['foto_pro'] : (!empty($sub['foto']) ? $sub['foto'] : '');
          $ruta_fisica = __DIR__ . '/../public/uploads/productos/' . $foto_nombre;
          $foto_principal = (!empty($foto_nombre) && file_exists($ruta_fisica)) 
              ? '../public/uploads/productos/' . $foto_nombre 
              : '../public/uploads/default.jpg';
          $estado_visual = $sub['estado_visual'] ?? 'activas';
          $oculta = ($estado_visual !== 'activas') ? ' tab-oculta' : '';
        ?>

        <a href="detalle_subasta.php?id=<?= $sub['id_subasta'] ?>" class="card-lote-subasta<?= $oculta ?>" data-estado="<?= htmlspecialchars($estado_visual) ?>">
                <!-- Contenedor Imagen y Badges -->
                <div class="card-imagen-wrapper">
                    <?php if ($estado_visual === 'proximas'): ?>
                        <span class="badge-en-vivo badge-proxima">PRÓXIMA</span>
                    <?php elseif ($estado_visual === 'finalizadas'): ?>
                        <span class="badge-en-vivo badge-finalizada">FINALIZADA</span>
                    <?php else: ?>
                        <span class="badge-en-vivo">• EN VIVO</span>
                    <?php endif; ?>
                    <img src="<?= htmlspecialchars($foto_principal) ?>" alt="<?= htmlspecialchars($sub['nombre']) ?>">
                    
                    <!-- Barra flotante de tiempo -->
                    <?php if ($estado_visual === 'proximas'): ?>
                        <div class="barra-tiempo-restante" data-inicio="<?= htmlspecialchars($sub['fecha_inicio']) ?>">
                            <span class="label-tiempo">INICIA EN</span>
                            <span class="cronometro-tiempo">--h --m --s</span>
                        </div>
                    <?php elseif ($estado_visual === 'finalizadas'): ?>
                        <div class="barra-tiempo-restante">
                            <span class="label-tiempo">ESTADO</span>
                            <span class="cronometro-tiempo cronometro-finalizado">FINALIZADA</span>
                        </div>
                    <?php else: ?>
                        <div class="barra-tiempo-restante" data-fin="<?= htmlspecialchars($sub['fecha_fin']) ?>">
                            <span class="label-tiempo">TIEMPO RESTANTE</span>
                            <span class="cronometro-tiempo">--h --m --s</span>
                        </div>
                    <?php endif; ?>

                    
                </div>

                <div class="card-datos">
                    <p class="lote-categoria">LOTE #<?= str_pad($sub['id_subasta'], 3, '0', STR_PAD_LEFT) ?> • SUBASTA</p>
                    <h3 class="lote-titulo"><?= htmlspecialchars($sub['nombre']) ?></h3>
                    <p class="lote-subtitulo"><?= htmlspecialchars(substr($sub['descripcion'] ?? 'Prenda exclusiva', 0, 45)) ?>...</p>

                    <!-- Caja Gris de Puja Actual -->
                    <div class="caja-resumen-puja">
                        <div class="col-puja">
                            <span class="label-puja"><?= $estado_visual === 'finalizadas' ? 'PRECIO FINAL' : ($estado_visual === 'proximas' ? 'PRECIO BASE' : 'PUJA ACTUAL') ?></span>
                            <span class="valor-puja">Bs. <?= number_format($sub['precio_actual'], 0, ',', '.') ?></span>
                        </div>
                        <div class="col-conteo">
                            <span class="label-pujas-count">PUJAS</span>
                            <span class="valor-count">⚡ <?= $sub['total_pujas'] ?? '0' ?> pujas</span>
                        </div>
                    </div>
                </div>
            </a>
        <?php endforeach; ?>
    <?php endif; ?>
    <p id="sin-subastas-msg" class="sin-subastas<?= $conteos['activas'] > 0 ? ' tab-oculta' : '' ?>">No hay subastas activas por el momento.</p>
</div>





  <section class="how-it-works-section">
    <div class="how-it-works-container">
      
      <h2 class="section-title">¿Cómo funcionan las subastas en BaggyCulture?</h2>

      <div class="steps-grid">
        
        <!-- Paso 1 -->
        <article class="step-card">
          <div class="step-badge">1</div>
          <h3 class="step-title">Haz tu Oferta en Bolivianos</h3>
          <p class="step-description">
            Ingresa tu puja superando la oferta actual según el incremento mínimo establecido.
          </p>
        </article>

        <!-- Paso 2 -->
        <article class="step-card">
          <div class="step-badge">2</div>
          <h3 class="step-title">Monitorea en Tiempo Real</h3>
          <p class="step-description">
            Recibirás alertas instantáneas si otro participante supera tu postura antes de que cierre el reloj.
          </p>
        </article>

        <!-- Paso 3 -->
        <article class="step-card">
          <div class="step-badge">3</div>
          <h3 class="step-title">Gana & Recibe en Casa</h3>
          <p class="step-description">
            Si eres el mejor postor al finalizar el tiempo, la prenda es tuya con envío exprés incluido.
          </p>
        </article>

      </div>
    </div>
  </section>

  <!-- FOOTER -->
  <footer class="footer">
    <div class="footer-container">
      
      
      <div class="footer-left">
        <div class="footer-logo">
          BAGGY<span class="logo-dot">.</span>
        </div>
        <p class="footer-copy">
          © 2026 Baggy Studio Inc. Todos los derechos reservados.
        </p>
      </div>

      <!-- Lado derecho: Redes sociales -->
      <div class="footer-socials">
        <a href="#" aria-label="Instagram" class="social-link">
          <i class="fa-brands fa-instagram"></i>
        </a>
        <a href="#" aria-label="Facebook" class="social-link">
          <i class="fa-brands fa-facebook-f"></i>
        </a>
      </div>

    </div>
  </footer>

  <script src="../assets/js/subastatimer.js"></script>
</body>
</html>
