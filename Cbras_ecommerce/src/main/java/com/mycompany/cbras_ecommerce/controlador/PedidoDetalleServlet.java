package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.DetallePedido;
import com.mycompany.cbras_ecommerce.modelo.Pedido;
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
import java.io.PrintWriter;
import java.util.List;

/**
 * Endpoint REST que devuelve detalles de un pedido en JSON. Usado desde
 * pedidos_usuario.jsp vía XMLHttpRequest (req. JS).
 */
@WebServlet(name = "PedidoDetalleServlet", urlPatterns = {"/PedidoDetalle"})
public class PedidoDetalleServlet extends HttpServlet {

    private final PedidoDAO pedidoDAO = new PedidoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setContentType("application/json;charset=UTF-8");

        // Verificar JWT
        String token = null;
        if (req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("jwt".equals(c.getName())) {
                    token = c.getValue();
                    break;
                }
            }
        }
        Claims claims = token != null ? JwtUtil.parsearToken(token) : null;

        try (PrintWriter out = res.getWriter()) {
            if (claims == null) {
                res.setStatus(401);
                out.print("{\"error\":\"No autenticado\"}");
                return;
            }

            String idParam = req.getParameter("id");
            if (idParam == null) {
                res.setStatus(400);
                out.print("{\"error\":\"ID requerido\"}");
                return;
            }

            int idPedido = Integer.parseInt(idParam);
            int idUsuario = Integer.parseInt(claims.getSubject());
            String rol = (String) claims.get("rol");

            Pedido pedido = pedidoDAO.obtenerPorId(idPedido);
            if (pedido == null) {
                res.setStatus(404);
                out.print("{\"error\":\"Pedido no encontrado\"}");
                return;
            }

            // Clientes solo ven sus propios pedidos
            if (!"ADMIN".equals(rol) && pedido.getIdUsuario() != idUsuario) {
                // Verificar si pertenece al usuario consultando la lista
                List<com.mycompany.cbras_ecommerce.modelo.Pedido> misPedidos
                        = pedidoDAO.listarPorUsuario(idUsuario);
                boolean esMio = misPedidos.stream().anyMatch(p -> p.getIdPedido() == idPedido);
                if (!esMio) {
                    res.setStatus(403);
                    out.print("{\"error\":\"Acceso no autorizado\"}");
                    return;
                }
            }

            List<DetallePedido> detalles = pedidoDAO.listarDetalles(idPedido);

            // Construir JSON manualmente (sin dependencia de Jackson extra)
            StringBuilder sb = new StringBuilder("{");
            sb.append("\"idPedido\":").append(pedido.getIdPedido()).append(",");
            sb.append("\"estado\":\"").append(esc(pedido.getEstado())).append("\",");
            sb.append("\"fecha\":\"").append(pedido.getFechaPedido()).append("\",");
            sb.append("\"metodoPago\":\"").append(esc(pedido.getMetodoPago())).append("\",");
            sb.append("\"total\":").append(pedido.getTotal()).append(",");
            sb.append("\"detalles\":[");
            for (int i = 0; i < detalles.size(); i++) {
                DetallePedido d = detalles.get(i);
                sb.append("{");
                sb.append("\"nombre\":\"").append(esc(d.getNombreProducto())).append("\",");
                sb.append("\"cantidad\":").append(d.getCantidad()).append(",");
                sb.append("\"precioUnitario\":").append(d.getPrecioUnitario());
                sb.append("}");
                if (i < detalles.size() - 1) {
                    sb.append(",");
                }
            }
            sb.append("]}");
            out.print(sb.toString());
        }
    }

    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
