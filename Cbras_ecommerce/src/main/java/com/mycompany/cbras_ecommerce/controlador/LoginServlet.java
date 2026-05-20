package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.Usuario;
import com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO;
import com.mycompany.cbras_ecommerce.util.JwtUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet de autenticación con JWT (req. 1.2, 8.1). El backend es completamente
 * stateless: no se usan sesiones HTTP. El token JWT se envía como cookie
 * HttpOnly para seguridad.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/Login"})
public class LoginServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Si ya tiene JWT válido, redirigir según rol
        String token = obtenerTokenDeCookie(req);
        if (token != null && JwtUtil.parsearToken(token) != null) {
            var claims = JwtUtil.parsearToken(token);
            String rol = (String) claims.get("rol");
            res.sendRedirect("ADMIN".equals(rol) ? "admin.jsp" : "index.jsp");
            return;
        }
        req.getRequestDispatcher("login.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String correo = req.getParameter("correo");
        String pass = req.getParameter("password");

        Usuario user = usuarioDAO.validar(correo, pass);

        if (user != null) {
            // Generar JWT
            String token = JwtUtil.generarToken(user.getId(), user.getCorreo(), user.getRol(), user.getNombre());

            // Enviar como cookie HttpOnly (no accesible por JS - seguridad XSS)
            Cookie jwtCookie = new Cookie("jwt", token);
            jwtCookie.setHttpOnly(true);
            jwtCookie.setPath("/");
            jwtCookie.setMaxAge(8 * 60 * 60); // 8 horas
            res.addCookie(jwtCookie);

            // Redirigir según rol (req. 8.1)
            if ("ADMIN".equals(user.getRol())) {
                res.sendRedirect("admin.jsp");
            } else {
                res.sendRedirect("index.jsp");
            }
        } else {
            req.setAttribute("error", "Correo o contraseña incorrectos, o cuenta inactiva.");
            req.getRequestDispatcher("login.jsp").forward(req, res);
        }
    }

    private String obtenerTokenDeCookie(HttpServletRequest req) {
        if (req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("jwt".equals(c.getName())) {
                    return c.getValue();
                }
            }
        }
        return null;
    }
}
