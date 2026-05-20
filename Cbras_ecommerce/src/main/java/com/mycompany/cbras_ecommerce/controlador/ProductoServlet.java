package com.mycompany.cbras_ecommerce.controlador;

import com.mycompany.cbras_ecommerce.modelo.Producto;
import com.mycompany.cbras_ecommerce.persistencia.ProductoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet para CRUD de productos (req. 2.4). Protegido por AdminFiltro.
 */
@WebServlet(name = "ProductoServlet", urlPatterns = {"/Producto"})
public class ProductoServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.sendRedirect("admin_catalogo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String accion = req.getParameter("accion");

        if ("agregar".equals(accion)) {
            try {
                Producto p = extraerProducto(req);
                boolean ok = productoDAO.agregar(p);
                res.sendRedirect(ok ? "admin_catalogo.jsp?mensaje=exito"
                        : "registrar_producto.jsp?error=bd");
            } catch (Exception e) {
                e.printStackTrace();
                res.sendRedirect("registrar_producto.jsp?error=formato");
            }

        } else if ("eliminar".equals(accion)) {
            int id = Integer.parseInt(req.getParameter("idProducto"));
            boolean ok = productoDAO.eliminar(id);
            res.sendRedirect(ok ? "admin_catalogo.jsp?mensaje=eliminado"
                    : "admin_catalogo.jsp?error=bd");

        } else if ("actualizar".equals(accion)) {
            try {
                Producto p = extraerProducto(req);
                p.setIdProducto(Integer.parseInt(req.getParameter("idProducto")));
                boolean ok = productoDAO.actualizar(p);
                res.sendRedirect(ok ? "admin_catalogo.jsp?mensaje=actualizado"
                        : "admin_catalogo.jsp?error=bd");
            } catch (Exception e) {
                e.printStackTrace();
                res.sendRedirect("admin_catalogo.jsp?error=formato");
            }
        } else {
            res.sendRedirect("admin_catalogo.jsp");
        }
    }

    private Producto extraerProducto(HttpServletRequest req) {
        Producto p = new Producto();
        p.setNombre(req.getParameter("nombre"));
        p.setDescripcion(req.getParameter("descripcion"));
        p.setPrecio(Double.parseDouble(req.getParameter("precio")));
        p.setStock(Integer.parseInt(req.getParameter("stock")));
        p.setUrlImagen(req.getParameter("urlImagen"));
        String idCat = req.getParameter("idCategoria");
        if (idCat != null && !idCat.isBlank()) {
            p.setIdCategoria(Integer.parseInt(idCat));
        }
        return p;
    }
}
