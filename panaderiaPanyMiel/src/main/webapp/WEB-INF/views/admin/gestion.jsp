<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gestión de Pedidos - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .admin-header { background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); padding: 20px 0; color: white; }
        .filter-pills { display: flex; gap: 10px; margin: 20px 0; flex-wrap: wrap; }
        .pill { padding: 10px 20px; border-radius: 25px; border: 2px solid #ddd; background: white; cursor: pointer; transition: all 0.3s; }
        .pill.active { background: #ffc107; color: white; border-color: #ffc107; }
        .pill:hover { transform: translateY(-2px); }
        .pedidos-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(350px, 1fr)); gap: 20px; }
        .pedido-card { background: white; border-radius: 12px; padding: 20px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); transition: transform 0.3s; }
        .pedido-card:hover { transform: translateY(-5px); box-shadow: 0 5px 20px rgba(0,0,0,0.15); }
        .pedido-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; }
        .pedido-id { font-size: 1.2rem; font-weight: 700; color: #333; }
        .estado-badge { padding: 6px 14px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .estado-PENDIENTE { background: #fff3cd; color: #856404; }
        .estado-CONFIRMADO { background: #cce5ff; color: #004085; }
        .estado-EN_PREPARACION { background: #d1ecf1; color: #0c5460; }
        .estado-LISTO_RECOJO { background: #d4edda; color: #155724; }
        .estado-ENTREGADO { background: #28a745; color: white; }
        .estado-CANCELADO { background: #f8d7da; color: #721c24; }
        .pedido-info { font-size: 0.9rem; color: #666; margin-bottom: 10px; }
        .pedido-total { font-size: 1.4rem; color: #ffc107; font-weight: 700; margin: 10px 0; }
        .btn-action { padding: 8px 15px; border: none; border-radius: 6px; cursor: pointer; font-size: 0.85rem; margin: 3px; transition: all 0.3s; }
        .btn-ver { background: #17a2b8; color: white; }
        .btn-cambiar { background: #28a745; color: white; }
        .btn-cancelar { background: #dc3545; color: white; }
    </style>
</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-clipboard-list"></i> Gestión de Pedidos</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Administra y actualiza el estado de los pedidos</p>
    </div>
</div>

<div class="container" style="max-width: 1200px; margin: 0 auto; padding: 20px;">

    <!-- Filtros -->
    <div class="filter-pills">
        <button class="pill active" onclick="filtrar('TODOS')">
            Todos (<span id="count-todos">0</span>)
        </button>
        <button class="pill" onclick="filtrar('PENDIENTE')">
            Pendientes (<span id="count-pendiente">0</span>)
        </button>
        <button class="pill" onclick="filtrar('CONFIRMADO')">
            Confirmados (<span id="count-confirmado">0</span>)
        </button>
        <button class="pill" onclick="filtrar('EN_PREPARACION')">
            En Preparación (<span id="count-preparacion">0</span>)
        </button>
        <button class="pill" onclick="filtrar('LISTO_RECOJO')">
            Listos (<span id="count-listo">0</span>)
        </button>
        <button class="pill" onclick="filtrar('ENTREGADO')">
            Entregados (<span id="count-entregado">0</span>)
        </button>
    </div>

    <!-- Grid de pedidos -->
    <div class="pedidos-grid">
        <c:forEach var="pedido" items="${pedidos}">
            <div class="pedido-card" data-estado="${pedido.estado}">
                <div class="pedido-header">
                    <div class="pedido-id">#${pedido.idPedido}</div>
                    <span class="estado-badge estado-${pedido.estado}">
                        ${pedido.estado.toString().replace('_', ' ')}
                    </span>
                </div>

                <div class="pedido-info">
                    <i class="fas fa-user"></i> ${pedido.cliente.nombres} ${pedido.cliente.apellidos}
                </div>
                <div class="pedido-info">
                    <i class="fas fa-calendar"></i> <fmt:formatDate value="${pedido.fechaPedido}" pattern="dd/MM/yyyy HH:mm"/>
                </div>
                <div class="pedido-info">
                    <i class="fas fa-truck"></i> ${pedido.tipoEntrega == 'DELIVERY' ? 'Delivery' : 'Recojo en tienda'}
                </div>

                <div class="pedido-total">
                    Total: S/ <fmt:formatNumber value="${pedido.total}" pattern="#,##0.00"/>
                </div>

                <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-top: 15px;">
                    <button class="btn-action btn-ver" onclick="verDetalle(${pedido.idPedido})">
                        <i class="fas fa-eye"></i> Ver
                    </button>
                    <c:if test="${pedido.estado == 'PENDIENTE'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'CONFIRMADO')">
                            <i class="fas fa-check"></i> Confirmar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'CONFIRMADO'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'EN_PREPARACION')">
                            <i class="fas fa-clock"></i> Preparar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'EN_PREPARACION'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'LISTO_RECOJO')">
                            <i class="fas fa-check-circle"></i> Listo
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'LISTO_RECOJO'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'ENTREGADO')">
                            <i class="fas fa-box"></i> Entregar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado != 'ENTREGADO' && pedido.estado != 'CANCELADO'}">
                        <button class="btn-action btn-cancelar" onclick="cancelarPedido(${pedido.idPedido})">
                            <i class="fas fa-times"></i>
                        </button>
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<script>
// Calcular contadores
document.addEventListener('DOMContentLoaded', function() {
    const cards = document.querySelectorAll('.pedido-card');
    const estados = ['PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO'];

    document.getElementById('count-todos').textContent = cards.length;

    estados.forEach(estado => {
        const count = Array.from(cards).filter(c => c.dataset.estado === estado).length;
        const id = estado.toLowerCase().replace('_', '-');
        const el = document.getElementById('count-' + id);
        if (el) el.textContent = count;
    });
});

function filtrar(estado) {
    const cards = document.querySelectorAll('.pedido-card');
    const pills = document.querySelectorAll('.pill');

    pills.forEach(p => p.classList.remove('active'));
    event.target.closest('.pill').classList.add('active');

    cards.forEach(card => {
        card.style.display = estado === 'TODOS' || card.dataset.estado === estado ? 'block' : 'none';
    });
}

function verDetalle(id) {
    window.location.href = '${pageContext.request.contextPath}/admin/pedidos/detalle/' + id;
}

function cambiarEstado(id, nuevoEstado) {
    if (confirm('¿Cambiar estado del pedido?')) {
        fetch('${pageContext.request.contextPath}/admin/pedidos/cambiar-estado/' + id, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({estado: nuevoEstado})
        })
        .then(response => {
            if (response.ok) {
                location.reload();
            } else {
                alert('Error al cambiar estado');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error de conexión');
        });
    }
}

function cancelarPedido(id) {
    if (confirm('¿Cancelar este pedido? El stock será devuelto.')) {
        fetch('${pageContext.request.contextPath}/admin/pedidos/cancelar/' + id, {
            method: 'POST'
        })
        .then(response => {
            if (response.ok) {
                location.reload();
            } else {
                alert('Error al cancelar pedido');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error de conexión');
        });
    }
}
</script>

</body>
</html>