<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Producto"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Categoria"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ProductoDAO"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.CategoriaDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String idParam = request.getParameter("id");
    Producto p = null;
    if (idParam != null && !idParam.isEmpty()) {
        try {
            p = new ProductoDAO().obtenerPorId(Integer.parseInt(idParam));
        } catch (NumberFormatException e) {
        }
    }
    if (p == null) {
        response.sendRedirect("admin_catalogo.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Editar Producto</title>
        <link rel="stylesheet" href="styles/global.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <div class="title-row">
                    <h1 class="page-title">Editar Producto</h1>
                    <a href="admin_catalogo.jsp" class="btn btn-outline">← Volver</a>
                </div>
                <div style="display:grid; grid-template-columns:1fr 280px; gap:2rem;">
                    <div class="card">
                        <form action="Producto" method="POST">
                            <input type="hidden" name="accion" value="actualizar">
                            <input type="hidden" name="idProducto" value="<%= p.getIdProducto()%>">
                            <div class="form-group">
                                <label for="nombre">Nombre *</label>
                                <input type="text" id="nombre" name="nombre" class="form-control" required value="<%= p.getNombre()%>">
                            </div>
                            <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;">
                                <div class="form-group">
                                    <label for="precio">Precio ($) *</label>
                                    <input type="number" id="precio" name="precio" class="form-control" required min="0.01" step="0.01" value="<%= p.getPrecio()%>">
                                </div>
                                <div class="form-group">
                                    <label for="stock">Stock *</label>
                                    <input type="number" id="stock" name="stock" class="form-control" required min="0" value="<%= p.getStock()%>">
                                </div>
                            </div>
                            <div class="form-group">
                                <label for="idCategoria">Categoría</label>
                                <select id="idCategoria" name="idCategoria" class="form-control">
                                    <option value="">— Sin categoría —</option>
                                    <%
                                        List<Categoria> cats = new CategoriaDAO().listarTodas();
                                        for (Categoria c : cats) {
                                            String sel = c.getIdCategoria() == p.getIdCategoria() ? "selected" : "";
                                    %>
                                    <option value="<%= c.getIdCategoria()%>" <%= sel%>><%= c.getNombre()%></option>
                                    <% }%>
                                </select>
                            </div>
                            <div class="form-group">
                                <label for="urlImagen">URL de imagen</label>
                                <input type="url" id="urlImagen" name="urlImagen" class="form-control"
                                       value="<%= p.getUrlImagen() != null ? p.getUrlImagen() : ""%>"
                                       oninput="document.getElementById('prev').src=this.value">
                            </div>
                            <div class="form-group">
                                <label for="descripcion">Descripción *</label>
                                <textarea id="descripcion" name="descripcion" class="form-control" required rows="4"><%= p.getDescripcion() != null ? p.getDescripcion() : ""%></textarea>
                            </div>
                            <div style="display:flex;gap:.75rem;">
                                <button type="submit" class="btn btn-primary">Guardar cambios</button>
                                <a href="admin_catalogo.jsp" class="btn btn-outline">Cancelar</a>
                            </div>
                        </form>
                    </div>
                    <div class="card" style="background:#f9fafb;">
                        <h3 style="font-size:.95rem;color:#6b7280;margin-bottom:.75rem;">Vista previa</h3>
                        <img id="prev"
                             src="<%= p.getUrlImagen() != null ? p.getUrlImagen() : "https://via.placeholder.com/260?text=Sin+imagen"%>"
                             alt="preview" style="width:100%;border-radius:8px;max-height:200px;object-fit:cover;"
                             onerror="this.src='https://via.placeholder.com/260?text=Sin+imagen'">
                        <p style="margin-top:.75rem;font-weight:600;"><%= p.getNombre()%></p>
                        <p style="color:#000000;font-weight:700;">$<%= String.format("%.2f", p.getPrecio())%></p>
                    </div>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
    </body>
</html>
