<%@page import="com.mycompany.cbras_ecommerce.util.JwtHelper"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Pedido"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.DetallePedido"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.PedidoDAO"%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (!JwtHelper.isAuthenticated(request)) {
        response.sendRedirect("login.jsp?error=sesion_requerida");
        return;
    }

    int idUsuario = JwtHelper.getIdUsuario(request);
    PedidoDAO dao = new PedidoDAO();
    List<Pedido> pedidos = dao.listarPorUsuario(idUsuario);

    String idDetalle = request.getParameter("ver");
    List<DetallePedido> detalleActivo = null;
    Pedido pedidoActivo = null;
    if (idDetalle != null) {
        try {
            int id = Integer.parseInt(idDetalle);
            pedidoActivo = dao.obtenerPorId(id);
            detalleActivo = dao.listarDetalles(id);
        } catch (NumberFormatException e) {
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Mis Pedidos</title>
        <link rel="stylesheet" href="styles/pedidos_usuario.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Mis Pedidos</h1>

                <% if (pedidos.isEmpty()) { %>
                <div style="text-align:center; padding:3rem; color:#9ca3af;">
                    <div style="font-size:4rem;"></div>
                    <h3>No tienes pedidos aún</h3>
                    <p style="margin:.5rem 0 1.5rem;">¡Empieza a comprar en nuestro catálogo!</p>
                    <a href="catalogo.jsp" class="btn btn-primary"> Ver catálogo</a>
                </div>
                <% } else {%>

                <p style="color:#6b7280; font-size:.9rem; margin-bottom:1.5rem;">
                    Tienes <strong><%= pedidos.size()%></strong> pedido(s). Haz clic en cualquiera para ver los detalles.
                </p>

                <% for (Pedido p : pedidos) {%>
                <div class="pedido-card" onclick="verDetalle(<%= p.getIdPedido()%>)">
                    <div class="pedido-header">
                        <div>
                            <strong style="font-size:1rem;">Pedido #<%= String.format("%06d", p.getIdPedido())%></strong>
                            <span class="estado-badge estado-<%= p.getEstado()%>" style="margin-left:.75rem;">
                                <%= p.getEstado()%>
                            </span>
                        </div>
                        <div style="font-size:1.1rem; font-weight:700; color:#000000;">
                            $<%= String.format("%.2f", p.getTotal())%>
                        </div>
                    </div>
                    <div class="pedido-meta">
                        Fecha: <%= p.getFechaPedido()%>
                        &nbsp;|&nbsp;
                        Pago: <%= p.getMetodoPago() != null ? p.getMetodoPago() : "—"%>
                    </div>
                </div>
                <% } %>
                <% }%>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>

        <!-- Modal de detalles del pedido -->
        <div class="modal-backdrop" id="modalBackdrop" onclick="cerrarModal(event)">
            <div class="modal" onclick="event.stopPropagation()">
                <div class="modal-header">
                    <h2 id="modalTitulo" style="font-size:1.1rem;">Detalles del Pedido</h2>
                    <button onclick="cerrarModal()" style="background:none;border:none;font-size:1.5rem;cursor:pointer;color:#6b7280;"></button>
                </div>
                <div id="modalContenido">Cargando...</div>
            </div>
        </div>

        <script>
            var BASE_URL = window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/') + 1);
            const verDetalle = async (idPedido) => {
                document.getElementById('modalBackdrop').classList.add('show');
                document.getElementById('modalContenido').innerHTML = '<p style="text-align:center; color:#9ca3af;"> Cargando...</p>';
                document.getElementById('modalTitulo').textContent = 'Pedido #' + String(idPedido).padStart(6, '0');

                try {
                    const data = await new Promise((resolve, reject) => {
                        const xhr = new XMLHttpRequest();
                        xhr.open('GET', 'PedidoDetalle?id=' + idPedido);
                        xhr.responseType = 'json';
                        xhr.onload = () => xhr.status === 200 ? resolve(xhr.response) : reject(xhr.status);
                        xhr.onerror = () => reject('network error');
                        xhr.send();
                    });

                    let html = '';
                    if (data.error) {
                        html = '<div class="alert alert-danger">' + data.error + '</div>';
                    } else {
                        html += '<div class="detail-line"><span>Estado</span><strong>' + data.estado + '</strong></div>';
                        html += '<div class="detail-line"><span>Fecha</span><span>' + data.fecha + '</span></div>';
                        html += '<div class="detail-line"><span>M\u00e9todo de pago</span><span>' + (data.metodoPago || '\u2014') + '</span></div>';
                        html += '<hr style="margin:1rem 0;">';
                        html += '<h3 style="font-size:.95rem; margin-bottom:.75rem;">Productos</h3>';
                        data.detalles.forEach(function (d) {
                            var subtotal = (parseFloat(d.cantidad) * parseFloat(d.precioUnitario)).toFixed(2);
                            html += '<div class="detail-line">'
                                    + '<span>' + d.nombre + ' &times;' + d.cantidad + '</span>'
                                    + '<span>$' + subtotal + '</span>'
                                    + '</div>';
                        });
                        var total = parseFloat(data.total).toFixed(2);
                        html += '<div class="detail-line" style="font-weight:700; font-size:1rem; color:#000000; border-top:2px solid #e5e7eb; margin-top:.5rem; padding-top:.5rem;">'
                                + '<span>Total</span><span>$' + total + '</span>'
                                + '</div>';
                    }
                    document.getElementById('modalContenido').innerHTML = html;
                } catch (e) {
                    document.getElementById('modalContenido').innerHTML = '<div class="alert alert-danger">Error al cargar los detalles.</div>';
                }
            };

            const cerrarModal = (e) => {
                if (!e || e.target === document.getElementById('modalBackdrop')) {
                    document.getElementById('modalBackdrop').classList.remove('show');
                }
            };

            window.addEventListener('keydown', e => {
                if (e.key === 'Escape')
                    cerrarModal();
            });
        </script>
    </body>
</html>
