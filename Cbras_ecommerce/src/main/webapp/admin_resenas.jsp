<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Resena"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ResenaDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Administrar Reseñas</title>
        <link rel="stylesheet" href="styles/global.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Administrar Reseñas</h1>
                <% if ("eliminado".equals(request.getParameter("mensaje"))) { %>
                <div class="alert alert-success">Reseña eliminada correctamente.</div>
                <% } %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Producto</th>
                            <th>Usuario</th>
                            <th>Calificación</th>
                            <th>Comentario</th>
                            <th>Fecha</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            ResenaDAO dao = new ResenaDAO();
                            List<Resena> lista = dao.listarTodas();
                            if (lista.isEmpty()) {
                        %>
                        <tr><td colspan="6" style="text-align:center;color:#9ca3af;">No hay reseñas.</td></tr>
                        <%  } else {
                            for (Resena r : lista) {%>
                        <tr>
                            <td><strong><%= r.getNombreProducto()%></strong></td>
                            <td><%= r.getNombreUsuario()%></td>
                            <td>
                                <span style="color:#f59e0b;">
                                    <% for (int s = 1; s <= 5; s++)
                                            out.print(s <= r.getCalificacion() ? "" : "");%>
                                </span>
                                (<%= r.getCalificacion()%>/5)
                            </td>
                            <td style="max-width:250px;font-size:.875rem;color:#374151;"><%= r.getComentario()%></td>
                            <td style="font-size:.8rem;color:#9ca3af;"><%= r.getFecha()%></td>
                            <td>
                                <form action="Resena" method="POST" style="display:inline;">
                                    <input type="hidden" name="accion" value="eliminar">
                                    <input type="hidden" name="idResena" value="<%= r.getIdResena()%>">
                                    <button type="submit" class="btn-delete"
                                            onclick="return confirm('¿Eliminar esta reseña?')">Eliminar</button>
                                </form>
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
