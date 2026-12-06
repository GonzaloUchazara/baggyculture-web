<?php

require_once __DIR__ . '/../config/conexion.php';
require_once __DIR__ . '/../models/producto.php';
require_once __DIR__ . '/../apisdatos/vtonservice.php';

class ProbadorController
{
    private $productoModel;
    private $vtonService;

    public function __construct($pdo)
    {
        $this->productoModel = new Producto($pdo);
        $this->vtonService   = new VtonService();
    }

    public function index()
    {
        $productos = $this->productoModel->obtenerActivosSP();
        require_once __DIR__ . '/../views/probador.php';
    }

    public function procesar()
    {
        header('Content-Type: application/json; charset=utf-8');

        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            echo json_encode(['success' => false, 'message' => 'Método no permitido.']);
            return;
        }

        $idProducto = filter_input(INPUT_POST, 'id_producto', FILTER_VALIDATE_INT);
        if (!$idProducto) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Debes seleccionar una prenda del catálogo.']);
            return;
        }

        $categoriasPermitidas = ['upper_body', 'lower_body'];
        $categoriaInput = $_POST['categoria'] ?? 'upper_body';
        if (!in_array($categoriaInput, $categoriasPermitidas, true)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Categoría de prenda no válida.']);
            return;
        }
        $tipoPrenda = $categoriaInput;

        if (!isset($_FILES['foto_usuario']) || $_FILES['foto_usuario']['error'] !== UPLOAD_ERR_OK) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Debes subir una foto tuya válida.']);
            return;
        }

        $archivo = $_FILES['foto_usuario'];
        if ($archivo['size'] > 10 * 1024 * 1024) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Tu foto no debe superar los 10 MB.']);
            return;
        }

        $finfo = new finfo(FILEINFO_MIME_TYPE);
        $mime  = $finfo->file($archivo['tmp_name']);
        $extensionesPermitidas = [
            'image/jpeg' => 'jpg',
            'image/png'  => 'png',
            'image/webp' => 'webp'
        ];

        if (!isset($extensionesPermitidas[$mime])) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Formato no permitido. Usa JPG, PNG o WEBP.']);
            return;
        }

        $producto = $this->productoModel->obtenerPorId($idProducto);
        if (!$producto) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'La prenda seleccionada no existe o no está activa.']);
            return;
        }

        $rutaPrenda = __DIR__ . '/../public/uploads/productos/' . basename($producto['foto_pro']);
        if (!file_exists($rutaPrenda)) {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'Imagen de la prenda no encontrada en el servidor.']);
            return;
        }

        $dirProbador = __DIR__ . '/../public/uploads/probador';
        if (!is_dir($dirProbador) && !mkdir($dirProbador, 0777, true)) {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'No se pudo preparar la carpeta public/uploads/probador.']);
            return;
        }

        $ext            = $extensionesPermitidas[$mime];
        $rutaTmpUsuario = $dirProbador . '/tmp_user_' . uniqid('', true) . '.' . $ext;

        if (!move_uploaded_file($archivo['tmp_name'], $rutaTmpUsuario)) {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'No se pudo procesar tu foto temporalmente.']);
            return;
        }

        try {
            $descripcion = trim(($producto['nombre'] ?? '') . ' ' . ($producto['categoria'] ?? ''));
            $resultado   = $this->vtonService->ejecutarPrueba($rutaTmpUsuario, $rutaPrenda, $descripcion, $tipoPrenda);

            if (!$resultado['success']) {
                http_response_code(500);
                echo json_encode([
                    'success' => false,
                    'message' => $resultado['error']
                ]);
                return;
            }

            echo json_encode([
                'success'   => true,
                'image_url' => $resultado['image_url']
            ]);
        } finally {
            if (file_exists($rutaTmpUsuario)) {
                @unlink($rutaTmpUsuario);
            }
        }
    }
}

if (basename($_SERVER['SCRIPT_FILENAME'] ?? '') === 'probador-controller.php') {
    if (session_status() === PHP_SESSION_NONE) {
        session_start();
    }

    $action     = $_GET['action'] ?? $_POST['action'] ?? '';
    $controller = new ProbadorController($pdo);

    if ($action === 'procesar') {
        $controller->procesar();
    } else {
        header('Content-Type: application/json; charset=utf-8');
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Acción no reconocida.']);
    }
}
