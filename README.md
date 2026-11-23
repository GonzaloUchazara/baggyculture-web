# BaggyCulture

**Sistema de Gestión Web para Tienda de Ropa Urbana**

Aplicación web integral desarrollada en **PHP** y **MySQL** para la digitalización y optimización de la gestión comercial de la tienda de ropa urbana BaggyCulture (La Paz, Bolivia). Centraliza operaciones de venta, control de inventarios en tiempo real, catálogo digital interactivo, módulo de subastas en vivo con temporizadores, gestión de cotizaciones con asesores, probador virtual mediante Inteligencia Artificial y seguimiento logístico de pedidos.

Nombre de equipo: **Baggy**

---

## Tabla de contenidos

- [Características](#características)
- [Tecnologías](#tecnologías)
- [Requisitos previos](#requisitos-previos)
- [Instalación](#instalación)
- [Credenciales y roles de acceso](#credenciales-y-roles-de-acceso)
- [Módulos del sistema y flujos de prueba](#módulos-del-sistema-y-flujos-de-prueba)
- [Plan de desarrollo y sprints (SCRUM)](#plan-de-desarrollo-y-sprints-scrum)
- [Estructura relevante del proyecto](#estructura-relevante-del-proyecto)
- [Solución de problemas frecuentes](#solución-de-problemas-frecuentes)
- [Equipo](#equipo)

---

## Características

- Inicio de sesión y control de acceso con roles diferenciados: **Cliente, Asesor de Ventas, Administrador y Subastador**.
- Registro de nuevos usuarios con validación de credenciales y almacenamiento seguro mediante encriptación con `password_hash`.
- Catálogo digital interactivo con filtrado dinámico por categoría, ordenamiento por precio y control automático de existencias en tiempo real.
- Carrito de compras con cálculo dinámico de subtotales, totales y descuentos por volumen.
- Módulo de subastas en vivo para prendas exclusivas con temporizador de cuenta regresiva y validación estricta de incrementos mínimos de puja.
- Panel de control para el subastador con indicadores clave de rendimiento (KPIs), creación de subastas, extensión de tiempo y monitoreo de ofertas.
- Panel administrativo general para la administración de productos, stock, usuarios y auditoría global.
- Módulo de cotizaciones con asignación directa a asesores comerciales e integración con WhatsApp API.
- Gestión de envíos y tracking con asignación de guías de despacho y actualización de estados de entrega (Pendiente, Confirmado, Enviado, Entregado).
- Probador virtual de prendas mediante Inteligencia Artificial (Virtual Try-On) para visualización sobre fotografías de usuarios.
- Base de datos relacional con disparadores (triggers) y tablas de auditoría para el seguimiento de inserciones, modificaciones y eliminaciones.

---

## Tecnologías

| Componente | Tecnología |
|---|---|
| Backend | PHP 8.2.12 (Arquitectura MVC, PDO, sesiones nativas, transacciones seguras) |
| Frontend | HTML5, CSS3, JavaScript Vanilla (Fetch API / AJAX), Bootstrap Icons |
| Base de datos | MySQL / MariaDB 10.4.32 administrada con phpMyAdmin 5.2.1 |
| Servidor local | XAMPP 8.2.12 para Windows (Apache 2.4.58 + MariaDB 10.4.32) |
| Control de versiones | Git y GitHub |

---

## Requisitos previos

### Sistema operativo y hardware

| Requisito | Especificación |
|---|---|
| Sistema operativo | Windows 10 (versión 22H2 o superior) o Windows 11 de 64 bits (x64) |
| Procesador | 64 bits, mínimo 2 núcleos |
| Memoria RAM | Mínimo 4 GB (8 GB recomendados) |
| Espacio en disco | Mínimo 2 GB libres para XAMPP y los archivos del proyecto |
| Conexión a internet | Necesaria para clonar el repositorio y cargar fuentes e iconos externos |
| Permisos de usuario | Permisos de lectura y escritura en el directorio `C:\xampp\htdocs` |

### Software obligatorio

| Software | Versión exacta | Detalle |
|---|---|---|
| XAMPP para Windows | 8.2.12 (x64) | Incluye PHP 8.2.12, MariaDB 10.4.32, Apache 2.4.58 y phpMyAdmin 5.2.1. Instalar en `C:\xampp`. Descarga: [apachefriends.org](https://www.apachefriends.org/) |
| Navegador web | Google Chrome, Microsoft Edge o Mozilla Firefox | Versión actualizada con soporte para JavaScript habilitado |

Extensiones de PHP requeridas (habilitadas por defecto en XAMPP 8.2.12): `pdo_mysql`, `session`, `json`, `mbstring`, `fileinfo`.

Puertos requeridos en el equipo:

| Servicio | Puerto por defecto | Puerto alternativo configurado |
|---|---|---|
| Apache (HTTP) | 80 | 8080 (opcional) |
| MySQL / MariaDB | 3306 | 3307 |

### Verificación de versiones en terminal

Abre **PowerShell** o **CMD** y ejecuta:

```powershell
C:\xampp\php\php.exe -v
C:\xampp\mysql\bin\mysql.exe --version
C:\xampp\apache\bin\httpd.exe -v
git --version
```

Resultados esperados:

- `php.exe -v` muestra `PHP 8.2.12 (cli)`.
- `mysql.exe --version` muestra `Distrib 10.4.32-MariaDB`.
- `httpd.exe -v` muestra `Server version: Apache/2.4.58 (Win64)`.
- `git --version` muestra la versión instalada de Git.

---

## Instalación

### 1. Obtener el proyecto

Abre una terminal (CMD, PowerShell o Git Bash) y ejecuta:

```bash
cd C:\xampp\htdocs
git clone https://github.com/GonzaloUchazara/baggyculture-web.git baggy_culture
cd baggy_culture
```

Para actualizar tu copia local posteriormente:

```bash
git pull origin main
```

> Nota: Si descargas el proyecto comprimido en formato ZIP, asegúrate de extraerlo y renombrar la carpeta exactamente como `baggy_culture` dentro de `C:\xampp\htdocs\`.

### 2. Ubicar el proyecto en XAMPP

La estructura debe quedar en la siguiente ruta:

```text
C:\xampp\htdocs\baggy_culture\
```

### 3. Iniciar los servicios

Abre el **Panel de Control de XAMPP** (`C:\xampp\xampp-control.exe`) e inicia los servicios **Apache** y **MySQL**. Ambos módulos deben quedar en color verde.

### 4. Crear e importar la base de datos

El script completo de la base de datos se encuentra en:

```text
baggy_culture/db/baggyculture.sql
```

#### Método 1: Desde phpMyAdmin (Recomendado)
1. Ingresa a [http://localhost/phpmyadmin/](http://localhost/phpmyadmin/) desde tu navegador.
2. Haz clic en **Nueva** en la barra lateral izquierda.
3. Asigna como nombre de base de datos: `baggyculture`.
4. Selecciona el cotejamiento `utf8mb4_general_ci` y haz clic en **Crear**.
5. Con la base de datos `baggyculture` seleccionada, ve a la pestaña **Importar**.
6. Haz clic en **Seleccionar archivo** y elige `C:\xampp\htdocs\baggy_culture\db\baggyculture.sql`.
7. Haz clic en el botón **Importar** al final de la página.

#### Método 2: Desde la consola de comandos
```bash
# Si MySQL opera en el puerto 3306:
C:\xampp\mysql\bin\mysql.exe -u root -e "CREATE DATABASE IF NOT EXISTS baggyculture CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
C:\xampp\mysql\bin\mysql.exe -u root baggyculture < C:\xampp\htdocs\baggy_culture\db\baggyculture.sql

# Si MySQL opera en el puerto 3307:
C:\xampp\mysql\bin\mysql.exe -u root -P 3307 -e "CREATE DATABASE IF NOT EXISTS baggyculture CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
C:\xampp\mysql\bin\mysql.exe -u root -P 3307 baggyculture < C:\xampp\htdocs\baggy_culture\db\baggyculture.sql
```

### 5. Verificar la conexión

Revisa el archivo de conexión ubicado en:

```text
baggy_culture/config/conexion.php
```

Parámetros de conexión:

```php
$host = "localhost";
$port = "3307";          // Cambiar a "3306" si tu instalacion de MySQL utiliza el puerto por defecto
$db   = "baggyculture"; 
$user = "root";          // Usuario predeterminado en XAMPP
$pass = "";              // Contraseña vacia por defecto en XAMPP
```

> Importante: Si tu servicio local de MySQL escucha en el puerto habitual `3306`, cambia el valor de `$port = "3307";` por `$port = "3306";`.

### 6. Abrir el sistema

Ingresa en el navegador a:

[http://localhost/baggy_culture/](http://localhost/baggy_culture/)

El archivo `index.php` raíz redirige automáticamente a la vista principal en `public/index.php`.

---

## Credenciales y roles de acceso

El sistema cuenta con cuentas registradas en la base de datos de prueba para evaluar cada panel y sus permisos:

| Rol | Correo electrónico | Acceso principal y permisos |
|---|---|---|
| Administrador | `andre@baggy.com` | Gestión integral de productos, stock, usuarios y base de datos (`views/admin/admin.php`) |
| Subastador | `subastador@gmail.com` | Panel de control de subastas, publicación de eventos y métricas (`views/admin/subastador.php`) |
| Cliente | `baggycliente@gmai.com` | Navegación del catálogo, carrito de compras, pujas en vivo y perfil (`public/index.php`) |

> Nota: Los usuarios con rol de cliente también pueden registrarse directamente desde el formulario de registro disponible en el sitio web.

---

## Módulos del sistema y flujos de prueba

### 1. Tienda y Catálogo Digital
- Exploración de prendas urbanas con precios en Bolivianos (Bs.) y control de stock disponible.
- Filtrado por categorías y ordenamiento ascendente/descendente de precios.
- Agregado, visualización y retiro de artículos dentro del carrito de compras.

### 2. Autenticación y Gestión de Perfil
- Registro de nuevos clientes con validación de contraseñas y campos requeridos.
- Inicio y cierre de sesión de usuarios.
- Edición de información de perfil, actualización de número de contacto y carga de fotografía personal.

### 3. Módulo de Subastas en Vivo
- Acceso directo: [http://localhost/baggy_culture/public/subastas.php](http://localhost/baggy_culture/public/subastas.php)
- Visualización de artículos en puja activa con cronómetro en tiempo real.
- Emisión de pujas validando que el monto supere la oferta actual según el incremento mínimo configurado.

### 4. Panel del Subastador
- Acceso directo: [http://localhost/baggy_culture/views/admin/subastador.php](http://localhost/baggy_culture/views/admin/subastador.php)
- Visualización de indicadores operativos (KPIs): cantidad de subastas activas, total recaudado, pujas registradas y tasa de éxito.
- Creación de nuevas subastas asignando producto, precio base, fecha de inicio y fecha de finalización.
- Extensión del tiempo límite de subastas en curso y revisión del historial de postores.

### 5. Panel Administrativo
- Acceso directo: [http://localhost/baggy_culture/views/admin/admin.php](http://localhost/baggy_culture/views/admin/admin.php)
- Gestión del inventario de productos (creación, edición y eliminación de prendas).
- Supervisión de cuentas de usuarios y asignación de roles dentro del sistema.

---

## Plan de desarrollo y sprints (SCRUM)

El proyecto se desarrolla bajo la metodología ágil SCRUM, dividiéndose en 8 Sprints (~112 días laborables / 16 semanas):

| Sprint | Módulo / Enfoque | Duración Estimada |
| :---: | :--- | :---: |
| Sprint 1 | Autenticación, Usuarios y Seguridad | 18 días |
| Sprint 2 | Catálogo Digital y Filtros en Tiempo Real | 15 días |
| Sprint 3 | Carrito de Compras y Pasarela de Pagos | 14 días |
| Sprint 4 | Módulo de Envíos, Tracking y Logística Extendido | 16 días |
| Sprint 5 | Cotizaciones y Atención por Asesores | 11 días |
| Sprint 6 | Subastas y Pujas en Vivo | 13 días |
| Sprint 7 | Probador Virtual de Ropa con IA (Virtual Try-On) | 14 días |
| Sprint 8 | Dashboard Admin, Reportes y Despliegue en Producción | 11 días |

---

## Estructura relevante del proyecto

```text
baggy_culture/
├── assets/                 # Estilos CSS, scripts interactivos e imágenes estáticas
│   ├── css/                # Hojas de estilo modularizadas (navbar, inicio, subastador, etc.)
│   └── js/                 # Lógica interactiva del cliente (subastador.js, validaciones)
├── config/                 # Configuración del entorno
│   └── conexion.php        # Conexión centralizada PDO con MariaDB y zona horaria
├── controllers/            # Controladores del sistema (lógica de negocio MVC)
│   └── controlador.php     # Gestión de peticiones de usuario, autenticación y subastas
├── db/                     # Almacén de scripts SQL
│   └── baggyculture.sql    # Base de datos completa, tablas de auditoría y triggers
├── includes/               # Elementos de interfaz reutilizables (navbar, modales)
├── models/                 # Capa de acceso a datos mediante PDO
│   ├── producto.php        # Consultas de catálogo y productos
│   ├── subasta.php         # Lógica de subastas y control de pujas
│   └── usuario.php         # Manejo de usuarios, contraseñas y sesiones
├── public/                 # Directorio raíz accesible desde el servidor web
│   ├── index.php           # Punto de entrada principal y catálogo
│   ├── subastas.php        # Vista pública del módulo de subastas
│   └── uploads/            # Archivos multimedia subidos por los usuarios
│       ├── perfil/         # Fotografías de perfiles de usuario
│       └── productos/      # Imágenes de catálogo y variantes
├── views/                  # Vistas de la aplicación y paneles de administración
│   └── admin/
│       ├── admin.php       # Panel de administración general
│       ├── subastador.php  # Panel de gestión del subastador
│       └── subastador/     # Componentes modales y tablas del subastador
├── index.php               # Redirección automática a public/index.php
└── README.md               # Documentación general del repositorio
```

| Directorio | Contenido |
|---|---|
| `assets/` | Hojas de estilo CSS, scripts JavaScript de soporte y recursos gráficos de la interfaz |
| `config/` | Configuración de credenciales de base de datos y zona horaria local |
| `controllers/` | Controladores encargados de coordinar las peticiones entre vistas y modelos |
| `db/` | Archivos SQL para la creación y restauración de la base de datos relacional |
| `includes/` | Fragmentos comunes de la interfaz (encabezados, barra de navegación superior) |
| `models/` | Clases de acceso a datos con consultas preparadas contra MariaDB |
| `public/` | Directorio con archivos accesibles al cliente web y carpeta de subidas |
| `views/` | Vistas organizadas por perfiles de usuario y paneles de administración |

---

## Solución de problemas frecuentes

| Problema | Causa probable | Solución recomendada |
|---|---|---|
| Error de conexión: `SQLSTATE[HY000] [2002]` | El puerto asignado a MySQL en XAMPP no coincide con la configuración | Comprueba en el panel de XAMPP el puerto de MySQL (3306 o 3307) y ajusta la variable `$port` en `config/conexion.php`. |
| Las imágenes de productos o perfil no se almacenan | Ausencia de permisos de escritura en la carpeta de subidas | Verifica que los directorios `public/uploads/perfil/` y `public/uploads/productos/` cuenten con permisos de lectura y escritura. |
| Desfase horario en el cronómetro de subastas | Discrepancia entre la zona horaria del servidor web y la base de datos | La aplicación define la zona horaria `America/La_Paz` (UTC -4:00) en PHP y MySQL (`SET time_zone = '-04:00'`). Comprueba que el reloj del sistema operativo esté sincronizado. |

---

## Equipo

| Nombre Completo | Rol / Módulo Asignado | Usuario GitHub |
|---|---|---|
| **Gerald Vidal Colque Luna** | Lógica y Validaciones de Registro de Usuario | [@estgeraldvidalcolquelu-oss](https://github.com/estgeraldvidalcolquelu-oss) |
| **Gonzalo Uchazara Acarapi** | Gestión de Catálogo y Productos | [@GonzaloUchazara](https://github.com/GonzaloUchazara) |
| **Andrés Fernando Flores** | Módulo de Subastas y Base de Datos | [@estandresfernandofloresmo-create](https://github.com/estandresfernandofloresmo-create) |
| **Juan Antonio Moya** | Módulo de Asesores y Vistas | [@estjuanantoniomoyaob-web](https://github.com/estjuanantoniomoyaob-web) |
