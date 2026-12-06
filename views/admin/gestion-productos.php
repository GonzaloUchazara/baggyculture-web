<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de Productos - BaggyCulture Admin</title>
    
    <link rel="stylesheet" href="../../assets/css/gestion-productos.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
<?php include __DIR__ . '/../../includes/navbar-admin-principal.php'; ?>
    <main class="admin-container">
        
        <header class="module-header">
            <div class="header-titles">
                <h1>Gestión de Productos</h1>
                <p>Administra el catálogo, stock global, estados y variantes de prendas.</p>
            </div>
            <div class="header-actions">
                <button type="button" id="btnOpenPromoModal" class="btn btn-secondary">
                    <i class="fa-solid fa-percent"></i> Promociones
                </button>
                <button type="button" id="btnOpenCatModal" class="btn btn-secondary">
                    <i class="fa-solid fa-tags"></i> Categorías
                </button>
                <button type="button" id="btnOpenModal" class="btn btn-primary">
                    <i class="fa-solid fa-plus"></i> Nuevo Producto
                </button>
            </div>
        </header>

        
        <section class="toolbar-section">
            <div class="search-box">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="searchInput" placeholder="Buscar por nombre o categoría...">
            </div>
            <div class="filter-group">
                <select id="filterEstado" class="form-select">
                    <option value="">Todos los estados</option>
                    <option value="activo">Activo</option>
                    <option value="desactivado">Desactivado</option>
                    <option value="agotado">Agotado</option>
                </select>
                <select id="filterCategoria" class="form-select">
                <option value="">Todas las categorías</option>
                </select>
            </div>
        </section>

       
        <section class="table-container">
            <table class="custom-table" id="tablaProductos">
                <thead>
                    <tr>
                        <th width="70">Foto</th>
                        <th>Nombre</th>
                        <th>Categoría</th>
                        <th>Precio</th>
                        <th>Stock Global</th>
                        <th>Estado</th>
                        <th width="160" class="text-center">Acciones</th>
                    </tr>
                </thead>
                <tbody id="productosTableBody">
                    
                    <tr>
                        <td colspan="7" class="text-center py-4">Cargando catálogo...</td>
                    </tr>
                </tbody>
            </table>
        </section>
    </main>

   
    <div class="modal-overlay" id="productModal">
        <div class="modal-card">
            <div class="modal-header">
                <h3 id="modalTitle">Nuevo Producto</h3>
                <button type="button" class="btn-close" id="btnCloseModal">&times;</button>
            </div>

            <form id="productForm" enctype="multipart/form-data">
                <input type="hidden" id="id_producto" name="id_producto">

                <div class="modal-body">
                
                    <h4 class="form-section-title">Información Principal</h4>
                    <div class="form-grid">
                        <div class="form-group col-span-2">
                            <label for="nombre">Nombre de la prenda</label>
                            <input type="text" id="nombre" name="nombre" class="form-control" placeholder="Ej. Baggy Cargo Jeans V2" required minlength="6" maxlength="50">
                        </div>

                        <div class="form-group col-span-2">
                            <label for="descripcion">Descripción</label>
                            <textarea id="descripcion" name="descripcion" class="form-control" rows="2" placeholder="Detalles de corte, tela o confección..." required></textarea>
                        </div>

                        <div class="form-group">
                            <label for="precio">Precio (Bs.)</label>
                            <input type="number" id="precio" name="precio" class="form-control" min="45" step="1" placeholder="Ej. 180" required>
                        </div>

                        <div class="form-group">
                            <label for="stock">Stock Total Inicial</label>
                            <input type="number" id="stock" name="stock" class="form-control" min="0" placeholder="Ej. 20" required>
                        </div>

                        <div class="form-group">
                            <label for="id_categoria">Categoría</label>
                        <div class="input-with-btn">
                        <select id="id_categoria" name="id_categoria" class="form-select" required>
                            <option value="">Selecciona una categoría</option>
                        </select>
                        <button type="button" id="btnQuickAddCat" class="btn btn-secondary btn-sm" title="Nueva categoría">
                        <i class="fa-solid fa-plus"></i>
                        </button>
                        </div>
                        </div>

                        <div class="form-group">
                            <label for="estado">Estado</label>
                            <select id="estado" name="estado" class="form-select" required>
                                <option value="activo">Activo</option>
                                <option value="desactivado">Desactivado</option>
                                <option value="agotado">Agotado</option>
                            </select>
                        </div>

                        <div class="form-group col-span-2">
                            <label for="foto_pro">Foto Principal de Portada</label>
                            <input type="file" id="foto_pro" name="foto_pro" class="form-control" accept="image/*">
                            <small class="help-text">Imagen principal para la card en catálogo.</small>
                        </div>
                    </div>

                   
                    <div class="variants-header">
                        <h4 class="form-section-title">Variantes de Producto</h4>
                        <button type="button" id="btnAddVariant" class="btn btn-secondary btn-sm">
                            <i class="fa-solid fa-plus"></i> Añadir Variante
                        </button>
                    </div>

                    <div id="variantsContainer" class="variants-list">
                       
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" id="btnCancelModal">Cancelar</button>
                    <button type="submit" class="btn btn-primary" id="btnSaveProduct">
                        <i class="fa-solid fa-floppy-disk"></i> Guardar Producto
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="categoryModal">
        <div class="modal-card category-modal-card">
            <div class="modal-header">
                <h3>Gestión de Categorías</h3>
                <button type="button" class="btn-close" id="btnCloseCatModal">&times;</button>
            </div>

            <div class="modal-body">
                <form id="categoryForm" class="category-add-form">
                    <label for="newCategoryName" class="field-label-sm">Nueva categoría</label>
                    <div class="category-add-row">
                        <input type="text" id="newCategoryName" name="nombre" class="form-control" placeholder="Ej. Chaquetas, Gorras..." maxlength="80" required>
                        <button type="submit" class="btn btn-primary" id="btnSaveCategory">
                            <i class="fa-solid fa-plus"></i> Agregar
                        </button>
                    </div>
                    <small id="categoryFeedback" class="category-feedback"></small>
                </form>

                <div class="table-container">
                    <table class="custom-table category-table">
                        <thead>
                            <tr>
                                <th>Nombre</th>
                                <th>Productos</th>
                                <th>Estado</th>
                                <th width="120" class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="categoriesTableBody">
                            <tr>
                                <td colspan="4" class="text-center py-4">Cargando categorías...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-light" id="btnCancelCatModal">Cerrar</button>
            </div>
        </div>
    </div>

    <div class="modal-overlay" id="promoModal">
        <div class="modal-card promo-modal-card">
            <div class="modal-header">
                <h3>Gestión de Promociones</h3>
                <button type="button" class="btn-close" id="btnClosePromoModal">&times;</button>
            </div>

            <div class="modal-body">
                <form id="promoForm" class="promo-form">
                    <input type="hidden" id="promoId" name="id_promocion">

                    <div class="form-grid promo-form-grid">
                        <div class="form-group">
                            <label for="promoCategoria">Categoría</label>
                            <select id="promoCategoria" name="id_categoria" class="form-select" required>
                                <option value="">Selecciona una categoría</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label for="promoTitulo">Título</label>
                            <input type="text" id="promoTitulo" name="titulo" class="form-control" placeholder="Ej. Rebajas de Temporada" maxlength="100" required>
                        </div>

                        <div class="form-group">
                            <label for="promoPorcentaje">Porcentaje (%)</label>
                            <input type="number" id="promoPorcentaje" name="porcentaje" class="form-control" min="1" max="99" step="0.01" placeholder="Ej. 20" required>
                        </div>

                        <div class="form-group">
                            <label for="promoEstado">Estado</label>
                            <select id="promoEstado" name="estado" class="form-select" required>
                                <option value="activo">Activo</option>
                                <option value="inactivo">Inactivo</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label for="promoInicio">Fecha de inicio</label>
                            <input type="datetime-local" id="promoInicio" name="fecha_inicio" class="form-control" required>
                        </div>

                        <div class="form-group">
                            <label for="promoFin">Fecha de fin</label>
                            <input type="datetime-local" id="promoFin" name="fecha_fin" class="form-control" required>
                        </div>
                    </div>

                    <div class="promo-form-actions">
                        <button type="submit" class="btn btn-primary" id="btnSavePromo">
                            <i class="fa-solid fa-plus"></i> Guardar Promoción
                        </button>
                        <button type="button" class="btn btn-light" id="btnCancelEditPromo" style="display: none;">
                            Cancelar edición
                        </button>
                    </div>
                    <small id="promoFeedback" class="category-feedback"></small>
                </form>

                <div class="table-container">
                    <table class="custom-table promo-table">
                        <thead>
                            <tr>
                                <th>Título</th>
                                <th>Categoría</th>
                                <th>Descuento</th>
                                <th>Vigencia</th>
                                <th>Estado</th>
                                <th width="110" class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="promosTableBody">
                            <tr>
                                <td colspan="6" class="text-center py-4">Cargando promociones...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-light" id="btnCancelPromoModal">Cerrar</button>
            </div>
        </div>
    </div>

    
    <script src="../../assets/js/productos.js"></script>
    <script src="../../assets/js/promociones.js"></script>
</body>
</html>