<?php

class VtonService
{
    private $ootdSpaceUrl;
    private $idmSpaceUrl;
    private $outputDir;
    private $hfToken;

    public function __construct()
    {
        $this->ootdSpaceUrl = 'https://levihsu-ootdiffusion.hf.space';
        $this->idmSpaceUrl  = 'https://yisol-idm-vton.hf.space';
        $this->outputDir    = dirname(__DIR__) . '/public/uploads/probador';
        $this->hfToken      = $this->cargarToken();
    }

    private function cargarToken()
    {
        $envToken = getenv('HF_TOKEN');
        if (is_string($envToken) && trim($envToken) !== '') {
            return trim($envToken);
        }

        $configFile = dirname(__DIR__) . '/config/hf_config.php';
        if (file_exists($configFile)) {
            $config = require $configFile;
            if (is_array($config) && !empty($config['hf_token'])) {
                return trim((string)$config['hf_token']);
            }
        }

        return '';
    }

    private function obtenerHeadersAuth(array $headers = [])
    {
        if ($this->hfToken !== '') {
            $headers[] = 'Authorization: Bearer ' . $this->hfToken;
        }
        return $headers;
    }

    public function ejecutarPrueba($rutaUsuario, $rutaPrenda, $descripcionPrenda = '', $categoria = 'upper_body')
    {
        if (function_exists('set_time_limit')) {
            @set_time_limit(240);
        }

        if ($categoria === 'upper_body') {
            $resultadoIdm = $this->ejecutarIdmVton($rutaUsuario, $rutaPrenda, $descripcionPrenda);
            if ($resultadoIdm['success']) {
                return $resultadoIdm;
            }

            // Fallback a OOTDiffusion HD (especializado en parte superior) si IDM-VTON falla o agota cuota
            return $this->ejecutarOotDiffusion($rutaUsuario, $rutaPrenda, $categoria, true);
        }

        return $this->ejecutarOotDiffusion($rutaUsuario, $rutaPrenda, $categoria, false);
    }

    private function ejecutarIdmVton($rutaUsuario, $rutaPrenda, $descripcionPrenda = '')
    {
        $spaceUrl  = $this->idmSpaceUrl;
        $apiPrefix = '';

        $uploadUsuario = $this->subirArchivoTemporal($rutaUsuario, $spaceUrl, $apiPrefix);
        if (!$uploadUsuario['success']) {
            return ['success' => false, 'error' => 'Error al subir tu foto al servicio: ' . $uploadUsuario['error']];
        }

        $uploadPrenda = $this->subirArchivoTemporal($rutaPrenda, $spaceUrl, $apiPrefix);
        if (!$uploadPrenda['success']) {
            return ['success' => false, 'error' => 'Error al subir la prenda al servicio: ' . $uploadPrenda['error']];
        }

        $fileUsuario = $this->crearFileData($spaceUrl, $apiPrefix, $uploadUsuario['path'], $rutaUsuario);
        $filePrenda  = $this->crearFileData($spaceUrl, $apiPrefix, $uploadPrenda['path'], $rutaPrenda);
        $desc        = trim($descripcionPrenda) !== '' ? trim($descripcionPrenda) : 'upper body garment';

        $payload = [
            'data' => [
                [
                    'background' => $fileUsuario,
                    'layers'     => [],
                    'composite'  => null,
                ],
                $filePrenda,
                $desc,
                true,  // is_checked: auto-masking
                true,  // is_checked_crop: auto-crop y ajuste a proporción 3:4
                30,    // denoise_steps
                42     // seed
            ]
        ];

        return $this->llamarEndpointGradio($spaceUrl, $apiPrefix, '/call/tryon', $payload);
    }

    private function ejecutarOotDiffusion($rutaUsuario, $rutaPrenda, $categoria, $usarHd = false)
    {
        $spaceUrl  = $this->ootdSpaceUrl;
        $apiPrefix = '/gradio_api';

        $uploadUsuario = $this->subirArchivoTemporal($rutaUsuario, $spaceUrl, $apiPrefix);
        if (!$uploadUsuario['success']) {
            return ['success' => false, 'error' => 'Error al subir tu foto al servicio: ' . $uploadUsuario['error']];
        }

        $uploadPrenda = $this->subirArchivoTemporal($rutaPrenda, $spaceUrl, $apiPrefix);
        if (!$uploadPrenda['success']) {
            return ['success' => false, 'error' => 'Error al subir la prenda al servicio: ' . $uploadPrenda['error']];
        }

        $fileUsuario = $this->crearFileData($spaceUrl, $apiPrefix, $uploadUsuario['path'], $rutaUsuario);
        $filePrenda  = $this->crearFileData($spaceUrl, $apiPrefix, $uploadPrenda['path'], $rutaPrenda);

        if ($usarHd && $categoria === 'upper_body') {
            $endpoint = '/call/process_hd';
            $data = [
                $fileUsuario,
                $filePrenda,
                1,    // n_samples
                30,   // n_steps (subido de 20 a 30 para menos deformaciones)
                2.5,  // image_scale
                -1    // seed
            ];
        } else {
            $mapaCategorias = [
                'upper_body' => 'Upper-body',
                'lower_body' => 'Lower-body',
            ];
            $categoriaHf = $mapaCategorias[$categoria] ?? 'Upper-body';
            $endpoint = '/call/process_dc';
            $data = [
                $fileUsuario,
                $filePrenda,
                $categoriaHf,
                1,    // n_samples
                30,   // n_steps (subido de 20 a 30 para menos deformaciones)
                2.5,  // image_scale
                -1    // seed
            ];
        }

        return $this->llamarEndpointGradio($spaceUrl, $apiPrefix, $endpoint, ['data' => $data]);
    }

    private function crearFileData($spaceUrl, $apiPrefix, $remotePath, $localPath)
    {
        return [
            'path'      => $remotePath,
            'url'       => $spaceUrl . $apiPrefix . '/file=' . $remotePath,
            'orig_name' => basename($localPath),
            'size'      => filesize($localPath),
            'mime_type' => $this->obtenerMime($localPath),
            'meta'      => ['_type' => 'gradio.FileData']
        ];
    }

    private function llamarEndpointGradio($spaceUrl, $apiPrefix, $endpoint, array $payload)
    {
        $callUrl = $spaceUrl . $apiPrefix . $endpoint;

        $ch = curl_init($callUrl);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, $this->obtenerHeadersAuth(['Content-Type: application/json']));
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
        curl_setopt($ch, CURLOPT_TIMEOUT, 60);

        $response  = curl_exec($ch);
        $httpCode  = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlError = curl_error($ch);
        curl_close($ch);

        if ($response === false) {
            return ['success' => false, 'error' => 'Error de conexión con Hugging Face: ' . $curlError];
        }

        if ($httpCode !== 200) {
            return ['success' => false, 'error' => "Hugging Face respondió con HTTP {$httpCode}."];
        }

        $data = json_decode($response, true);
        if (!isset($data['event_id'])) {
            return ['success' => false, 'error' => 'Respuesta no válida del servicio de IA.'];
        }

        return $this->obtenerResultado($spaceUrl, $apiPrefix, $endpoint, $data['event_id']);
    }

    private function obtenerMime($rutaArchivo)
    {
        if (function_exists('mime_content_type')) {
            $mime = @mime_content_type($rutaArchivo);
            if ($mime) {
                return $mime;
            }
        }
        return 'image/jpeg';
    }

    private function subirArchivoTemporal($rutaArchivo, $spaceUrl, $apiPrefix)
    {
        $mime  = $this->obtenerMime($rutaArchivo);
        $cfile = new CURLFile($rutaArchivo, $mime, basename($rutaArchivo));

        $ch = curl_init($spaceUrl . $apiPrefix . '/upload');
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
        $headers = $this->obtenerHeadersAuth();
        if (!empty($headers)) {
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        }
        curl_setopt($ch, CURLOPT_POSTFIELDS, ['files' => $cfile]);
        curl_setopt($ch, CURLOPT_TIMEOUT, 60);

        $response  = curl_exec($ch);
        $httpCode  = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlError = curl_error($ch);
        curl_close($ch);

        if ($response === false) {
            return ['success' => false, 'error' => $curlError];
        }

        if ($httpCode !== 200) {
            return ['success' => false, 'error' => "HTTP {$httpCode}"];
        }

        $resultado = json_decode($response, true);
        if (empty($resultado[0])) {
            return ['success' => false, 'error' => 'No se recibió ruta temporal del servidor.'];
        }

        return ['success' => true, 'path' => $resultado[0]];
    }

    private function obtenerResultado($spaceUrl, $apiPrefix, $endpoint, $eventId)
    {
        $urlStatus = $spaceUrl . $apiPrefix . $endpoint . '/' . urlencode($eventId);

        // El endpoint SSE de Gradio mantiene la conexión abierta hasta terminar o dar error
        $ch = curl_init($urlStatus);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        $headers = $this->obtenerHeadersAuth();
        if (!empty($headers)) {
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        }
        curl_setopt($ch, CURLOPT_TIMEOUT, 150);
        curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 20);
        $response  = curl_exec($ch);
        $curlError = curl_error($ch);
        curl_close($ch);

        if ($response === false || trim($response) === '') {
            return [
                'success' => false,
                'error'   => 'El servicio de IA tardó demasiado o no respondió' . ($curlError ? ": {$curlError}" : '.')
            ];
        }

        $lineas = preg_split('/\r\n|\r|\n/', trim($response));
        $eventoActual = '';

        foreach ($lineas as $linea) {
            $linea = trim($linea);
            if ($linea === '') {
                continue;
            }

            if (strpos($linea, 'event:') === 0) {
                $eventoActual = trim(substr($linea, 6));
                continue;
            }

            if (strpos($linea, 'data:') === 0) {
                $jsonStr = trim(substr($linea, 5));
                $data = json_decode($jsonStr, true);

                if ($eventoActual === 'error') {
                    $msg = is_string($data) ? $data : ($data['message'] ?? $jsonStr);
                    return [
                        'success' => false,
                        'error'   => 'Hugging Face devolvió un error: ' . ($msg ?: 'Cuota gratuita agotada o servicio ocupado.')
                    ];
                }

                $imagenSalida = $data[0][0]['image'] ?? $data[0] ?? null;
                if (is_array($imagenSalida) && (!empty($imagenSalida['url']) || !empty($imagenSalida['path']))) {
                    $remoteUrl = !empty($imagenSalida['url'])
                        ? $imagenSalida['url']
                        : $spaceUrl . $apiPrefix . '/file=' . $imagenSalida['path'];

                    return $this->guardarResultadoLocal($remoteUrl);
                }
            }
        }

        return ['success' => false, 'error' => 'No se recibió imagen de resultado desde Hugging Face.'];
    }

    private function guardarResultadoLocal($remoteUrl)
    {
        if (!is_dir($this->outputDir) && !mkdir($this->outputDir, 0777, true)) {
            return ['success' => false, 'error' => 'No se pudo crear la carpeta public/uploads/probador.'];
        }

        $ch = curl_init($remoteUrl);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
        $headers = $this->obtenerHeadersAuth();
        if (!empty($headers)) {
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        }
        curl_setopt($ch, CURLOPT_TIMEOUT, 60);
        $imgBytes    = curl_exec($ch);
        $httpCode    = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $contentType = curl_getinfo($ch, CURLINFO_CONTENT_TYPE);
        $curlError   = curl_error($ch);
        curl_close($ch);

        if ($imgBytes === false || $httpCode !== 200 || strlen($imgBytes) === 0) {
            return [
                'success' => false,
                'error'   => 'No se pudo descargar la imagen generada' . ($curlError ? ": {$curlError}" : '.')
            ];
        }

        $ext = 'png';
        if (strpos((string)$contentType, 'jpeg') !== false || strpos((string)$contentType, 'jpg') !== false) {
            $ext = 'jpg';
        } elseif (strpos((string)$contentType, 'webp') !== false) {
            $ext = 'webp';
        }

        $nombreArchivo = 'probador_' . uniqid('', true) . '.' . $ext;
        $rutaDestino   = $this->outputDir . '/' . $nombreArchivo;

        if (file_put_contents($rutaDestino, $imgBytes) === false) {
            return ['success' => false, 'error' => 'No se pudo guardar la imagen en public/uploads/probador.'];
        }

        return [
            'success'   => true,
            'filename'  => $nombreArchivo,
            'image_url' => '../public/uploads/probador/' . $nombreArchivo
        ];
    }
}
