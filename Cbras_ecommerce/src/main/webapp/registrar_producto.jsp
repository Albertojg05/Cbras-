<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Categoria"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.CategoriaDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Registrar Producto</title>
        <link rel="stylesheet" href="styles/global.css">
        <style>
            .preview-img {
                width:100%;
                max-height:220px;
                object-fit:cover;
                border-radius:8px;
                border:2px dashed #d1d5db;
                display:none;
                margin-top:.5rem;
            }
            .preview-img.show {
                display:block;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <div class="title-row">
                    <h1 class="page-title">Registrar Nuevo Producto</h1>
                    <a href="admin_catalogo.jsp" class="btn btn-outline">← Volver al catálogo</a>
                </div>

                <% if ("bd".equals(request.getParameter("error"))) { %>
                <div class="alert alert-danger"> Error al guardar en la base de datos. Intenta de nuevo.</div>
                <% } else if ("formato".equals(request.getParameter("error"))) { %>
                <div class="alert alert-danger"> Error de formato en los datos. Verifica precio y stock.</div>
                <% } %>

                <div style="display:grid; grid-template-columns:1fr 280px; gap:2rem;">
                    <div class="card">
                        <form action="Producto" method="POST">
                            <input type="hidden" name="accion" value="agregar">

                            <div class="form-group">
                                <label for="nombre">Nombre del producto *</label>
                                <input type="text" id="nombre" name="nombre" class="form-control"
                                       required placeholder="Ej: Camiseta básica blanca">
                            </div>

                            <div style="display:grid; grid-template-columns:1fr 1fr; gap:1rem;">
                                <div class="form-group">
                                    <label for="precio">Precio ($) *</label>
                                    <input type="number" id="precio" name="precio" class="form-control"
                                           required min="0.01" step="0.01" placeholder="149.99">
                                </div>
                                <div class="form-group">
                                    <label for="stock">Stock (unidades) *</label>
                                    <input type="number" id="stock" name="stock" class="form-control"
                                           required min="0" placeholder="50">
                                </div>
                            </div>

                            <!-- req. 2.5: categoría de producto -->
                            <div class="form-group">
                                <label for="idCategoria">Categoria</label>
                                <select id="idCategoria" name="idCategoria" class="form-control">
                                    <option value="">— Sin categoría —</option>
                                    <%
                                        CategoriaDAO catDAO = new CategoriaDAO();
                                        List<Categoria> categorias = catDAO.listarTodas();
                                        for (Categoria c : categorias) {%>
                                    <option value="<%= c.getIdCategoria()%>"><%= c.getNombre()%></option>
                                    <% }%>
                                </select>
                            </div>

                            <div class="form-group">
                                <label for="urlImagen">URL de imagen</label>
                                <input type="url" id="urlImagen" name="urlImagen" class="form-control"
                                       placeholder="https://ejemplo.com/imagen.jpg"
                                       oninput="previewImagen(this.value)">
                                <img id="imgPreview" class="preview-img" alt="Vista previa">
                            </div>

                            <div class="form-group">
                                <label for="descripcion">Descripción *</label>
                                <textarea id="descripcion" name="descripcion" class="form-control"
                                          required rows="4"
                                          placeholder="Describe el producto: material, tallas disponibles, características..."></textarea>
                            </div>

                            <div style="display:flex; gap:.75rem;">
                                <button type="submit" class="btn btn-primary"> Guardar Producto</button>
                                <a href="admin_catalogo.jsp" class="btn btn-outline">Cancelar</a>
                            </div>
                        </form>
                    </div>

                    <div>
                        <div class="card" style="background:#f5f3ff; border:1px solid #ede9fe;">
                            <h3 style="font-size:.95rem; margin-bottom:1rem; color:#6d28d9;">Consejos</h3>
                            <ul style="font-size:.85rem; color:#5b21b6; line-height:1.8; padding-left:1.2rem;">
                                <li>Usa imágenes cuadradas para mejor presentación.</li>
                                <li>Incluye talla, color y material en la descripción.</li>
                                <li>El precio debe ser mayor a $0.</li>
                                <li>Si el stock es 0, aparecerá como "Agotado".</li>
                            </ul>
                        </div>
                        <div class="card" style="margin-top:1rem;">
                            <h3 style="font-size:.95rem; margin-bottom:.75rem;">Estadísticas</h3>
                            <p style="font-size:.85rem; color:#6b7280;">
                                Gestiona las <a href="admin_categorias.jsp" style="color:#8b5cf6;">categorías disponibles</a>
                                para organizar mejor tu catálogo.
                            </p>
                        </div>
                    </div>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
        <script>
            const previewImagen = (url) => {
                const img = document.getElementById('imgPreview');
                if (url && url.trim()) {
                    img.src = url.trim();
                    img.classList.add('show');
                    img.onerror = () => img.classList.remove('show');
                } else {
                    img.classList.remove('show');
                }
            };
        </script>
    </body>
</html>
