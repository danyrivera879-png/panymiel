<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Dashboard Admin - Pan y Miel</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f5f6fa; }

        .admin-navbar {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px 0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .nav-content {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .nav-brand {
            color: white;
            font-size: 1.5rem;
            font-weight: 700;
        }
        .nav-user {
            color: white;
            display: flex;
            align-items: center;
            gap: 15px;
        }
        .btn-logout {
            background: rgba(255,255,255,0.2);
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            text-decoration: none;
            transition: all 0.3s;
        }
        .btn-logout:hover {
            background: rgba(255,255,255,0.3);
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 30px 20px;
        }

        .welcome-card {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        .welcome-card h1 {
            color: #333;
            margin-bottom: 10px;
        }
        .welcome-card p {
            color: #666;
            font-size: 1.1rem;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 15px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            text-align: center;
            transition: transform 0.3s;
        }
        .stat-card:hover {
            transform: translateY(-5px);
        }
        .stat-icon {
            font-size: 3rem;
            margin-bottom: 15px;
        }
        .stat-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: #333;
        }
        .stat-label {
            color: #666;
            font-size: 1rem;
            margin-top: 5px;
        }

        .actions-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
        }
        .action-card {
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
        }
        .action-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        .action-icon {
            font-size: 4rem;
            margin-bottom: 20px;
        }
        .action-card h3 {
            color: #333;
            margin-bottom: 10px;
            font-size: 1.3rem;
        }
        .action-card p {
            color: #666;
            font-size: 0.95rem;
        }
        .action-card a {
            display: block;
            margin-top: 20px;
            padding: 12px 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            transition: all 0.3s;
        }
        .action-card a:hover {
            transform: scale(1.05);
        }
    </style>
</head>
<body>

<nav class="admin-navbar">
    <div class="nav-content">
        <div class="nav-brand">
            <i class="fas fa-bread-slice"></i> Pan y Miel - Admin
        </div>
        <div class="nav-user">
            <span><i class="fas fa-user-shield"></i> ${admin.nombre} ${admin.apellido}</span>
            <a href="${pageContext.request.contextPath}/auth/logout" class="btn-logout">
                <i class="fas fa-sign-out-alt"></i> Salir
            </a>
        </div>
    </div>
</nav>

<div class="container">

    <!-- Bienvenida -->
    <div class="welcome-card">
        <h1>👋 ¡Bienvenido, ${admin.nombre}!</h1>
        <p>Panel de administración - Gestiona tu panadería desde aquí</p>
    </div>

    <!-- Estadísticas Rápidas -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon" style="color: #ffc107;">
                <i class="fas fa-box"></i>
            </div>
            <div class="stat-value">${totalProductos}</div>
            <div class="stat-label">Total Productos</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #17a2b8;">
                <i class="fas fa-shopping-cart"></i>
            </div>
            <div class="stat-value">${totalPedidos}</div>
            <div class="stat-label">Pedidos Totales</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #dc3545;">
                <i class="fas fa-clock"></i>
            </div>
            <div class="stat-value">${pedidosPendientes}</div>
            <div class="stat-label">Pedidos Pendientes</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #28a745;">
                <i class="fas fa-dollar-sign"></i>
            </div>
            <div class="stat-value">${totalVentas}</div>
            <div class="stat-label">Ventas Realizadas</div>
        </div>
    </div>

    <!-- Acciones Rápidas -->
    <h2 style="margin-bottom: 25px; color: #333;">🚀 Acciones Rápidas</h2>
    <div class="actions-grid">

        <div class="action-card">
            <div class="action-icon" style="color: #ffc107;">
                <i class="fas fa-boxes"></i>
            </div>
            <h3>Gestionar Productos</h3>
            <p>Crear, editar o eliminar productos del catálogo</p>
            <a href="${pageContext.request.contextPath}/admin/productos">
                <i class="fas fa-arrow-right"></i> Ir a Productos
            </a>
        </div>

        <div class="action-card">
            <div class="action-icon" style="color: #f5576c;">
                <i class="fas fa-clipboard-list"></i>
            </div>
            <h3>Gestionar Pedidos</h3>
            <p>Ver y actualizar el estado de los pedidos</p>
            <a href="${pageContext.request.contextPath}/admin/pedidos">
                <i class="fas fa-arrow-right"></i> Ir a Pedidos
            </a>
        </div>

        <div class="action-card">
            <div class="action-icon" style="color: #667eea;">
                <i class="fas fa-chart-line"></i>
            </div>
            <h3>Ver Métricas</h3>
            <p>Analiza las ventas y el rendimiento del negocio</p>
            <a href="${pageContext.request.contextPath}/admin/metricas">
                <i class="fas fa-arrow-right"></i> Ver Dashboard
            </a>
        </div>

    </div>

</div>

</body>
</html>