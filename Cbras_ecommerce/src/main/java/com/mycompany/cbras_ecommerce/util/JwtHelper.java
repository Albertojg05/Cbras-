package com.mycompany.cbras_ecommerce.util;

import io.jsonwebtoken.Claims;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;

/**
 * Helper para obtener datos JWT desde JSP sin duplicar variables. Uso en JSP:
 * JwtHelper.getClaims(request)
 */
public class JwtHelper {

    public static Claims getClaims(HttpServletRequest request) {
        if (request.getCookies() == null) {
            return null;
        }
        for (Cookie c : request.getCookies()) {
            if ("jwt".equals(c.getName())) {
                return JwtUtil.parsearToken(c.getValue());
            }
        }
        return null;
    }

    public static String getNombre(HttpServletRequest request) {
        Claims c = getClaims(request);
        return c != null ? (String) c.get("nombre") : null;
    }

    public static String getRol(HttpServletRequest request) {
        Claims c = getClaims(request);
        return c != null ? (String) c.get("rol") : null;
    }

    public static int getIdUsuario(HttpServletRequest request) {
        Claims c = getClaims(request);
        return c != null ? Integer.parseInt(c.getSubject()) : -1;
    }

    public static boolean isAdmin(HttpServletRequest request) {
        return "ADMIN".equals(getRol(request));
    }

    public static boolean isAuthenticated(HttpServletRequest request) {
        return getClaims(request) != null;
    }
}
