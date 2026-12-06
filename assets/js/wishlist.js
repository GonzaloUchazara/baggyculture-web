document.addEventListener('DOMContentLoaded', () => {
    const wishlistButtons = document.querySelectorAll('.btn-wishlist');
    if (!wishlistButtons.length) return;

    const API_URL = '../controllers/wishlist-controller.php';

    async function marcarFavoritos() {
        try {
            const res = await fetch(`${API_URL}?action=ids`);
            const result = await res.json();

            if (result.status === 'success' && Array.isArray(result.data)) {
                const favoritos = new Set(result.data.map(Number));
                wishlistButtons.forEach(btn => {
                    const id = Number(btn.dataset.id);
                    btn.classList.toggle('active', favoritos.has(id));
                });
            }
        } catch (error) {
            // Si no hay sesión iniciada o falla la red, simplemente no marca corazones
        }
    }

    wishlistButtons.forEach(btn => {
        btn.addEventListener('click', async (e) => {
            e.preventDefault();
            e.stopPropagation();

            const idProducto = btn.dataset.id;
            if (!idProducto) return;

            const formData = new FormData();
            formData.append('action', 'toggle');
            formData.append('id_producto', idProducto);

            try {
                const res = await fetch(API_URL, {
                    method: 'POST',
                    body: formData
                });
                const result = await res.json();

                if (result.status === 'auth_required') {
                    alert('Debes iniciar sesión para guardar productos en tu wishlist.');
                    window.location.href = '../views/catalogo.php';
                    return;
                }

                if (result.status === 'success') {
                    btn.classList.toggle('active', result.action === 'added');
                } else {
                    alert(result.message || 'No se pudo actualizar tu wishlist.');
                }
            } catch (error) {
                console.error('Error al actualizar wishlist:', error);
            }
        });
    });

    marcarFavoritos();
});