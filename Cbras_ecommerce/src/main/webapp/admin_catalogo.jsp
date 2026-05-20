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
        <title>Cbras+ | Administrar Catálogo</title>
        <link rel="stylesheet" href="styles/global.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <div class="title-row">
                    <h1 class="page-title">Administrar Catálogo</h1>
                    <a href="registrar_producto.jsp" class="btn btn-primary">+ Nuevo producto</a>
                </div>

                <% String msg = request.getParameter("mensaje"); %>
                <% if ("exito".equals(msg)) { %><div class="alert alert-success">Producto agregado correctamente.</div><% } %>
                <% if ("actualizado".equals(msg)) { %><div class="alert alert-success">Producto actualizado.</div><% } %>
                <% if ("eliminado".equals(msg)) { %><div class="alert alert-success">Producto eliminado.</div><% } %>
                <% if (request.getParameter("error") != null) { %><div class="alert alert-danger">Error al procesar la operación.</div><% }%>

                <form action="admin_catalogo.jsp" method="GET"
                      style="display:flex;gap:.75rem;flex-wrap:wrap;margin-bottom:1.5rem;background:#fff;padding:1rem;border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,.06);">
                    <input type="text" name="nombre" class="form-control" style="max-width:220px;"
                           placeholder="Nombre del producto"
                           value="<%= request.getParameter("nombre") != null ? request.getParameter("nombre") : ""%>">
                    <select name="categoria" class="form-control" style="max-width:180px;">
                        <option value="">Todas las categorías</option>
                        <%
                            String selCat = request.getParameter("categoria");
                            for (Categoria c : new CategoriaDAO().listarTodas()) {
                                String sel = String.valueOf(c.getIdCategoria()).equals(selCat) ? "selected" : "";
                        %>
                        <option value="<%= c.getIdCategoria()%>" <%= sel%>><%= c.getNombre()%></option>
                        <% }%>
                    </select>
                    <input type="number" name="precio" class="form-control" style="max-width:140px;"
                           placeholder="Precio máx." min="0" step="0.01"
                           value="<%= request.getParameter("precio") != null ? request.getParameter("precio") : ""%>">
                    <button type="submit" class="btn btn-primary">Filtrar</button>
                    <a href="admin_catalogo.jsp" class="btn btn-outline">Limpiar</a>
                </form>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Imagen</th>
                            <th>Nombre</th>
                            <th>Categoría</th>
                            <th>Precio</th>
                            <th>Stock</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            ProductoDAO dao = new ProductoDAO();
                            String pNombre = request.getParameter("nombre");
                            String pPrecio = request.getParameter("precio");
                            String pCat = request.getParameter("categoria");
                            List<Producto> lista;
                            if ((pNombre != null && !pNombre.trim().isEmpty()) || (pPrecio != null && !pPrecio.trim().isEmpty()) || (pCat != null && !pCat.trim().isEmpty())) {
                                lista = dao.buscarPorFiltros(pNombre, pPrecio, pCat);
                            } else {
                                lista = dao.listarTodos();
                            }

                            if (lista.isEmpty()) {
                        %>
                        <tr><td colspan="6" style="text-align:center;color:#9ca3af;">No se encontraron productos.</td></tr>
                        <%  } else {
                            for (Producto p : lista) {%>
                        <tr>
                            <td>
                                <img src="<%= p.getUrlImagen() != null ? p.getUrlImagen() : "https://via.placeholder.com/50"%>"
                                     alt="<%= p.getNombre()%>"
                                     style="width:50px;height:50px;object-fit:cover;border-radius:4px;"
                                     onerror="this.src='https://via.placeholder.com/50'">
                            </td>
                            <td><strong><%= p.getNombre()%></strong></td>
                            <td><span class="badge badge-secondary"><%= p.getNombreCategoria()%></span></td>
                            <td style="color:#000000;font-weight:600;">$<%= String.format("%.2f", p.getPrecio())%></td>
                            <td>
                                <span class="badge <%= p.getStock() > 0 ? "badge-success" : "badge-danger"%>">
                                    <%= p.getStock()%> uds.
                                </span>
                            </td>
                            <td>
                                <div class="action-buttons">
                                    <a href="actualizar_producto.jsp?id=<%= p.getIdProducto()%>" class="btn-green">Editar</a>
                                    <form action="Producto" method="POST" style="display:inline;">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="idProducto" value="<%= p.getIdProducto()%>">
                                        <button type="submit" class="btn-delete"
                                                onclick="return confirm('¿Eliminar <%= p.getNombre()%>?')">Eliminar</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%  }
                            }%>
                    </tbody>
                </table>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
    </body>
</html>
