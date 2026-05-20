<%@page import="java.util.List"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Pedido"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.PedidoDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Gestión de Pedidos</title>
        <link rel="stylesheet" href="styles/pedidos.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Gestión de Pedidos</h1>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>#Pedido</th>
                            <th>Cliente</th>
                            <th>Fecha</th>
                            <th>Método pago</th>
                            <th>Total</th>
                            <th>Estado</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            PedidoDAO dao = new PedidoDAO();
                            List<Pedido> lista = dao.listarTodos();
                            if (lista.isEmpty()) {
                        %>
                        <tr><td colspan="7" style="text-align:center;color:#9ca3af;">No hay pedidos registrados.</td></tr>
                        <%  } else {
                            for (Pedido p : lista) {%>
                        <tr>
                            <td><strong>#<%= String.format("%06d", p.getIdPedido())%></strong></td>
                            <td><%= p.getNombreUsuario()%></td>
                            <td style="font-size:.85rem;"><%= p.getFechaPedido()%></td>
                            <td><%= p.getMetodoPago() != null ? p.getMetodoPago() : "—"%></td>
                            <td style="font-weight:700;color:#8b5cf6;">$<%= String.format("%.2f", p.getTotal())%></td>
                            <td>
                                <span class="badge estado-<%= p.getEstado()%>"><%= p.getEstado()%></span>
                            </td>
                            <td>
                                <div class="action-buttons">
                                    <a href="detalles_pedido.jsp?id=<%= p.getIdPedido()%>" class="btn-green">Ver</a>
                                    <form action="Pedido" method="POST" style="display:inline;">
                                        <input type="hidden" name="accion" value="cambiar_estado">
                                        <input type="hidden" name="idPedido" value="<%= p.getIdPedido()%>">
                                        <input type="hidden" name="estadoActual" value="<%= p.getEstado()%>">
                                        <button type="submit" class="btn-green"
                                                style="background:#f59e0b;"
                                                onclick="return confirm('Avanzar estado del pedido #<%= p.getIdPedido()%>?')">
                                            Avanzar estado
                                        </button>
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
