<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Panel de Administración</title>
        <link rel="stylesheet" href="styles/admin.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Panel de Administración</h1>
                <p style="color:#6b7280; margin-bottom:2rem;">Gestiona todos los aspectos de la tienda Cbras+.</p>
                <div class="admin-grid">
                    <a href="admin_catalogo.jsp" class="admin-card">
                        <div class="icon"></div>
                        <h3>Catálogo</h3>
                        <p>Crear, editar y eliminar productos</p>
                    </a>
                    <a href="admin_categorias.jsp" class="admin-card">
                        <div class="icon"></div>
                        <h3>Categorías</h3>
                        <p>Gestionar categorías de productos</p>
                    </a>
                    <a href="pedidos.jsp" class="admin-card">
                        <div class="icon"></div>
                        <h3>Pedidos</h3>
                        <p>Ver y actualizar estado de pedidos</p>
                    </a>
                    <a href="admin_usuarios.jsp" class="admin-card">
                        <div class="icon"></div>
                        <h3>Usuarios</h3>
                        <p>Activar, desactivar y gestionar cuentas</p>
                    </a>
                    <a href="admin_resenas.jsp" class="admin-card">
                        <div class="icon"></div>
                        <h3>Reseñas</h3>
                        <p>Moderar y eliminar reseñas</p>
                    </a>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
    </body>
</html>
