<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Producto"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Categoria"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ProductoDAO"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.CategoriaDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Catálogo de Productos</title>
        <link rel="stylesheet" href="styles/catalogo.css">

    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Catálogo de Productos</h1>

                <%-- Req. 2.2: filtros por nombre, categoría y precio --%>
                <form action="catalogo.jsp" method="GET" class="filters-bar">
                    <div class="form-group">
                        <label for="nombre">Buscar por nombre</label>
                        <input type="text" id="nombre" name="nombre" class="form-control"
                               placeholder="Nombre del producto"
                               value="<%= request.getParameter("nombre") != null ? request.getParameter("nombre") : ""%>">
                    </div>
                    <div class="form-group">
                        <label for="categoria">Categoría</label>
                        <select id="categoria" name="categoria" class="form-control">
                            <option value="">Todas</option>
                            <%
                                CategoriaDAO catDAO = new CategoriaDAO();
                                List<Categoria> categorias = catDAO.listarTodas();
                                String selCat = request.getParameter("categoria");
                                for (Categoria cat : categorias) {
                                    String sel = String.valueOf(cat.getIdCategoria()).equals(selCat) ? "selected" : "";
                            %>
                            <option value="<%= cat.getIdCategoria()%>" <%= sel%>><%= cat.getNombre()%></option>
                            <%  }%>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="precio">Precio máximo ($)</label>
                        <input type="number" id="precio" name="precio" class="form-control"
                               placeholder="Ej. 500" min="0" step="0.01" style="width:130px;"
                               value="<%= request.getParameter("precio") != null ? request.getParameter("precio") : ""%>">
                    </div>
                    <button type="submit" class="btn btn-primary"> Filtrar</button>
                    <a href="catalogo.jsp" class="btn btn-outline"> Limpiar</a>
                </form>

                <%
                    ProductoDAO dao = new ProductoDAO();
                    List<Producto> productos;
                    String paramNombre = request.getParameter("nombre");
                    String paramPrecio = request.getParameter("precio");
                    String paramCat = request.getParameter("categoria");

                    if ((paramNombre != null && !paramNombre.trim().isEmpty())
                            || (paramPrecio != null && !paramPrecio.trim().isEmpty())
                            || (paramCat != null && !paramCat.trim().isEmpty())) {
                        productos = dao.buscarPorFiltros(paramNombre, paramPrecio, paramCat);
                    } else {
                        productos = dao.listarTodos();
                    }
                %>

                <% if (productos.isEmpty()) { %>
                <div class="alert alert-warning">No se encontraron productos con esos criterios.</div>
                <% } else { %>
                <div class="products-grid">
                    <% for (Producto p : productos) {%>
                    <div class="product-card">
                        <a href="detalles.jsp?id=<%= p.getIdProducto()%>">
                            <img src="<%= p.getUrlImagen() != null ? p.getUrlImagen() : "https://via.placeholder.com/300x200?text=Cbras+"%>"
                                 alt="<%= p.getNombre()%>"
                                 onerror="this.src='https://via.placeholder.com/300x200?text=Sin+imagen'">
                        </a>
                        <div class="product-card-body">
                            <div class="product-card-name"><%= p.getNombre()%></div>
                            <div class="product-card-cat"> <%= p.getNombreCategoria()%></div>
                            <div class="product-card-price">$<%= String.format("%.2f", p.getPrecio())%></div>
                            <div class="product-card-stock <%= p.getStock() > 0 ? "disponible" : "agotado"%>">
                                <%= p.getStock() > 0 ? " En stock (" + p.getStock() + ")" : " Agotado"%>
                            </div>
                        </div>
                        <div class="product-card-actions">
                            <a href="detalles.jsp?id=<%= p.getIdProducto()%>" class="btn btn-outline" style="flex:1; text-align:center; font-size:0.8rem;">Ver detalles</a>
                            <% if (p.getStock() > 0) {%>
                            <button class="btn btn-primary" style="font-size:0.8rem;" 
                                    onclick="agregarAlCarrito(<%= p.getIdProducto()%>, this)">
                                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24"
                                     fill="none" stroke="currentColor" stroke-width="2"
                                     stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/>
                                <path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>
                                </svg></button>

                            <% } %>

                        </div>
                    </div>
                    <% } %>
                </div>
                <% }%>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>

        <script>
            var BASE_URL = window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/') + 1);
            const agregarAlCarrito = async (idProducto, btn) => {
                try {
                    btn.disabled = true;
                    btn.textContent = '';
                    const params = new URLSearchParams();
                    params.append('accion', 'agregar');
                    params.append('idProducto', idProducto);
                    params.append('cantidad', 1);

                    const res = await fetch('Carrito', {method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: params.toString()});
                    const data = await res.json();

                    if (data.exito) {
                        btn.textContent = '';
                        setTimeout(() => {
                            btn.textContent = '';
                            btn.disabled = false;
                        }, 1500);
                        actualizarBadgeCarrito();
                    } else if (res.status === 401) {
                        window.location.href = 'login.jsp?error=sesion_requerida';
                    } else {
                        btn.textContent = '';
                        setTimeout(() => {
                            btn.textContent = '';
                            btn.disabled = false;
                        }, 1500);
                    }
                } catch (err) {
                    btn.textContent = '';
                    btn.disabled = false;
                    console.error('Error al agregar al carrito:', err);
                }
            };

            const actualizarBadgeCarrito = async () => {
                try {
                    const res = await fetch('Carrito');
                    if (!res.ok)
                        return;
                    const items = await res.json();
                    const total = items.reduce((acc, it) => acc + it.cantidad, 0);
                    const badge = document.getElementById('carritoCount');
                    if (badge) {
                        badge.textContent = total;
                        badge.style.display = total > 0 ? 'inline' : 'none';
                    }
                } catch {
                }
            };
        </script>
    </body>
</html>
