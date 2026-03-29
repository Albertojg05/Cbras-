/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.Usuario;
import com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 *
 * @author Alberto Jimenez
 */
@WebServlet(name = "UsuarioServlet", urlPatterns = {"/Usuario"})
public class UsuarioServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO = new UsuarioDAO();

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet UsuarioServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet UsuarioServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");

        if ("registrar".equals(accion)) {
            Usuario u = new Usuario();
            u.setNombre(request.getParameter("fullname"));
            u.setCorreo(request.getParameter("email"));
            u.setPassword(request.getParameter("password"));
            u.setRol("CLIENTE");
            u.setEstado("Activo");

            String calle = request.getParameter("calle");
            String ciudad = request.getParameter("ciudad");
            String estadoDir = request.getParameter("estado_dir");
            String cp = request.getParameter("cp");

            boolean exito = usuarioDAO.registrarConDireccion(u, calle, ciudad, estadoDir, cp);

            if (exito) {
                response.sendRedirect("login.jsp?registro=exito");
            } else {
                response.sendRedirect("registro.jsp?error=datos");
            }
        } else if ("eliminar".equals(accion)) {
            int idUsuario = Integer.parseInt(request.getParameter("idUsuario"));
            usuarioDAO.eliminar(idUsuario);
            response.sendRedirect("admin_usuarios.jsp?mensaje=eliminado");

        } else if ("cambiar_estado".equals(accion)) {
            int idUsuario = Integer.parseInt(request.getParameter("idUsuario"));
            String estadoActual = request.getParameter("estadoActual");

            String nuevoEstado = "Activo".equalsIgnoreCase(estadoActual) ? "Inactivo" : "Activo";
            usuarioDAO.cambiarEstado(idUsuario, nuevoEstado);

            response.sendRedirect("admin_usuarios.jsp?mensaje=estado_actualizado");
        } else if ("actualizar_perfil".equals(accion)) {
            try {
                int id = Integer.parseInt(request.getParameter("idUsuario"));
                String nombre = request.getParameter("fullname");
                String calle = request.getParameter("calle");
                String ciudad = request.getParameter("ciudad");
                String estado = request.getParameter("estado_dir");
                String cp = request.getParameter("cp");

                boolean exito = usuarioDAO.actualizarPerfil(id, nombre, calle, ciudad, estado, cp);

                if (exito) {
                    Usuario userSession = (Usuario) request.getSession().getAttribute("usuarioLogueado");

                    if (userSession != null) {
                        userSession.setNombre(nombre);
                    }

                    response.sendRedirect("perfil.jsp?mensaje=actualizado");
                } else {
                    response.sendRedirect("perfil.jsp?error=db");
                }
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("perfil.jsp?error=error_inesperado");
            }
        } else {
            response.sendRedirect("admin_usuarios.jsp");
        }
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
