<%@page import="com.mycompany.cbras_ecommerce.modelo.Producto"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ProductoDAO"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Tienda de Ropa</title>
        <link rel="stylesheet" href="styles/index.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">

                <div class="hero">
                    <h1>Nueva Temporada</h1>
                    <p>Hasta 40% de descuento en camisetas, camisas y calzado</p>
                    <a href="catalogo.jsp" class="btn-hero">Ver Cat&aacute;logo &rarr;</a>
                </div>

                <div class="categories-section">
                    <div class="section-header">
                        <h2>Explora Categor&iacute;as</h2>
                        <a href="catalogo.jsp">Ver todo &rarr;</a>
                    </div>
                    <div class="categories-grid">
                        <a href="catalogo.jsp?categoria=1" class="category-item">
                            <div class="circle">
                                <img src="https://www.svgrepo.com/show/482611/t-shirt-7.svg" alt="Camisetas">
                            </div>
                            <span>Camisetas</span>
                        </a>
                        <a href="catalogo.jsp?categoria=2" class="category-item">
                            <div class="circle">
                                <img src="https://th.bing.com/th/id/R.c8d204f6cd4346d9b17d03c0630aa154?rik=OIfALCOd1IniWg&pid=ImgRaw&r=0" alt="Camisas">
                            </div>
                            <span>Camisas</span>
                        </a>
                        <a href="catalogo.jsp?categoria=3" class="category-item">
                            <div class="circle">
                                <img src="https://cdn-icons-png.flaticon.com/512/81/81593.png" alt="Calzado">
                            </div>
                            <span>Calzado</span>
                        </a>
                        <a href="catalogo.jsp?categoria=4" class="category-item">
                            <div class="circle">
                                <img src="https://png.pngtree.com/png-vector/20221023/ourmid/pngtree-cloth-cloth-icon-warm-vector-png-image_34365348.png" alt="Calcetines">
                            </div>
                            <span>Calcetines</span>
                        </a>
                        <a href="catalogo.jsp?categoria=5" class="category-item">
                            <div class="circle">
                                <img src="https://th.bing.com/th/id/R.2a282fb6b433e77158469ae0f0ae4d89?rik=4luixOKftrsuoA&pid=ImgRaw&r=0" alt="Accesorios">
                            </div>
                            <span>Accesorios</span>
                        </a>
                    </div>
                </div>

                <div class="products-section">
                    <div class="section-header">
                        <h2>Productos Destacados</h2>
                        <a href="catalogo.jsp">Ver todos &rarr;</a>
                    </div>
                    <%
                        List<Producto> destacados = new ProductoDAO().listarTodos();
                        int max = Math.min(destacados.size(), 4);
                    %>
                    <div class="products-grid">
                        <% for (int i = 0; i < max; i++) {
                                Producto prod = destacados.get(i);%>
                        <div class="product-card">
                            <a href="detalles.jsp?id=<%= prod.getIdProducto()%>">
                                <img src="<%= prod.getUrlImagen() != null ? prod.getUrlImagen() : "https://via.placeholder.com/300x200"%>"
                                     alt="<%= prod.getNombre()%>"
                                     onerror="this.src='https://via.placeholder.com/300x200?text=Sin+imagen'">
                            </a>
                            <div class="product-card-body">
                                <div class="product-card-cat"><%= prod.getNombreCategoria()%></div>
                                <div class="product-card-name"><%= prod.getNombre()%></div>
                                <div class="product-card-price">$<%= String.format("%.2f", prod.getPrecio())%></div>
                                <div class="product-card-stock <%= prod.getStock() > 0 ? "disponible" : "agotado"%>">
                                    <%= prod.getStock() > 0 ? "En stock" : "Agotado"%>
                                </div>
                            </div>
                            <div class="product-card-actions">
                                <a href="detalles.jsp?id=<%= prod.getIdProducto()%>"
                                   class="btn btn-outline" style="flex:1; text-align:center; font-size:.8rem;">
                                    Ver detalles
                                </a>
                                <% if (prod.getStock() > 0) {%>
                                <button class="btn btn-primary" style="font-size:.8rem; padding:.5rem .75rem;"
                                        onclick="agregarRapido(<%= prod.getIdProducto()%>, this)"
                                        title="Agregar al carrito">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24"
                                         fill="none" stroke="currentColor" stroke-width="2"
                                         stroke-linecap="round" stroke-linejoin="round">
                                    <circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/>
                                    <path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>
                                    </svg>
                                </button>
                                <% } %>
                            </div>
                        </div>
                        <% }%>
                    </div>
                </div>

                <div class="dev-info">
                    Alberto Jim&eacute;nez Garc&iacute;a - 252595 &bull;
                    Joel Rub&eacute;n Borb&oacute;n Reyes - 203829 &bull;
                    David Duarte Esquer - 228615
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
        <script>
            const agregarRapido = async (idProducto, btn) => {
                btn.disabled = true;
                btn.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>';
                try {
                    const params = new URLSearchParams();
                    params.append('accion', 'agregar');
                    params.append('idProducto', idProducto);
                    params.append('cantidad', 1);
                    const res = await fetch('Carrito', {
                        method: 'POST',
                        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                        body: params.toString()
                    });
                    if (res.status === 401) {
                        window.location.href = 'login.jsp?error=sesion_requerida';
                        return;
                    }
                    const data = await res.json();
                    if (data.exito) {
                        btn.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>';
                        const badge = document.getElementById('carritoCount');
                        if (badge) {
                            badge.textContent = parseInt(badge.textContent || 0) + 1;
                            badge.style.display = 'flex';
                        }
                    } else {
                        btn.innerHTML = '!';
                    }
                    setTimeout(() => {
                        btn.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/></svg>';
                        btn.disabled = false;
                    }, 1500);
                } catch (e) {
                    btn.disabled = false;
                }
            };
        </script>
    </body>
</html>
