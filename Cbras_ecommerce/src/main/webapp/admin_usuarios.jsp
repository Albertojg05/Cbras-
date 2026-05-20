<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Usuario"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO"%>
<%@page import="com.mycompany.cbras_ecommerce.util.JwtUtil"%>
<%@page import="io.jsonwebtoken.Claims"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String _tok = null;
    if (request.getCookies() != null) {
        for (jakarta.servlet.http.Cookie _c : request.getCookies()) {
            if ("jwt".equals(_c.getName())) {
                _tok = _c.getValue();
                break;
            }
        }
    }
    Claims _cl = _tok != null ? JwtUtil.parsearToken(_tok) : null;
    int _adminId = _cl != null ? Integer.parseInt(_cl.getSubject()) : -1;
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Administrar Usuarios</title>
        <link rel="stylesheet" href="styles/global.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <div class="title-row">
                    <h1 class="page-title">Administrar Usuarios</h1>
                </div>

                <% String msg = request.getParameter("mensaje"); %>
                <% if ("estado_actualizado".equals(msg)) { %><div class="alert alert-success">Estado actualizado correctamente.</div><% } %>
                <% if ("eliminado".equals(msg)) { %><div class="alert alert-success">Usuario eliminado.</div><% }%>

                <form action="admin_usuarios.jsp" method="GET" style="display:flex;gap:.75rem;margin-bottom:1.5rem;">
                    <input type="text" name="q" class="form-control" style="max-width:300px;"
                           placeholder="Buscar por nombre..."
                           value="<%= request.getParameter("q") != null ? request.getParameter("q") : ""%>">
                    <button type="submit" class="btn btn-primary">Buscar</button>
                    <% if (request.getParameter("q") != null && !request.getParameter("q").isEmpty()) { %>
                    <a href="admin_usuarios.jsp" class="btn btn-outline">Limpiar</a>
                    <% } %>
                </form>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Nombre</th>
                            <th>Correo</th>
                            <th>Teléfono</th>
                            <th>Rol</th>
                            <th>Estado</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            UsuarioDAO dao = new UsuarioDAO();
                            String busqueda = request.getParameter("q");
                            List<Usuario> lista = (busqueda != null && !busqueda.trim().isEmpty())
                                    ? dao.buscarPorNombre(busqueda.trim())
                                    : dao.listarTodos();
                            if (lista.isEmpty()) {
                        %>
                        <tr><td colspan="6" style="text-align:center;color:#9ca3af;">No hay usuarios.</td></tr>
                        <%  } else {
                            for (Usuario u : lista) {%>
                        <tr>
                            <td><strong><%= u.getNombre()%></strong></td>
                            <td><%= u.getCorreo()%></td>
                            <td><%= u.getTelefono() != null ? u.getTelefono() : "—"%></td>
                            <td><span class="badge <%= "ADMIN".equals(u.getRol()) ? "badge-primary" : "badge-secondary"%>">
                                    <%= u.getRol()%></span></td>
                            <td>
                                <form action="Usuario" method="POST" style="display:inline;">
                                    <input type="hidden" name="accion" value="cambiar_estado">
                                    <input type="hidden" name="idUsuario" value="<%= u.getId()%>">
                                    <input type="hidden" name="estadoActual" value="<%= u.getEstado()%>">
                                    <button type="submit" class="badge <%= "Activo".equals(u.getEstado()) ? "badge-success" : "badge-danger"%>"
                                            style="border:none;cursor:pointer;">
                                        <%= u.getEstado()%>
                                    </button>
                                </form>
                            </td>
                            <td>
                                <% if (_adminId != u.getId()) {%>
                                <form action="Usuario" method="POST" style="display:inline;">
                                    <input type="hidden" name="accion" value="eliminar">
                                    <input type="hidden" name="idUsuario" value="<%= u.getId()%>">
                                    <button type="submit" class="btn-delete"
                                            onclick="return confirm('¿Eliminar a <%= u.getNombre()%>?')">Eliminar</button>
                                </form>
                                <% } else { %>
                                <span style="color:#9ca3af; font-size:.8rem;">(Tú)</span>
                                <% } %>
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
