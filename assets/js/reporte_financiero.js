document.addEventListener('DOMContentLoaded', () => {
    const section = document.getElementById('reporteFinanciero');
    if (!section) return;

    const periodoSelect = document.getElementById('filtroPeriodoFinanciero');
    const btnImprimir = document.getElementById('btnImprimirReporte');
    const btnDescargar = document.getElementById('btnDescargarCSV');

    const elBruto = document.getElementById('finBruto');
    const elDescuentos = document.getElementById('finDescuentos');
    const elEnvio = document.getElementById('finEnvio');
    const elNeto = document.getElementById('finNeto');
    const elTicket = document.getElementById('finTicket');
    const elConversion = document.getElementById('finConversion');
    const elConversionSub = document.getElementById('finConversionSub');

    const tbodyPeriodos = document.getElementById('tbodyPeriodosFinancieros');
    const tbodyMetodos = document.getElementById('tbodyMetodosPago');

    const ctxIngresos = document.getElementById('chartIngresosPeriodo');
    const ctxMetodos = document.getElementById('chartMetodosPago');

    let chartIngresos = null;
    let chartMetodos = null;

    function formatoBs(valor) {
        return 'Bs. ' + Number(valor || 0).toLocaleString('es-BO', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    function escapeHtml(texto) {
        const div = document.createElement('div');
        div.textContent = texto ?? '';
        return div.innerHTML;
    }

    function renderizarGraficos(series, metodos) {
        if (typeof Chart === 'undefined') return;

        if (ctxIngresos) {
            if (chartIngresos) chartIngresos.destroy();
            chartIngresos = new Chart(ctxIngresos, {
                type: 'bar',
                data: {
                    labels: series.map(s => s.etiqueta_periodo),
                    datasets: [
                        {
                            label: 'Ingreso Neto (Bs.)',
                            data: series.map(s => s.ingreso_neto),
                            backgroundColor: 'rgba(16, 185, 129, 0.75)',
                            borderColor: '#10b981',
                            borderWidth: 1,
                            borderRadius: 6
                        },
                        {
                            label: 'Descuentos (Bs.)',
                            data: series.map(s => s.descuentos),
                            backgroundColor: 'rgba(245, 158, 11, 0.75)',
                            borderColor: '#f59e0b',
                            borderWidth: 1,
                            borderRadius: 6
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { labels: { color: '#d1d5db' } }
                    },
                    scales: {
                        x: { ticks: { color: '#9ca3af' }, grid: { color: '#242427' } },
                        y: { ticks: { color: '#9ca3af' }, grid: { color: '#242427' }, beginAtZero: true }
                    }
                }
            });
        }

        if (ctxMetodos) {
            if (chartMetodos) chartMetodos.destroy();
            const colores = ['#3b82f6', '#10b981', '#eab308', '#a855f7', '#ec4899'];
            chartMetodos = new Chart(ctxMetodos, {
                type: 'doughnut',
                data: {
                    labels: metodos.map(m => m.metodo_pago),
                    datasets: [{
                        data: metodos.map(m => m.total_ventas),
                        backgroundColor: metodos.map((_, i) => colores[i % colores.length]),
                        borderColor: '#161618',
                        borderWidth: 2
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: { color: '#d1d5db', padding: 14 }
                        }
                    }
                }
            });
        }
    }

    async function cargarReporte(periodo) {
        try {
            const res = await fetch(`../../apisdatos/reporte_financiero.php?periodo=${encodeURIComponent(periodo)}`);
            const json = await res.json();
            if (json.status !== 'success') {
                throw new Error(json.message || 'Error al cargar el reporte');
            }

            const { resumen, serie_periodos, metodos_pago } = json.data;

            if (elBruto) elBruto.textContent = formatoBs(resumen.ingresos_brutos);
            if (elDescuentos) elDescuentos.textContent = formatoBs(resumen.descuentos);
            if (elEnvio) elEnvio.textContent = formatoBs(resumen.costos_envio);
            if (elNeto) elNeto.textContent = formatoBs(resumen.ingreso_neto);
            if (elTicket) elTicket.textContent = formatoBs(resumen.ticket_promedio);
            if (elConversion) elConversion.textContent = `${Number(resumen.tasa_conversion || 0).toFixed(2)}%`;
            if (elConversionSub) {
                elConversionSub.textContent = `${resumen.pedidos_completados} compras / ${resumen.visitas} visitas`;
            }

            if (tbodyPeriodos) {
                if (!serie_periodos.length) {
                    tbodyPeriodos.innerHTML = '<tr><td colspan="6" class="empty-cell">Sin ventas confirmadas en este período</td></tr>';
                } else {
                    tbodyPeriodos.innerHTML = serie_periodos.map(f => `
                        <tr>
                            <td>${escapeHtml(f.etiqueta_periodo)}</td>
                            <td>${f.cantidad_pedidos}</td>
                            <td>${formatoBs(f.ingresos_brutos)}</td>
                            <td>${formatoBs(f.descuentos)}</td>
                            <td>${formatoBs(f.costos_envio)}</td>
                            <td><strong>${formatoBs(f.ingreso_neto)}</strong></td>
                        </tr>
                    `).join('');
                }
            }

            if (tbodyMetodos) {
                if (!metodos_pago.length) {
                    tbodyMetodos.innerHTML = '<tr><td colspan="3" class="empty-cell">Sin datos de métodos de pago en este período</td></tr>';
                } else {
                    tbodyMetodos.innerHTML = metodos_pago.map(m => `
                        <tr>
                            <td>${escapeHtml(m.metodo_pago)}</td>
                            <td>${m.cantidad_pedidos}</td>
                            <td><strong>${formatoBs(m.total_ventas)}</strong></td>
                        </tr>
                    `).join('');
                }
            }

            renderizarGraficos(serie_periodos, metodos_pago);
        } catch (err) {
            console.error('Error en reporte financiero:', err);
            if (tbodyPeriodos) {
                tbodyPeriodos.innerHTML = '<tr><td colspan="6" class="empty-cell">No se pudo cargar el reporte financiero</td></tr>';
            }
        }
    }

    if (periodoSelect) {
        periodoSelect.addEventListener('change', () => {
            cargarReporte(periodoSelect.value);
        });
    }

    if (btnImprimir) {
        btnImprimir.addEventListener('click', () => {
            window.print();
        });
    }

    if (btnDescargar) {
        btnDescargar.addEventListener('click', () => {
            const periodo = periodoSelect ? periodoSelect.value : 'mensual';
            window.location.href = `../../apisdatos/exportar_reporte_csv.php?periodo=${encodeURIComponent(periodo)}`;
        });
    }

    cargarReporte(periodoSelect ? periodoSelect.value : 'mensual');
});
