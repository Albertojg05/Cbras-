package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.Usuario;
import com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO;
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
 * Servlet de gestión de usuarios (req. 1.1, 1.3).
 */
@WebServlet(name = "UsuarioServlet", urlPatterns = {"/Usuario"})
public class UsuarioServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");

        switch (accion == null ? "" : accion) {
            case "registrar":
                handleRegistrar(req, res);
                break;
            case "eliminar":
                handleEliminar(req, res);
                break;
            case "cambiar_estado":
                handleCambiarEstado(req, res);
                break;
            case "actualizar_perfil":
                handleActualizarPerfil(req, res);
                break;
            case "cambiar_password":
                handleCambiarPassword(req, res);
                break;
            default:
                res.sendRedirect("admin_usuarios.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.sendRedirect("index.jsp");
    }

    private void handleRegistrar(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        Usuario u = new Usuario();
        u.setNombre(req.getParameter("fullname"));
        u.setCorreo(req.getParameter("email"));
        u.setPassword(req.getParameter("password"));
        u.setRol("CLIENTE");
        u.setEstado("Activo");

        String telefono = req.getParameter("telefono");
        String calle = req.getParameter("calle");
        String ciudad = req.getParameter("ciudad");
        String estadoDir = req.getParameter("estado_dir");
        String cp = req.getParameter("cp");

        boolean exito = usuarioDAO.registrarConDireccion(u, calle, ciudad, estadoDir, cp, telefono);
        res.sendRedirect(exito ? "login.jsp?registro=exito" : "registro.jsp?error=datos");
    }

    private void handleEliminar(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        int idUsuario = Integer.parseInt(req.getParameter("idUsuario"));
        usuarioDAO.eliminar(idUsuario);
        res.sendRedirect("admin_usuarios.jsp?mensaje=eliminado");
    }

    private void handleCambiarEstado(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        int idUsuario = Integer.parseInt(req.getParameter("idUsuario"));
        String estadoActual = req.getParameter("estadoActual");
        String nuevoEstado = "Activo".equalsIgnoreCase(estadoActual) ? "Inactivo" : "Activo";
        usuarioDAO.cambiarEstado(idUsuario, nuevoEstado);
        res.sendRedirect("admin_usuarios.jsp?mensaje=estado_actualizado");
    }

    private void handleActualizarPerfil(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("idUsuario"));
            String nombre = req.getParameter("fullname");
            String telefono = req.getParameter("telefono");
            String calle = req.getParameter("calle");
            String ciudad = req.getParameter("ciudad");
            String estado = req.getParameter("estado_dir");
            String cp = req.getParameter("cp");

            boolean exito = usuarioDAO.actualizarPerfil(id, nombre, telefono, calle, ciudad, estado, cp);

            if (exito) {
                // Renovar el JWT con el nombre actualizado
                String token = obtenerTokenDeCookie(req);
                if (token != null) {
                    Claims claims = JwtUtil.parsearToken(token);
                    if (claims != null) {
                        String nuevoToken = JwtUtil.generarToken(id, (String) claims.get("correo"),
                                (String) claims.get("rol"), nombre);
                        Cookie c = new Cookie("jwt", nuevoToken);
                        c.setHttpOnly(true);
                        c.setPath("/");
                        c.setMaxAge(8 * 60 * 60);
                        res.addCookie(c);
                    }
                }
                res.sendRedirect("perfil.jsp?mensaje=actualizado");
            } else {
                res.sendRedirect("perfil.jsp?error=db");
            }
        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("perfil.jsp?error=error_inesperado");
        }
    }

    private void handleCambiarPassword(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("idUsuario"));
            String passActual = req.getParameter("passwordActual");
            String passNuevo = req.getParameter("passwordNuevo");
            String passConfirm = req.getParameter("passwordConfirm");

            if (!passNuevo.equals(passConfirm)) {
                res.sendRedirect("perfil.jsp?error=passwords_no_coinciden");
                return;
            }
            boolean exito = usuarioDAO.cambiarPassword(id, passActual, passNuevo);
            res.sendRedirect(exito ? "perfil.jsp?mensaje=password_actualizado"
                    : "perfil.jsp?error=password_incorrecto");
        } catch (Exception e) {
            res.sendRedirect("perfil.jsp?error=error_inesperado");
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
