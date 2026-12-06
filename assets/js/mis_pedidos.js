document.addEventListener('DOMContentLoaded', function () {
    const tabWishlist = document.getElementById('tab-wishlist');
const listaWishlist = document.getElementById('listaWishlist');
let wishlistCargada = false;
    const navItems = document.querySelectorAll('.perfil-nav .nav-item[data-tab]');
    const tabDatos = document.getElementById('tab-datos');
    const tabPedidos = document.getElementById('tab-pedidos');
    const listaMisPedidos = document.getElementById('listaMisPedidos');
    // Elementos del modal
    const modal = document.getElementById('modalResena');
    const formResena = document.getElementById('formResena');
    const tituloModal = document.getElementById('modalResenaTitulo');
    const inputPedido = document.getElementById('resenaIdPedido');
    const inputProducto = document.getElementById('resenaIdProducto');
    const inputPuntuacion = document.getElementById('resenaPuntuacion');
    const inputComentario = document.getElementById('resenaComentario');
    const starBtns = document.querySelectorAll('#starSelector .star-btn');
    const feedback = document.getElementById('resenaFeedback');
    const btnCerrarModal = document.getElementById('btnCerrarModalResena');
    const btnEnviar = document.getElementById('btnEnviarResena');



    let pedidosCargados = false;
    function escapeHtml(texto) {
        const div = document.createElement('div');
        div.textContent = texto ?? '';
        return div.innerHTML;
    }
    function pintarEstrellas(valor) {
        starBtns.forEach(btn => {
            const v = parseInt(btn.dataset.value, 10);
            btn.classList.toggle('active', v <= valor);
        });
    }
    function cambiarTab(tab) {
    navItems.forEach(a => a.classList.toggle('active', a.dataset.tab === tab));

    tabDatos.style.display = 'none';
    tabPedidos.style.display = 'none';
    if (tabWishlist) tabWishlist.style.display = 'none';

    if (tab === 'pedidos') {
        tabPedidos.style.display = 'block';
        if (!pedidosCargados) {
            cargarMisPedidos();
        }
    } else if (tab === 'wishlist' && tabWishlist) {
        tabWishlist.style.display = 'block';
        if (!wishlistCargada) {
            cargarWishlist();
        }
    } else {
        tabDatos.style.display = 'block';
    }
}
    navItems.forEach(item => {
        item.addEventListener('click', function (e) {
            e.preventDefault();
            const tab = this.dataset.tab;
            if (tab) {
                window.history.replaceState(null, '', `#${tab}`);
                cambiarTab(tab);
            }
        });
    });

    if (window.location.hash === '#pedidos') {
        cambiarTab('pedidos');
    } else if (window.location.hash === '#wishlist') {
        cambiarTab('wishlist');
    }
    function generarEstrellasTexto(n) {
        const num = Math.max(0, Math.min(5, parseInt(n, 10) || 0));
        return '★'.repeat(num) + '☆'.repeat(5 - num);
    }
    async function cargarMisPedidos() {
        listaMisPedidos.innerHTML = '<p class="pedidos-vacio">Cargando tus pedidos...</p>';
        try {
            const res = await fetch('../controllers/resenas-controller.php?action=mis_pedidos');
            const json = await res.json();
            if (json.status !== 'success') {
                listaMisPedidos.innerHTML = `<p class="pedidos-vacio">${escapeHtml(json.message)}</p>`;
                return;
            }
            pedidosCargados = true;
            const pedidos = json.data || [];
            if (pedidos.length === 0) {
                listaMisPedidos.innerHTML = '<p class="pedidos-vacio">Aún no has realizado ningún pedido.</p>';
                return;
            }
            listaMisPedidos.innerHTML = pedidos.map(p => {
                const estadoClase = `estado-${escapeHtml(p.estado)}`;
                const itemsHtml = (p.items || []).map(item => {
                    let accionHtml = '';
                    if (item.ya_calificado) {
                        accionHtml = `
                            <div class="resena-hecha">
                                <span class="resena-hecha-estrellas">${generarEstrellasTexto(item.mi_puntuacion)}</span>
                                Ya calificaste este producto
                            </div>`;
                    } else if (p.estado === 'entregado') {
                        accionHtml = `
                            <button type="button"
                                class="btn-calificar"
                                data-pedido="${p.id_pedido}"
                                data-producto="${item.id_producto}"
                                data-nombre="${escapeHtml(item.producto_nombre)}">
                                ★ Calificar y comentar
                            </button>`;
                    } else {
                        accionHtml = `<span class="resena-bloqueada">Disponible cuando sea entregado</span>`;
                    }
                    return `
                        <div class="pedido-item">
                            <div class="pedido-item-info">
                                <img src="../public/uploads/productos/${escapeHtml(item.foto)}" alt="${escapeHtml(item.producto_nombre)}" class="pedido-item-img">
                                <div>
                                    <a href="detalles.php?id_producto=${item.id_producto}" class="pedido-item-nombre">${escapeHtml(item.producto_nombre)}</a>
                                    <div class="pedido-item-detalle">
                                        Talla: ${escapeHtml(item.talla)} | Color: ${escapeHtml(item.color)} | Cant: ${item.cantidad} · Bs. ${Number(item.precio_unitario).toFixed(2)}
                                    </div>
                                </div>
                            </div>
                            <div class="pedido-item-accion">${accionHtml}</div>
                        </div>`;
                }).join('');
                return `
                    <article class="pedido-card">
                        <div class="pedido-header">
                            <div class="pedido-meta">
                                <span class="pedido-id">Pedido #${p.id_pedido}</span>
                                <span class="pedido-fecha">${escapeHtml(p.fecha_pedido)} · ${escapeHtml(p.metodo_pago)}</span>
                            </div>
                            <div class="pedido-estado-total">
                                <span class="estado-badge ${estadoClase}">${escapeHtml(p.estado)}</span>
                                <span class="pedido-total">Bs. ${Number(p.total).toFixed(2)}</span>
                            </div>
                        </div>
                        <div class="pedido-items">${itemsHtml}</div>
                    </article>`;
            }).join('');
            // Conectar botones "Calificar y comentar"
            document.querySelectorAll('.btn-calificar').forEach(btn => {
                btn.addEventListener('click', function () {
                    inputPedido.value = this.dataset.pedido;
                    inputProducto.value = this.dataset.producto;
                    tituloModal.textContent = `Calificar: ${this.dataset.nombre}`;
                    inputPuntuacion.value = 5;
                    inputComentario.value = '';
                    feedback.style.display = 'none';
                    pintarEstrellas(5);
                    modal.style.display = 'flex';
                });
            });
        } catch (err) {
            listaMisPedidos.innerHTML = '<p class="pedidos-vacio">Error al cargar tus pedidos.</p>';
        }
    }
    // Selección de estrellas
    starBtns.forEach(btn => {
        btn.addEventListener('click', function () {
            const val = parseInt(this.dataset.value, 10);
            inputPuntuacion.value = val;
            pintarEstrellas(val);
        });
    });
    btnCerrarModal.addEventListener('click', () => {
        modal.style.display = 'none';
    });
    modal.addEventListener('click', (e) => {
        if (e.target === modal) modal.style.display = 'none';
    });
    formResena.addEventListener('submit', async function (e) {
        e.preventDefault();
        btnEnviar.disabled = true;
        btnEnviar.textContent = 'Enviando...';
        feedback.style.display = 'none';
        try {
            const formData = new FormData(formResena);
            const res = await fetch('../controllers/resenas-controller.php?action=guardar_resena', {
                method: 'POST',
                body: formData
            });
            const json = await res.json();
            feedback.textContent = json.message;
            feedback.className = 'resena-feedback ' + (json.status === 'success' ? 'success' : 'error');
            feedback.style.display = 'block';
            if (json.status === 'success') {
                setTimeout(() => {
                    modal.style.display = 'none';
                    cargarMisPedidos();
                }, 900);
            }
        } catch (err) {
            feedback.textContent = 'Error de conexión al guardar tu reseña.';
            feedback.className = 'resena-feedback error';
            feedback.style.display = 'block';
        } finally {
            btnEnviar.disabled = false;
            btnEnviar.textContent = 'Enviar Calificación';
        }
    });

    async function cargarWishlist() {
    if (!listaWishlist) return;
    listaWishlist.innerHTML = '<p class="pedidos-vacio">Cargando tu wishlist...</p>';

    try {
        const res = await fetch('../controllers/wishlist-controller.php?action=listar');
        const json = await res.json();

        if (json.status !== 'success') {
            listaWishlist.innerHTML = `<p class="pedidos-vacio">${escapeHtml(json.message || 'No se pudo cargar tu wishlist.')}</p>`;
            return;
        }

        wishlistCargada = true;
        const items = json.data || [];

        if (!items.length) {
            listaWishlist.innerHTML = `
                <div class="pedidos-vacio">
                    <p>Aún no tienes prendas en tu wishlist.</p>
                    <a href="catalogo.php" class="btn-primary" style="display:inline-block;margin-top:12px;text-decoration:none;">Explorar Catálogo</a>
                </div>
            `;
            return;
        }

        listaWishlist.innerHTML = items.map(item => {
            const img = item.foto_pro ? `../public/uploads/productos/${escapeHtml(item.foto_pro)}` : '../public/uploads/default.jpg';
            const precioHtml = item.tiene_descuento
                ? `<span class="wishlist-price-original">Bs ${Number(item.precio_original).toFixed(2)}</span>
                   <span class="wishlist-price-final">Bs ${Number(item.precio_final).toFixed(2)}</span>`
                : `<span class="wishlist-price-normal">Bs ${Number(item.precio_original).toFixed(2)}</span>`;

            return `
                <article class="wishlist-card" data-id="${item.id_producto}">
                    <a href="detalles.php?id_producto=${item.id_producto}" class="wishlist-img-wrap">
                        <img src="${img}" alt="${escapeHtml(item.nombre)}">
                        ${item.tiene_descuento ? `<span class="wishlist-badge">-${parseInt(item.porcentaje, 10)}%</span>` : ''}
                    </a>
                    <div class="wishlist-info">
                        <span class="wishlist-cat">${escapeHtml(item.categoria || '')}</span>
                        <h4>${escapeHtml(item.nombre)}</h4>
                        <div class="wishlist-prices">${precioHtml}</div>
                        <div class="wishlist-actions">
                            <a href="detalles.php?id_producto=${item.id_producto}" class="btn-primary btn-wishlist-ver">Ver prenda</a>
                            <button type="button" class="btn-cancel btn-wishlist-quitar" data-id="${item.id_producto}">Quitar</button>
                        </div>
                    </div>
                </article>
            `;
        }).join('');

        listaWishlist.querySelectorAll('.btn-wishlist-quitar').forEach(btn => {
            btn.addEventListener('click', async () => {
                const fd = new FormData();
                fd.append('action', 'toggle');
                fd.append('id_producto', btn.dataset.id);
                const r = await fetch('../controllers/wishlist-controller.php', { method: 'POST', body: fd });
                const j = await r.json();
                if (j.status === 'success') {
                    wishlistCargada = false;
                    cargarWishlist();
                }
            });
        });
    } catch (error) {
        listaWishlist.innerHTML = '<p class="pedidos-vacio">Error de conexión al cargar tu wishlist.</p>';
    }
}
});