<%@page import="com.mycompany.cbras_ecommerce.util.JwtHelper"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Producto"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Resena"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ProductoDAO"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.ResenaDAO"%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect("catalogo.jsp");
        return;
    }
    int idProd = Integer.parseInt(idParam);
    ProductoDAO pDAO = new ProductoDAO();
    ResenaDAO rDAO = new ResenaDAO();
    Producto p = pDAO.obtenerPorId(idProd);
    if (p == null) {
        response.sendRedirect("catalogo.jsp");
        return;
    }
    List<Resena> resenas = rDAO.listarPorProducto(idProd);
    double promedio = rDAO.promedioCalificacion(idProd);

    String _jwtToken = null;
    if (request.getCookies() != null) {
        for (jakarta.servlet.http.Cookie _c : request.getCookies()) {
            if ("jwt".equals(_c.getName())) {
                _jwtToken = _c.getValue();
                break;
            }
        }
    }
    boolean logueado = JwtHelper.isAuthenticated(request);
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | <%= p.getNombre()%></title>
        <link rel="stylesheet" href="styles/detalles.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <a href="catalogo.jsp" style="color:#000000; text-decoration:none;">← Volver al catálogo</a>

                <div class="detail-grid" style="margin-top:1.5rem;">
                    <div>
                        <img src="<%= p.getUrlImagen() != null ? p.getUrlImagen() : "https://via.placeholder.com/400"%>"
                             alt="<%= p.getNombre()%>"
                             onerror="this.src='https://via.placeholder.com/400x300?text=Sin+imagen'">
                    </div>
                    <div class="detail-info">
                        <span class="badge badge-primary" style="margin-bottom:.5rem;"><%= p.getNombreCategoria()%></span>
                        <h1><%= p.getNombre()%></h1>
                        <div class="star-rating">
                            <% for (int s = 1; s <= 5; s++) {%>
                            <%= s <= Math.round(promedio) ? "" : ""%>
                            <% }%>
                            <span style="color:#6b7280; font-size:0.85rem;">(<%= String.format("%.1f", promedio)%> / 5 &bull; <%= resenas.size()%> reseñas)</span>
                        </div>
                        <div class="detail-price">$<%= String.format("%.2f", p.getPrecio())%></div>
                        <p style="color:#6b7280; margin-bottom:1rem;"><%= p.getDescripcion()%></p>
                        <p class="<%= p.getStock() > 0 ? "badge badge-success" : "badge badge-danger"%>">
                            <%= p.getStock() > 0 ? "En stock: " + p.getStock() + " unidades" : "Agotado"%>
                        </p>
                        <% if (p.getStock() > 0) {%>
                        <div class="qty-control" style="margin-top:1rem;">
                            <label>Cantidad:</label>
                            <button class="qty-btn" onclick="cambiarQty(-1)">−</button>
                            <input type="number" id="qty" class="qty-input" value="1" min="1" max="<%= p.getStock()%>">
                            <button class="qty-btn" onclick="cambiarQty(1)">+</button>
                        </div>
                        <button class="btn btn-primary" style="margin-top:0.5rem;" onclick="agregarAlCarrito()">
                            Agregar al Carrito
                        </button>
                        <% }%>
                    </div>
                </div>

                <div class="card">
                    <h2 style="font-size:1.2rem; margin-bottom:1rem;">Descripción del Producto</h2>
                    <p><%= p.getDescripcion()%></p>
                    <table class="data-table" style="margin-top:1rem;">
                        <tr><td style="font-weight:600; width:40%;">Categoría</td><td><%= p.getNombreCategoria()%></td></tr>
                        <tr><td style="font-weight:600;">Precio</td><td>$<%= String.format("%.2f", p.getPrecio())%></td></tr>
                        <tr><td style="font-weight:600;">Disponibilidad</td><td><%= p.getStock()%> unidades</td></tr>
                    </table>
                </div>

                <div class="card">
                    <h2 style="font-size:1.2rem; margin-bottom:1rem;">Reseñas y Calificaciones</h2>

                    <% if ("exito".equals(request.getParameter("resena"))) { %>
                    <div class="alert alert-success">¡Tu reseña fue publicada con éxito!</div>
                    <% } %>
                    <% if ("error".equals(request.getParameter("resena"))) { %>
                    <div class="alert alert-danger">Error al publicar la reseña.</div>
                    <% } %>

                    <% if (resenas.isEmpty()) { %>
                    <p style="color:#6b7280;">Aún no hay reseñas para este producto. ¡Sé el primero!</p>
                    <% } else { %>
                    <% for (Resena r : resenas) {%>
                    <div class="resena-card">
                        <div style="display:flex; justify-content:space-between; margin-bottom:.3rem;">
                            <strong><%= r.getNombreUsuario()%></strong>
                            <small style="color:#9ca3af;"><%= r.getFecha()%></small>
                        </div>
                        <div class="star-rating" style="font-size:0.9rem;">
                            <% for (int s = 1; s <= 5; s++) {%>
                            <%= s <= r.getCalificacion() ? "" : ""%>
                            <% }%>
                        </div>
                        <p style="margin-top:.3rem; font-size:.9rem;"><%= r.getComentario()%></p>
                    </div>
                    <% } %>
                    <% } %>

                    <% if (logueado) {%>
                    <hr style="margin:1.5rem 0;">
                    <h3 style="font-size:1rem; margin-bottom:1rem;">Dejar una reseña</h3>
                    <form action="Resena" method="POST">
                        <input type="hidden" name="accion" value="agregar">
                        <input type="hidden" name="idProducto" value="<%= p.getIdProducto()%>">
                        <div class="form-group">
                            <label>Calificación *</label>
                            <select name="calificacion" class="form-control" required style="width:auto;">
                                <option value="5">Excelente</option>
                                <option value="4">Muy bueno</option>
                                <option value="3">Bueno</option>
                                <option value="2">Regular</option>
                                <option value="1">Malo</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="comentario">Comentario *</label>
                            <textarea id="comentario" name="comentario" class="form-control" required
                                      placeholder="Comparte tu experiencia con este producto..."></textarea>
                        </div>
                        <button type="submit" class="btn btn-primary">Publicar Reseña</button>
                    </form>
                    <% } else { %>
                    <p style="margin-top:1rem; color:#6b7280;">
                        <a href="login.jsp" style="color:#8b5cf6; font-weight:600;">Inicia sesión</a> para dejar una reseña.
                    </p>
                    <% }%>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
        <script>
            const cambiarQty = (delta) => {
                const input = document.getElementById('qty');
                if (!input)
                    return;
                let val = parseInt(input.value) + delta;
                val = Math.max(1, Math.min(<%= p.getStock()%>, val));
                input.value = val;
            };

            const agregarAlCarrito = async () => {
                const qty = parseInt(document.getElementById('qty').value);
                const params = new URLSearchParams();
                params.append('accion', 'agregar');
                params.append('idProducto', '<%= p.getIdProducto()%>');
                params.append('cantidad', qty);
                console.log('Enviando:', params.toString());
                try {
                    const res = await fetch('Carrito', {
                        method: 'POST',
                        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                        body: params.toString()
                    });
                    const text = await res.text();
                    console.log('Respuesta status:', res.status, 'body:', text);
                    if (res.status === 401) {
                        window.location.href = 'login.jsp?error=sesion_requerida';
                        return;
                    }
                    const data = JSON.parse(text);
                    if (data.exito) {
                        alert('\u2705 Producto agregado al carrito');
                    } else {
                        alert('Error: ' + JSON.stringify(data));
                    }
                } catch (e) {
                    console.error('Error fetch:', e);
                }
            };
        </script>
    </body>
</html>