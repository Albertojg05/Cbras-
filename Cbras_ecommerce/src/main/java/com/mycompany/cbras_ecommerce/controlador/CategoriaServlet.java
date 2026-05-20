package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.Categoria;
import com.mycompany.cbras_ecommerce.persistencia.CategoriaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet para gestión de categorías de productos (req. 2.5). Solo accesible
 * para administradores (protegido por AdminFiltro).
 */
@WebServlet(name = "CategoriaServlet", urlPatterns = {"/Categoria"})
public class CategoriaServlet extends HttpServlet {

    private final CategoriaDAO dao = new CategoriaDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");

        if ("agregar".equals(accion)) {
            Categoria c = new Categoria();
            c.setNombre(req.getParameter("nombre"));
            c.setDescripcion(req.getParameter("descripcion"));
            boolean ok = dao.agregar(c);
            res.sendRedirect("admin_categorias.jsp?mensaje=" + (ok ? "agregado" : "error"));

        } else if ("actualizar".equals(accion)) {
            Categoria c = new Categoria();
            c.setIdCategoria(Integer.parseInt(req.getParameter("idCategoria")));
            c.setNombre(req.getParameter("nombre"));
            c.setDescripcion(req.getParameter("descripcion"));
            boolean ok = dao.actualizar(c);
            res.sendRedirect("admin_categorias.jsp?mensaje=" + (ok ? "actualizado" : "error"));

        } else if ("eliminar".equals(accion)) {
            int id = Integer.parseInt(req.getParameter("idCategoria"));
            boolean ok = dao.eliminar(id);
            res.sendRedirect("admin_categorias.jsp?mensaje=" + (ok ? "eliminado" : "error"));

        } else {
            res.sendRedirect("admin_categorias.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.sendRedirect("admin_categorias.jsp");
    }
}
