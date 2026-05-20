package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.persistencia.PedidoDAO;
import com.mycompany.cbras_ecommerce.util.JwtUtil;
import io.jsonwebtoken.Claims;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet para gestión de pedidos (req. 4, 6).
 */
@WebServlet(name = "PedidoServlet", urlPatterns = {"/Pedido"})
public class PedidoServlet extends HttpServlet {

    private final PedidoDAO pedidoDAO = new PedidoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.sendRedirect("pedidos.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");
        String origen = req.getParameter("origen");

        if ("cambiar_estado".equals(accion)) {
            int id = Integer.parseInt(req.getParameter("idPedido"));
            String actual = req.getParameter("estadoActual");
            String nuevo = avanzarEstado(actual);
            pedidoDAO.actualizarEstado(id, nuevo);

            if ("detalles".equals(origen)) {
                res.sendRedirect("detalles_pedido.jsp?id=" + id);
            } else {
                res.sendRedirect("pedidos.jsp");
            }

        } else if ("finalizar_compra".equals(accion)) {
            // Obtener idUsuario desde JWT (stateless)
            Claims claims = obtenerClaims(req);
            if (claims == null) {
                res.sendRedirect("login.jsp?error=sesion_expirada");
                return;
            }
            int idUsuario = Integer.parseInt(claims.getSubject());
            int idDireccion = Integer.parseInt(req.getParameter("idDireccion"));
            String metodoPago = req.getParameter("metodoPago");
            if (metodoPago == null || metodoPago.isBlank()) {
                metodoPago = "Tarjeta";
            }

            int idPedido = pedidoDAO.insertarPedidoDesdeCarrito(idUsuario, idDireccion, metodoPago);

            if (idPedido > 0) {
                res.sendRedirect("confirmacion.jsp?pedido=" + idPedido);
            } else {
                res.sendRedirect("carrito.jsp?error=compra");
            }
        } else {
            res.sendRedirect("pedidos.jsp");
        }
    }

    private String avanzarEstado(String actual) {
        return switch (actual == null ? "" : actual) {
            case "Pendiente" ->
                "Enviado";
            case "Enviado" ->
                "Entregado";
            default ->
                "Pendiente";
        };
    }

    private Claims obtenerClaims(HttpServletRequest req) {
        if (req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("jwt".equals(c.getName())) {
                    return JwtUtil.parsearToken(c.getValue());
                }
            }
        }
        return null;
    }
}
