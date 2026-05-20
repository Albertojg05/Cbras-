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
 * Filtro de autenticación JWT para páginas que requieren usuario logueado (req.
 * 8.3). Redirige al login si el JWT no es válido o está ausente.
 */
@WebFilter(urlPatterns = {
    "/carrito.jsp", "/compra.jsp", "/confirmacion.jsp",
    "/perfil.jsp", "/pedidos_usuario.jsp", "/detalles.jsp",
    "/Carrito", "/Pedido", "/Resena"
})
public class AuthFiltro implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String token = null;

        // Buscar JWT en cookies
        if (req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("jwt".equals(c.getName())) {
                    token = c.getValue();
                    break;
                }
            }
        }

        // Validar token
        Claims claims = token != null ? JwtUtil.parsearToken(token) : null;

        if (claims != null) {
            // Pasar claims como atributo del request para uso en JSP/Servlet
            req.setAttribute("jwtClaims", claims);
            chain.doFilter(request, response);
        } else {
            res.sendRedirect(req.getContextPath() + "/login.jsp?error=sesion_requerida");
        }
    }

    @Override
    public void init(FilterConfig fc) {
    }

    @Override
    public void destroy() {
    }
}
