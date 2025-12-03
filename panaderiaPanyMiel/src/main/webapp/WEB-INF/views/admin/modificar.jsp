<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gestión de Productos - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .admin-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px 0;
            color: white;
            margin-bottom: 30px;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        .stat-card i {
            font-size: 2.5rem;
            color: #ffc107;
            margin-bottom: 10px;
        }
        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: #333;
        }
        .stat-label {
            color: #666;
            font-size: 0.9rem;
        }
        .product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
        }
        .product-card {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            transition: transform 0.3s;
        }
        .product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        .product-img {
            width: 100%;
            height: 200px;
            object-fit: cover;
        }
        .product-info {
            padding: 15px;
        }
        .product-title {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 8px;
            color: #333;
        }
        .product-price {
            font-size: 1.5rem;
            color: #ffc107;
            font-weight: 700;
            margin-bottom: 10px;
        }
        .product-meta {
            display: flex;
            justify-content: space-between;
            margin-bottom: 15px;
            font-size: 0.9rem;
            color: #666;
        }
        .badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        .badge-success { background: #d4edda; color: #155724; }
        .badge-warning { background: #fff3cd; color: #856404; }
        .badge-danger { background: #f8d7da; color: #721c24; }
        .btn-group {
            display: flex;
            gap: 8px;
        }
        .btn-icon {
            flex: 1;
            padding: 10px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.9rem;
            transition: all 0.3s;
        }
        .btn-edit { background: #17a2b8; color: white; }
        .btn-edit:hover { background: #138496; }
        .btn-delete { background: #dc3545; color: white; }
        .btn-delete:hover { background: #c82333; }
        .search-bar {
            margin-bottom: 25px;
            display: flex;
            gap: 10px;
        }
        .search-bar input, .search-bar select {
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 15px;
        }
        .search-bar input {
            flex: 1;
        }
    </style>
</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-boxes"></i> Gestión de Productos</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Administra tu inventario de forma rápida y sencilla</p>
    </div>
</div>

<div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px 50px;">

    <!-- Estadísticas -->
    <div class="stats-grid">
        <div class="stat-card">
            <i class="fas fa-box"></i>
            <div class="stat-value" id="totalProductos">0</div>
            <div class="stat-label">Total Productos</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-check-circle"></i>
            <div class="stat-value" id="disponibles">0</div>
            <div class="stat-label">Disponibles</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-exclamation-triangle"></i>
            <div class="stat-value" id="agotados">0</div>
            <div class="stat-label">Agotados</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-dollar-sign"></i>
            <div class="stat-value" id="valorTotal">S/ 0</div>
            <div class="stat-label">Valor Inventario</div>
        </div>
    </div>

    <!-- Botón para crear producto -->
    <div style="text-align: right; margin-bottom: 20px;">
        <button onclick="mostrarFormularioCrear()" style="padding: 12px 30px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; border: none; border-radius: 25px; cursor: pointer; font-size: 16px; font-weight: 600;">
            <i class="fas fa-plus"></i> Crear Nuevo Producto
        </button>
    </div>

    <!-- Formulario de crear (oculto por defecto) -->
    <div id="formCrear" style="display: none; background: white; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); margin-bottom: 30px;">
        <h3 style="margin-bottom: 20px; color: #333;">➕ Crear Nuevo Producto</h3>
        <form action="${pageContext.request.contextPath}/admin/productos/crear" method="POST">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Nombre *</label>
                    <input type="text" name="nombre" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Categoría *</label>
                    <select name="idCategoria" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                        <c:forEach var="cat" items="${categorias}">
                            <option value="${cat.idCategoria}">${cat.nombre}</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Precio (S/) *</label>
                    <input type="number" step="0.01" name="precio" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Stock *</label>
                    <input type="number" name="stock" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                </div>
                <div style="grid-column: 1 / -1;">
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Descripción</label>
                    <textarea name="descripcion" rows="3" style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;"></textarea>
                </div>
                <div style="grid-column: 1 / -1;">
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Imagen del Producto *</label>
                    <div style="display: flex; gap: 10px; align-items: center;">
                        <input type="file" id="imagenFile" accept="image/*" onchange="previsualizarImagen()" style="flex: 1; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                        <span style="color: #666;">o</span>
                        <input type="text" id="imagenUrl" name="imagenUrl" placeholder="URL de imagen (opcional)" style="flex: 1; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                    </div>
                    <input type="hidden" id="imagenUrlFinal" name="imagenUrl">
                    <div id="previewContainer" style="margin-top: 10px; display: none;">
                        <img id="previewImg" src="" alt="Preview" style="max-width: 200px; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1);">
                    </div>
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Estado *</label>
                    <select name="estado" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                        <option value="DISPONIBLE">Disponible</option>
                        <option value="AGOTADO">Agotado</option>
                        <option value="INACTIVO">Inactivo</option>
                    </select>
                </div>
            </div>
            <div style="margin-top: 20px; display: flex; gap: 10px;">
                <button type="submit" style="flex: 1; padding: 12px; background: #28a745; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                    <i class="fas fa-save"></i> Guardar Producto
                </button>
                <button type="button" onclick="ocultarFormularioCrear()" style="padding: 12px 30px; background: #dc3545; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                    <i class="fas fa-times"></i> Cancelar
                </button>
            </div>
        </form>
    </div>

    <!-- Barra de búsqueda -->
    <div class="search-bar">
        <input type="text" id="searchInput" placeholder="🔍 Buscar producto...">
        <select id="filterCategoria">
            <option value="">Todas las categorías</option>
            <c:forEach var="cat" items="${categorias}">
                <option value="${cat.nombre}">${cat.nombre}</option>
            </c:forEach>
        </select>
        <select id="filterEstado">
            <option value="">Todos los estados</option>
            <option value="DISPONIBLE">Disponibles</option>
            <option value="AGOTADO">Agotados</option>
            <option value="INACTIVO">Inactivos</option>
        </select>
    </div>

    <!-- Grid de productos -->
    <div class="product-grid" id="productGrid">
        <c:forEach var="p" items="${productos}">
            <div class="product-card" data-categoria="${p.categoria.nombre}" data-estado="${p.estado}">
                <img src="${p.imagenUrl}" alt="${p.nombre}" class="product-img">
                <div class="product-info">
                    <div class="product-title">${p.nombre}</div>
                    <div class="product-price">S/ ${p.precio}</div>
                    <div class="product-meta">
                        <span><i class="fas fa-layer-group"></i> ${p.categoria.nombre}</span>
                        <span><i class="fas fa-boxes"></i> Stock: ${p.stock}</span>
                    </div>
                    <div style="margin-bottom: 15px;">
                        <c:choose>
                            <c:when test="${p.estado == 'DISPONIBLE'}">
                                <span class="badge badge-success">✓ Disponible</span>
                            </c:when>
                            <c:when test="${p.estado == 'AGOTADO'}">
                                <span class="badge badge-warning">⚠ Agotado</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-danger">✗ Inactivo</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="btn-group">
                        <button class="btn-icon btn-edit" onclick="editarProducto(${p.idProducto})">
                            <i class="fas fa-edit"></i> Editar
                        </button>
                        <button class="btn-icon btn-delete" onclick="eliminarProducto(${p.idProducto}, '${p.nombre}')">
                            <i class="fas fa-trash"></i>
                        </button>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<script>
// Previsualizar imagen
function previsualizarImagen() {
    const fileInput = document.getElementById('imagenFile');
    const urlInput = document.getElementById('imagenUrl');
    const preview = document.getElementById('previewImg');
    const previewContainer = document.getElementById('previewContainer');
    const hiddenInput = document.getElementById('imagenUrlFinal');

    if (fileInput.files && fileInput.files[0]) {
        const reader = new FileReader();
        reader.onload = function(e) {
            preview.src = e.target.result;
            previewContainer.style.display = 'block';
            hiddenInput.value = e.target.result; // Base64
        };
        reader.readAsDataURL(fileInput.files[0]);
    } else if (urlInput.value) {
        preview.src = urlInput.value;
        previewContainer.style.display = 'block';
        hiddenInput.value = urlInput.value;
    }
}

// Actualizar cuando cambien los inputs
document.addEventListener('DOMContentLoaded', function() {
    const urlInput = document.getElementById('imagenUrl');
    if (urlInput) {
        urlInput.addEventListener('input', previsualizarImagen);
    }
});

// Mostrar/ocultar formulario de crear
function mostrarFormularioCrear() {
    document.getElementById('formCrear').style.display = 'block';
}

function ocultarFormularioCrear() {
    document.getElementById('formCrear').style.display = 'none';
}

// Calcular estadísticas
document.addEventListener('DOMContentLoaded', function() {
    const productos = document.querySelectorAll('.product-card');
    let total = productos.length;
    let disponibles = 0;
    let agotados = 0;
    let valorTotal = 0;

    productos.forEach(card => {
        const estado = card.dataset.estado;
        const precio = parseFloat(card.querySelector('.product-price').textContent.replace('S/ ', ''));
        const stock = parseInt(card.querySelector('.product-meta span:last-child').textContent.match(/\d+/)[0]);

        if (estado === 'DISPONIBLE') disponibles++;
        if (estado === 'AGOTADO') agotados++;
        valorTotal += precio * stock;
    });

    document.getElementById('totalProductos').textContent = total;
    document.getElementById('disponibles').textContent = disponibles;
    document.getElementById('agotados').textContent = agotados;
    document.getElementById('valorTotal').textContent = 'S/ ' + valorTotal.toFixed(2);
});

// Filtros
const searchInput = document.getElementById('searchInput');
const filterCategoria = document.getElementById('filterCategoria');
const filterEstado = document.getElementById('filterEstado');

function aplicarFiltros() {
    const busqueda = searchInput.value.toLowerCase();
    const categoria = filterCategoria.value;
    const estado = filterEstado.value;

    document.querySelectorAll('.product-card').forEach(card => {
        const nombre = card.querySelector('.product-title').textContent.toLowerCase();
        const cardCategoria = card.dataset.categoria;
        const cardEstado = card.dataset.estado;

        const matchBusqueda = nombre.includes(busqueda);
        const matchCategoria = !categoria || cardCategoria === categoria;
        const matchEstado = !estado || cardEstado === estado;

        card.style.display = matchBusqueda && matchCategoria && matchEstado ? 'block' : 'none';
    });
}

searchInput.addEventListener('input', aplicarFiltros);
filterCategoria.addEventListener('change', aplicarFiltros);
filterEstado.addEventListener('change', aplicarFiltros);

function editarProducto(id) {
    window.location.href = '${pageContext.request.contextPath}/admin/productos/editar/' + id;
}

function eliminarProducto(id, nombre) {
    if (confirm('¿Eliminar "' + nombre + '"?')) {
        fetch('${pageContext.request.contextPath}/admin/productos/eliminar/' + id, {
            method: 'DELETE'
        }).then(r => r.ok ? location.reload() : alert('Error al eliminar'));
    }
}
</script>

</body>
</html>