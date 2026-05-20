package com.mycompany.cbras_ecommerce.filtros;

import com.mycompany.cbras_ecommerce.util.JwtUtil;
import io.jsonwebtoken.Claims;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Filtro de autorización por rol ADMIN usando JWT (req. 8.1). Protege todas las
 * páginas y rutas del panel de administración.
 */
@WebFilter(urlPatterns = {
    "/admin.jsp", "/admin_catalogo.jsp", "/admin_resenas.jsp",
    "/admin_usuarios.jsp", "/admin_categorias.jsp",
    "/registrar_producto.jsp", "/pedidos.jsp",
    "/actualizar_producto.jsp", "/detalles_pedido.jsp",
    "/Producto", "/Categoria"
})
public class AdminFiltro implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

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

        if (claims != null && "ADMIN".equals(claims.get("rol"))) {
            req.setAttribute("jwtClaims", claims);
            chain.doFilter(request, response);
        } else {
            res.sendRedirect(req.getContextPath() + "/login.jsp?error=acceso_denegado");
        }
    }

    @Override
    public void init(FilterConfig fc) {
    }

    @Override
    public void destroy() {
    }
}
