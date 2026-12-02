<?php

class VtonService
{
    private $spaceUrl;
    private $outputDir;

    public function __construct()
    {
        $this->spaceUrl = 'https://yisol-idm-vton.hf.space';
        $this->outputDir = dirname(__DIR__) . '/public/uploads/probador';
    }

    public function ejecutarPrueba($rutaUsuario, $rutaPrenda, $descripcionPrenda)
    {
        if (function_exists('set_time_limit')) {
            @set_time_limit(180);
        }

        $uploadUsuario = $this->subirArchivoTemporal($rutaUsuario);
        if (!$uploadUsuario['success']) {
            return ['success' => false, 'error' => 'Error al subir tu foto al servicio: ' . $uploadUsuario['error']];
        }

        $uploadPrenda = $this->subirArchivoTemporal($rutaPrenda);
        if (!$uploadPrenda['success']) {
            return ['success' => false, 'error' => 'Error al subir la prenda al servicio: ' . $uploadPrenda['error']];
        }

        $pathUsuario = $uploadUsuario['path'];
        $pathPrenda  = $uploadPrenda['path'];

        $payload = [
            'data' => [
                [
                    'background' => [
                        'path'      => $pathUsuario,
                        'url'       => $this->spaceUrl . '/file=' . $pathUsuario,
                        'orig_name' => basename($rutaUsuario),
                        'size'      => filesize($rutaUsuario),
                        'mime_type' => $this->obtenerMime($rutaUsuario),
                        'meta'      => ['_type' => 'gradio.FileData']
                    ],
                    'layers'    => [],
                    'composite' => null
                ],
                [
                    'path'      => $pathPrenda,
                    'url'       => $this->spaceUrl . '/file=' . $pathPrenda,
                    'orig_name' => basename($rutaPrenda),
                    'size'      => filesize($rutaPrenda),
                    'mime_type' => $this->obtenerMime($rutaPrenda),
                    'meta'      => ['_type' => 'gradio.FileData']
                ],
                !empty($descripcionPrenda) ? $descripcionPrenda : 'upper-body clothing',
                true,
                false,
                30,
                42
            ]
        ];

        $ch = curl_init($this->spaceUrl . '/call/tryon');
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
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

        return $this->obtenerResultado($data['event_id']);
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

    private function subirArchivoTemporal($rutaArchivo)
    {
        $mime  = $this->obtenerMime($rutaArchivo);
        $cfile = new CURLFile($rutaArchivo, $mime, basename($rutaArchivo));

        $ch = curl_init($this->spaceUrl . '/upload');
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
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

    private function obtenerResultado($eventId)
    {
        $urlStatus = $this->spaceUrl . '/call/tryon/' . urlencode($eventId);

        // El endpoint SSE de Gradio mantiene la conexión abierta hasta terminar o dar error
        $ch = curl_init($urlStatus);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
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

                if (isset($data[0]['url']) || isset($data[0]['path'])) {
                    $remoteUrl = !empty($data[0]['url'])
                        ? $data[0]['url']
                        : $this->spaceUrl . '/file=' . $data[0]['path'];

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
