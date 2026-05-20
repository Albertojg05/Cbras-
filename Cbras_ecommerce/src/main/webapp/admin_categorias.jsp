<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Categoria"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.CategoriaDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Gestionar Categorías</title>
        <link rel="stylesheet" href="styles/admin_categorias.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <div class="title-row">
                    <h1 class="page-title">Gestionar Categorías</h1>
                    <a href="admin.jsp" class="btn btn-outline">← Panel Admin</a>
                </div>

                <% String msg = request.getParameter("mensaje"); %>
                <% if ("agregado".equals(msg)) { %><div class="alert alert-success"> Categoría agregada.</div><% } %>
                <% if ("actualizado".equals(msg)) { %><div class="alert alert-success"> Categoría actualizada.</div><% } %>
                <% if ("eliminado".equals(msg)) { %><div class="alert alert-success"> Categoría eliminada.</div><% } %>
                <% if ("error".equals(msg)) { %><div class="alert alert-danger"> Error al procesar la operación.</div><% } %>

                <div class="split-layout">
                    <div>
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Nombre</th>
                                    <th>Descripción</th>
                                    <th>Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    CategoriaDAO dao = new CategoriaDAO();
                                    List<Categoria> lista = dao.listarTodas();
                                    if (lista.isEmpty()) {
                                %>
                                <tr><td colspan="4" style="text-align:center; color:#9ca3af;">No hay categorías. ¡Agrega la primera!</td></tr>
                                <%  } else {
                            for (Categoria c : lista) {%>
                                <%
                                    String _cNombre = c.getNombre().replace("'", "\\'");
                                    String _cDesc   = c.getDescripcion() != null ? c.getDescripcion().replace("'", "\\'") : "";
                                %>
                                <tr>
                                    <td><%= c.getIdCategoria()%></td>
                                    <td><strong><%= c.getNombre()%></strong></td>
                                    <td style="color:#6b7280; font-size:.875rem;"><%= c.getDescripcion() != null ? c.getDescripcion() : "—"%></td>
                                    <td>
                                        <div class="action-buttons">
                                            <button class="btn-green"
                                                    onclick="editarCategoria(<%= c.getIdCategoria() %>, '<%= _cNombre %>', '<%= _cDesc %>')">
                                                Editar
                                            </button>
                                            <form action="Categoria" method="POST" style="display:inline;">
                                                <input type="hidden" name="accion" value="eliminar">
                                                <input type="hidden" name="idCategoria" value="<%= c.getIdCategoria()%>">
                                                <button type="submit" class="btn-delete"
                                                        onclick="return confirm('¿Eliminar la categoría <%= c.getNombre()%>?')">
                                                    Eliminar
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                                <%      }
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>

                    <div>
                        <div class="card">
                            <h2 style="font-size:1.1rem; margin-bottom:1rem;" id="formTitle">Nueva Categoría</h2>
                            <form action="Categoria" method="POST" id="formCategoria">
                                <input type="hidden" name="accion" value="agregar" id="formAccion">
                                <input type="hidden" name="idCategoria" id="formIdCategoria">
                                <div class="form-group">
                                    <label for="nombre">Nombre *</label>
                                    <input type="text" id="nombre" name="nombre" class="form-control"
                                           required placeholder="Ej: Camisetas, Calzado...">
                                </div>
                                <div class="form-group">
                                    <label for="descripcion">Descripción</label>
                                    <textarea id="descripcion" name="descripcion" class="form-control"
                                              rows="3" placeholder="Descripción opcional..."></textarea>
                                </div>
                                <div style="display:flex; gap:.75rem;">
                                    <button type="submit" class="btn btn-primary" id="btnSubmit">Agregar</button>
                                    <button type="button" class="btn btn-outline" onclick="resetForm()" id="btnCancel" style="display:none;">
                                        Cancelar
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
        <script>
            const editarCategoria = (id, nombre, descripcion) => {
                document.getElementById('formTitle').textContent = ' Editar Categoría';
                document.getElementById('formAccion').value = 'actualizar';
                document.getElementById('formIdCategoria').value = id;
                document.getElementById('nombre').value = nombre;
                document.getElementById('descripcion').value = descripcion;
                document.getElementById('btnSubmit').textContent = 'Guardar cambios';
                document.getElementById('btnCancel').style.display = 'inline-flex';
                document.getElementById('formCategoria').scrollIntoView({behavior: 'smooth'});
            };

            const resetForm = () => {
                document.getElementById('formTitle').textContent = ' Nueva Categoría';
                document.getElementById('formAccion').value = 'agregar';
                document.getElementById('formIdCategoria').value = '';
                document.getElementById('formCategoria').reset();
                document.getElementById('btnSubmit').textContent = 'Agregar';
                document.getElementById('btnCancel').style.display = 'none';
            };
        </script>
    </body>
</html>
