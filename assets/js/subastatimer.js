document.addEventListener('DOMContentLoaded', () => {
    const tabBtns = document.querySelectorAll('.filter-tabs .tab-btn[data-tab]');
    const cards = document.querySelectorAll('.card-lote-subasta[data-estado]');
    const emptyMsg = document.getElementById('sin-subastas-msg');

    const emptyTextByTab = {
        activas: 'No hay subastas activas por el momento.',
        proximas: 'No hay subastas próximas programadas.',
        finalizadas: 'No hay subastas finalizadas todavía.'
    };

    function filtrarTab(tab) {
        let visibles = 0;
        cards.forEach(card => {
            const coincide = card.getAttribute('data-estado') === tab;
            card.classList.toggle('tab-oculta', !coincide);
            if (coincide) visibles++;
        });

        if (emptyMsg) {
            emptyMsg.textContent = emptyTextByTab[tab] || emptyTextByTab.activas;
            emptyMsg.classList.toggle('tab-oculta', visibles > 0);
        }
    }

    tabBtns.forEach(btn => {
        btn.addEventListener('click', () => {
            tabBtns.forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            filtrarTab(btn.getAttribute('data-tab'));
        });
    });

    function actualizarContadores() {
        const barrasTiempo = document.querySelectorAll('.barra-tiempo-restante');
        const ahora = new Date().getTime();

        barrasTiempo.forEach(barra => {
            const fechaFinStr = barra.getAttribute('data-fin');
            const fechaInicioStr = barra.getAttribute('data-inicio');
            const fechaObjetivoStr = fechaFinStr || fechaInicioStr;
            if (!fechaObjetivoStr) return;

            const fechaObjetivo = new Date(fechaObjetivoStr.replace(' ', 'T')).getTime();
            const distancia = fechaObjetivo - ahora;
            const elementoReloj = barra.querySelector('.cronometro-tiempo');
            if (!elementoReloj) return;

            if (distancia <= 0) {
                if (fechaInicioStr) {
                    elementoReloj.innerHTML = '¡EN VIVO!';
                    elementoReloj.style.color = '#22c55e';
                } else {
                    elementoReloj.innerHTML = 'FINALIZADA';
                    elementoReloj.style.color = '#ff4d4d';
                }
                return;
            }

            const horas = Math.floor(distancia / (1000 * 60 * 60));
            const minutos = Math.floor((distancia % (1000 * 60 * 60)) / (1000 * 60));
            const segundos = Math.floor((distancia % (1000 * 60)) / 1000);

            const h = String(horas).padStart(2, '0');
            const m = String(minutos).padStart(2, '0');
            const s = String(segundos).padStart(2, '0');

            elementoReloj.innerHTML = `${h}h ${m}m ${s}s`;
        });
    }

    // Ejecutar inmediatamente al cargar y actualizar cada 1 segundo
    actualizarContadores();
    setInterval(actualizarContadores, 1000);
});
