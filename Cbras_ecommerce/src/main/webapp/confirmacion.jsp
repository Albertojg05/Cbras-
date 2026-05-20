<%@page import="com.mycompany.cbras_ecommerce.util.JwtHelper"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Pedido"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.DetallePedido"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.PedidoDAO"%>


<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String _token = null;
    if (request.getCookies() != null) {
        for (jakarta.servlet.http.Cookie _c : request.getCookies()) {
            if ("jwt".equals(_c.getName())) {
                _token = _c.getValue();
                break;
            }
        }
    }
    if (!JwtHelper.isAuthenticated(request)) {
        response.sendRedirect("login.jsp?error=sesion_requerida");
        return;
    }

    String idPedidoParam = request.getParameter("pedido");
    Pedido pedido = null;
    List<DetallePedido> detalles = null;

    if (idPedidoParam != null) {
        try {
            int idPedido = Integer.parseInt(idPedidoParam);
            PedidoDAO dao = new PedidoDAO();
            pedido = dao.obtenerPorId(idPedido);
            detalles = dao.listarDetalles(idPedido);
        } catch (NumberFormatException e) {
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Pedido Confirmado</title>
        <link rel="stylesheet" href="styles/confirmacion.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">

                <% if (pedido != null) {%>

                <div class="success-banner">
                    <div class="success-icon"></div>
                    <h1>Pedido Confirmado!</h1>
                    <p>Gracias por tu compra, <strong><%= JwtHelper.getNombre(request)%></strong>.</p>
                    <p>Hemos recibido tu pedido y lo estamos procesando.</p>
                    <%-- Req. 4.3: Número de pedido único --%>
                    <div class="order-number">
                        <small style="color:#6b7280;">Número de pedido</small>
                        <span>#<%= String.format("%06d", pedido.getIdPedido())%></span>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns:1fr 1fr; gap:1.5rem;">

                    <div class="card">
                        <h2 style="font-size:1.1rem; margin-bottom:1rem;">Detalles del Pedido</h2>
                        <div class="detail-row">
                            <span>Número de pedido</span>
                            <strong>#<%= String.format("%06d", pedido.getIdPedido())%></strong>
                        </div>
                        <div class="detail-row">
                            <span>Fecha</span>
                            <span><%= pedido.getFechaPedido()%></span>
                        </div>
                        <div class="detail-row">
                            <span>Estado</span>
                            <span class="badge badge-warning"><%= pedido.getEstado()%></span>
                        </div>
                        <div class="detail-row">
                            <span>Método de pago</span>
                            <span><%= pedido.getMetodoPago() != null ? pedido.getMetodoPago() : "—"%></span>
                        </div>
                        <div class="detail-row" style="font-size:1rem; font-weight:700; color:#000000;">
                            <span>Total pagado</span>
                            <span>$<%= String.format("%.2f", pedido.getTotal())%></span>
                        </div>
                    </div>

                    <div class="card">
                        <h2 style="font-size:1.1rem; margin-bottom:1rem;">Productos</h2>
                        <% if (detalles != null) {
                                for (DetallePedido d : detalles) {%>
                        <div class="detail-row">
                            <span><%= d.getNombreProducto()%> &times;<%= d.getCantidad()%></span>
                            <span>$<%= String.format("%.2f", d.getCantidad() * d.getPrecioUnitario())%></span>
                        </div>
                        <% }
                            }%>
                    </div>
                </div>

                <div class="alert alert-success" style="margin-top:1rem;">
                    Se ha enviado una confirmación a <strong><%= JwtHelper.getClaims(request).get("correo")%></strong>
                    con los detalles de tu pedido.
                </div>

                <div style="display:flex; gap:1rem; margin-top:1.5rem; flex-wrap:wrap;">
                    <a href="pedidos_usuario.jsp" class="btn btn-primary"> Ver mis pedidos</a>
                    <a href="catalogo.jsp" class="btn btn-outline"> Seguir comprando</a>
                </div>

                <% } else { %>
                <div class="alert alert-danger">No se encontró el pedido especificado.</div>
                <a href="pedidos_usuario.jsp" class="btn btn-primary">Ver mis pedidos</a>
                <% }%>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
    </body>
</html>
