package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.ItemCarrito;
import com.mycompany.cbras_ecommerce.persistencia.CarritoDAO;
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

@WebServlet(name = "CarritoServlet", urlPatterns = {"/Carrito"})
public class CarritoServlet extends HttpServlet {

    private final CarritoDAO carritoDAO = new CarritoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setContentType("application/json;charset=UTF-8");
        int idUsuario = obtenerIdUsuario(req, res);
        if (idUsuario < 0) {
            return;
        }

        List<ItemCarrito> items = carritoDAO.listarPorUsuario(idUsuario);
        try (PrintWriter out = res.getWriter()) {
            out.print("[");
            for (int i = 0; i < items.size(); i++) {
                ItemCarrito it = items.get(i);
                out.print("{");
                out.print("\"idCarrito\":" + it.getIdCarrito() + ",");
                out.print("\"idProducto\":" + it.getIdProducto() + ",");
                out.print("\"nombre\":\"" + esc(it.getNombreProducto()) + "\",");
                out.print("\"precio\":" + it.getPrecioUnitario() + ",");
                out.print("\"cantidad\":" + it.getCantidad() + ",");
                out.print("\"subtotal\":" + it.getSubtotal() + ",");
                out.print("\"imagen\":\"" + esc(it.getUrlImagen()) + "\"");
                out.print("}");
                if (i < items.size() - 1) {
                    out.print(",");
                }
            }
            out.print("]");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setContentType("application/json;charset=UTF-8");
        int idUsuario = obtenerIdUsuario(req, res);
        if (idUsuario < 0) {
            return;
        }

        // Leer parámetros del FormData
        String accion = req.getParameter("accion");
        String idProdStr = req.getParameter("idProducto");
        String cantStr = req.getParameter("cantidad");
        String idCartStr = req.getParameter("idCarrito");

        System.out.println("[CarritoServlet] accion=" + accion
                + " idProducto=" + idProdStr
                + " cantidad=" + cantStr
                + " idUsuario=" + idUsuario);

        try (PrintWriter out = res.getWriter()) {
            if (accion == null || accion.trim().isEmpty()) {
                res.setStatus(400);
                out.print("{\"error\":\"Parametro accion requerido\"}");
                return;
            }
            switch (accion.trim()) {
                case "agregar": {
                    int idProducto = Integer.parseInt(idProdStr.trim());
                    int cantidad = Integer.parseInt(cantStr.trim());
                    boolean ok = carritoDAO.agregarOActualizar(idUsuario, idProducto, cantidad);
                    out.print("{\"exito\":" + ok + "}");
                    break;
                }
                case "actualizar": {
                    int idCarrito = Integer.parseInt(idCartStr.trim());
                    int nuevaCantidad = Integer.parseInt(cantStr.trim());
                    boolean ok = carritoDAO.actualizarCantidad(idCarrito, idUsuario, nuevaCantidad);
                    out.print("{\"exito\":" + ok + "}");
                    break;
                }
                case "eliminar": {
                    int idCarrito = Integer.parseInt(idCartStr.trim());
                    boolean ok = carritoDAO.eliminarItem(idCarrito, idUsuario);
                    out.print("{\"exito\":" + ok + "}");
                    break;
                }
                case "vaciar":
                    carritoDAO.vaciar(idUsuario);
                    out.print("{\"exito\":true}");
                    break;
                default:
                    res.setStatus(400);
                    out.print("{\"error\":\"Accion desconocida: " + esc(accion) + "\"}");
            }
        } catch (NumberFormatException e) {
            res.setStatus(400);
            res.getWriter().print("{\"error\":\"Numero invalido: " + e.getMessage() + "\"}");
        } catch (Exception e) {
            res.setStatus(500);
            e.printStackTrace();
            res.getWriter().print("{\"error\":\"Error interno: " + esc(e.getMessage()) + "\"}");
        }
    }

    private int obtenerIdUsuario(HttpServletRequest req, HttpServletResponse res) throws IOException {
        String token = null;
        String auth = req.getHeader("Authorization");
        if (auth != null && auth.startsWith("Bearer ")) {
            token = auth.substring(7);
        }
        if (token == null && req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("jwt".equals(c.getName())) {
                    token = c.getValue();
                    break;
                }
            }
        }
        if (token == null) {
            res.setStatus(401);
            res.getWriter().print("{\"error\":\"No autenticado\"}");
            return -1;
        }
        Claims claims = JwtUtil.parsearToken(token);
        if (claims == null) {
            res.setStatus(401);
            res.getWriter().print("{\"error\":\"Token invalido\"}");
            return -1;
        }
        return Integer.parseInt(claims.getSubject());
    }

    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
