package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.persistencia.ResenaDAO;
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
 * Servlet para gestión de reseñas y calificaciones (req. 7).
 */
@WebServlet(name = "ResenaServlet", urlPatterns = {"/Resena"})
public class ResenaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");
        ResenaDAO dao = new ResenaDAO();

        if ("agregar".equals(accion)) {
            // Solo usuarios autenticados pueden dejar reseñas (req. 8.3)
            Claims claims = obtenerClaims(req);
            if (claims == null) {
                res.sendRedirect("login.jsp?error=sesion_expirada");
                return;
            }
            try {
                int idUsuario = Integer.parseInt(claims.getSubject());
                int idProducto = Integer.parseInt(req.getParameter("idProducto"));
                int calificacion = Integer.parseInt(req.getParameter("calificacion"));
                String comentario = req.getParameter("comentario");

                boolean ok = dao.agregar(idProducto, idUsuario, calificacion, comentario);
                res.sendRedirect("detalles.jsp?id=" + idProducto + "&resena=" + (ok ? "exito" : "error"));
            } catch (Exception e) {
                res.sendRedirect("catalogo.jsp?error=resena");
            }

        } else if ("eliminar".equals(accion)) {
            try {
                int idResena = Integer.parseInt(req.getParameter("idResena"));
                boolean ok = dao.eliminar(idResena);
                res.sendRedirect("admin_resenas.jsp?mensaje=" + (ok ? "eliminado" : "error"));
            } catch (Exception e) {
                res.sendRedirect("admin_resenas.jsp?error=formato");
            }
        } else {
            res.sendRedirect("index.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.sendRedirect("index.jsp");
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
