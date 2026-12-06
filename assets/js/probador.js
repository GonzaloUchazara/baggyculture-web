document.addEventListener("DOMContentLoaded", () => {
    const productCards = document.querySelectorAll(".vton-card-item");
    const categorySelect = document.getElementById("vton-garment-category");
    const userPhotoInput = document.getElementById("vton-user-photo");
    const userPreview = document.getElementById("vton-user-preview");
    const uploadPlaceholder = document.getElementById("vton-upload-placeholder");
    const generateBtn = document.getElementById("vton-btn-generate");
    const loadingState = document.getElementById("vton-loading-state");
    const emptyState = document.getElementById("vton-empty-state");
    const errorBox = document.getElementById("vton-error-box");
    const resultWrap = document.getElementById("vton-result-wrap");
    const resultImage = document.getElementById("vton-result-image");
    const downloadLink = document.getElementById("vton-download-link");

    let selectedProductId = null;
    let selectedUserFile = null;
    let previewObjectUrl = null;

    productCards.forEach((card) => {
        card.addEventListener("click", () => {
            productCards.forEach((c) => c.classList.remove("selected"));
            card.classList.add("selected");
            selectedProductId = card.dataset.id;
            validateForm();
        });
    });

    if (categorySelect) {
        categorySelect.addEventListener("change", () => {
            validateForm();
        });
    }

    userPhotoInput.addEventListener("change", (e) => {
        const file = e.target.files?.[0] || null;
        selectedUserFile = file;

        if (previewObjectUrl) {
            URL.revokeObjectURL(previewObjectUrl);
            previewObjectUrl = null;
        }

        if (file) {
            previewObjectUrl = URL.createObjectURL(file);
            userPreview.src = previewObjectUrl;
            userPreview.classList.remove("hidden");
            uploadPlaceholder.classList.add("hidden");
        } else {
            userPreview.src = "";
            userPreview.classList.add("hidden");
            uploadPlaceholder.classList.remove("hidden");
        }

        validateForm();
    });

    function validateForm() {
        const hasCategory = Boolean(categorySelect && categorySelect.value);
        generateBtn.disabled = !(selectedProductId && selectedUserFile && hasCategory);
    }

    generateBtn.addEventListener("click", async () => {
        const selectedCategory = categorySelect?.value;

        if (!selectedProductId || !selectedUserFile || !selectedCategory) {
            return;
        }

        setLoading(true);

        try {
            const formData = new FormData();
            formData.append("id_producto", selectedProductId);
            formData.append("categoria", selectedCategory);
            formData.append("foto_usuario", selectedUserFile);

            const response = await fetch("../controllers/probador-controller.php?action=procesar", {
                method: "POST",
                body: formData
            });

            const rawText = await response.text();
            let data;
            try {
                data = JSON.parse(rawText);
            } catch {
                throw new Error("Respuesta inesperada del servidor.");
            }

            if (!response.ok || !data.success) {
                throw new Error(data.message || "Error al procesar la imagen.");
            }

            displayResult(data.image_url);
        } catch (error) {
            showError(error.message);
        } finally {
            setLoading(false);
            validateForm();
        }
    });

    function setLoading(isLoading) {
        generateBtn.disabled = isLoading;
        if (isLoading) {
            emptyState.classList.add("hidden");
            errorBox.classList.add("hidden");
            resultWrap.classList.add("hidden");
            loadingState.classList.remove("hidden");
        } else {
            loadingState.classList.add("hidden");
        }
    }

    function displayResult(url) {
        errorBox.classList.add("hidden");
        emptyState.classList.add("hidden");
        resultImage.src = url;
        downloadLink.href = url;
        resultWrap.classList.remove("hidden");
    }

    function showError(message) {
        resultWrap.classList.add("hidden");
        emptyState.classList.add("hidden");
        errorBox.textContent = message;
        errorBox.classList.remove("hidden");
    }
});
