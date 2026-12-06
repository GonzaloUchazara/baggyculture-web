document.addEventListener('DOMContentLoaded', () => {
    const promoModal = document.getElementById('promoModal');
    const btnOpenPromoModal = document.getElementById('btnOpenPromoModal');
    const btnClosePromoModal = document.getElementById('btnClosePromoModal');
    const btnCancelPromoModal = document.getElementById('btnCancelPromoModal');

    const promoForm = document.getElementById('promoForm');
    const promoId = document.getElementById('promoId');
    const promoCategoria = document.getElementById('promoCategoria');
    const promoTitulo = document.getElementById('promoTitulo');
    const promoPorcentaje = document.getElementById('promoPorcentaje');
    const promoInicio = document.getElementById('promoInicio');
    const promoFin = document.getElementById('promoFin');
    const promoEstado = document.getElementById('promoEstado');
    const btnSavePromo = document.getElementById('btnSavePromo');
    const btnCancelEditPromo = document.getElementById('btnCancelEditPromo');
    const promoFeedback = document.getElementById('promoFeedback');
    const promosTableBody = document.getElementById('promosTableBody');

    const PROMOS_API_URL = '../../controllers/promociones-controller.php';
    const CATEGORIES_API_URL = '../../controllers/categorias-controller.php';

    let promocionesData = [];

    function escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text ?? '';
        return div.innerHTML;
    }

    function mostrarFeedback(mensaje, tipo = '') {
        if (!promoFeedback) return;
        promoFeedback.textContent = mensaje;
        promoFeedback.classList.remove('is-success', 'is-error');
        if (tipo === 'success') promoFeedback.classList.add('is-success');
        if (tipo === 'error') promoFeedback.classList.add('is-error');
    }

    function formatoInputDatetime(fechaMysql) {
        if (!fechaMysql) return '';
        return fechaMysql.replace(' ', 'T').slice(0, 16);
    }

    function formatoLegible(fechaMysql) {
        if (!fechaMysql) return '-';
        return fechaMysql.slice(0, 16).replace('T', ' ');
    }

    function resetearFormulario() {
        if (!promoForm) return;
        promoForm.reset();
        promoId.value = '';
        promoEstado.value = 'activo';
        btnSavePromo.innerHTML = '<i class="fa-solid fa-plus"></i> Guardar Promoción';
        if (btnCancelEditPromo) btnCancelEditPromo.style.display = 'none';
    }

    async function cargarCategoriasPromos() {
        if (!promoCategoria) return;
        try {
            const res = await fetch(`${CATEGORIES_API_URL}?action=listar_activas`);
            const result = await res.json();
            const valorActual = promoCategoria.value;
            promoCategoria.innerHTML = '<option value="">Selecciona una categoría</option>';

            if (result.status === 'success' && Array.isArray(result.data)) {
                result.data.forEach(cat => {
                    const opt = document.createElement('option');
                    opt.value = cat.id_categoria;
                    opt.textContent = cat.nombre;
                    promoCategoria.appendChild(opt);
                });
                if (valorActual) promoCategoria.value = valorActual;
            }
        } catch (error) {
            console.error('Error al cargar categorías para promociones:', error);
        }
    }

    async function cargarPromociones() {
        if (!promosTableBody) return;
        try {
            const res = await fetch(`${PROMOS_API_URL}?action=listar`);
            const result = await res.json();

            if (result.status === 'success') {
                promocionesData = result.data || [];
                renderizarTablaPromociones();
            } else {
                promosTableBody.innerHTML = `<tr><td colspan="6" class="text-center py-4 text-danger">${escapeHtml(result.message)}</td></tr>`;
            }
        } catch (error) {
            console.error('Error al cargar promociones:', error);
            promosTableBody.innerHTML = `<tr><td colspan="6" class="text-center py-4 text-danger">Error al conectar con el servidor</td></tr>`;
        }
    }

    function renderizarTablaPromociones() {
        if (!promosTableBody) return;

        if (!promocionesData.length) {
            promosTableBody.innerHTML = `<tr><td colspan="6" class="text-center py-4">No hay promociones registradas</td></tr>`;
            return;
        }

        promosTableBody.innerHTML = '';

        promocionesData.forEach(promo => {
            const tr = document.createElement('tr');
            const badgeClass = promo.estado === 'activo' ? 'badge badge-activo' : 'badge badge-inactivo';
            const toggleIconClass = promo.estado === 'activo' ? 'fa-toggle-on toggle-active' : 'fa-toggle-off toggle-inactive';
            const toggleTooltip = promo.estado === 'activo' ? 'Desactivar promoción' : 'Activar promoción';

            tr.innerHTML = `
                <td><strong>${escapeHtml(promo.titulo)}</strong></td>
                <td>${escapeHtml(promo.categoria_nombre)}</td>
                <td><strong>-${Number(promo.porcentaje)}%</strong></td>
                <td class="promo-dates">
                    <div>Inicio: ${escapeHtml(formatoLegible(promo.fecha_inicio))}</div>
                    <div>Fin: ${escapeHtml(formatoLegible(promo.fecha_fin))}</div>
                </td>
                <td><span class="${badgeClass}">${escapeHtml(promo.estado)}</span></td>
                <td class="text-center">
                    <div class="action-buttons">
                        <button type="button" class="btn-icon btn-edit-promo" data-id="${promo.id_promocion}" title="Editar promoción">
                            <i class="fa-solid fa-pen"></i>
                        </button>
                        <button type="button" class="btn-icon btn-toggle-promo" data-id="${promo.id_promocion}" data-estado="${escapeHtml(promo.estado)}" title="${toggleTooltip}">
                            <i class="fa-solid ${toggleIconClass}"></i>
                        </button>
                    </div>
                </td>
            `;

            promosTableBody.appendChild(tr);
        });

        asignarEventosTabla();
    }

    function asignarEventosTabla() {
        document.querySelectorAll('.btn-edit-promo').forEach(btn => {
            btn.onclick = () => {
                const promo = promocionesData.find(p => String(p.id_promocion) === String(btn.dataset.id));
                if (!promo) return;

                promoId.value = promo.id_promocion;
                promoCategoria.value = String(promo.id_categoria);
                promoTitulo.value = promo.titulo;
                promoPorcentaje.value = promo.porcentaje;
                promoInicio.value = formatoInputDatetime(promo.fecha_inicio);
                promoFin.value = formatoInputDatetime(promo.fecha_fin);
                promoEstado.value = promo.estado;

                btnSavePromo.innerHTML = '<i class="fa-solid fa-floppy-disk"></i> Actualizar Promoción';
                if (btnCancelEditPromo) btnCancelEditPromo.style.display = 'inline-flex';
                mostrarFeedback(`Editando: ${promo.titulo}`);
                promoTitulo.focus();
            };
        });

        document.querySelectorAll('.btn-toggle-promo').forEach(btn => {
            btn.onclick = async () => {
                const formData = new FormData();
                formData.append('action', 'toggle_estado');
                formData.append('id_promocion', btn.dataset.id);
                formData.append('estado', btn.dataset.estado);

                try {
                    const res = await fetch(PROMOS_API_URL, { method: 'POST', body: formData });
                    const result = await res.json();
                    if (result.status === 'success') {
                        mostrarFeedback(result.message, 'success');
                        await cargarPromociones();
                    } else {
                        mostrarFeedback(result.message || 'No se pudo cambiar el estado', 'error');
                    }
                } catch (error) {
                    console.error('Error al cambiar estado de promoción:', error);
                    mostrarFeedback('Error de conexión con el servidor.', 'error');
                }
            };
        });
    }

    if (promoForm) {
        promoForm.onsubmit = async (e) => {
            e.preventDefault();
            const formData = new FormData(promoForm);
            formData.append('action', 'guardar');

            try {
                const res = await fetch(PROMOS_API_URL, { method: 'POST', body: formData });
                const result = await res.json();

                if (result.status === 'success') {
                    mostrarFeedback(result.message, 'success');
                    resetearFormulario();
                    await cargarPromociones();
                } else {
                    mostrarFeedback(result.message || 'No se pudo guardar la promoción', 'error');
                }
            } catch (error) {
                console.error('Error al guardar promoción:', error);
                mostrarFeedback('Error de conexión con el servidor.', 'error');
            }
        };
    }

    function abrirModalPromos() {
        mostrarFeedback('');
        resetearFormulario();
        cargarCategoriasPromos();
        cargarPromociones();
        if (promoModal) promoModal.classList.add('open');
    }

    function cerrarModalPromos() {
        if (promoModal) promoModal.classList.remove('open');
    }

    if (btnOpenPromoModal) btnOpenPromoModal.onclick = abrirModalPromos;
    if (btnClosePromoModal) btnClosePromoModal.onclick = cerrarModalPromos;
    if (btnCancelPromoModal) btnCancelPromoModal.onclick = cerrarModalPromos;
    if (btnCancelEditPromo) btnCancelEditPromo.onclick = () => {
        resetearFormulario();
        mostrarFeedback('');
    };
});
