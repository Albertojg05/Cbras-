package com.mycompany.cbras_ecommerce.util;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import java.security.Key;
import java.util.Date;

/**
 * Utilidad para generar y validar tokens JWT. Permite que el backend sea
 * completamente stateless (sin sesiones HTTP).
 */
public class JwtUtil {

    // Clave secreta para firmar los tokens (min 256 bits para HS256)
    private static final String SECRET = "cbras_ecommerce_itson_secret_key_2025_segura";
    private static final long EXPIRATION_MS = 1000L * 60 * 60 * 8; // 8 horas

    private static final Key KEY = Keys.hmacShaKeyFor(SECRET.getBytes());

    /**
     * Genera un JWT para el usuario autenticado.
     *
     * @param idUsuario ID del usuario
     * @param correo correo del usuario
     * @param rol rol: CLIENTE o ADMIN
     * @param nombre nombre del usuario
     * @return token JWT firmado
     */
    public static String generarToken(int idUsuario, String correo, String rol, String nombre) {
        return Jwts.builder()
                .setSubject(String.valueOf(idUsuario))
                .claim("correo", correo)
                .claim("rol", rol)
                .claim("nombre", nombre)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + EXPIRATION_MS))
                .signWith(KEY, SignatureAlgorithm.HS256)
                .compact();
    }

    /**
     * Valida y parsea un token JWT.
     *
     * @param token el JWT recibido
     * @return Claims con los datos del token, o null si es inválido/expirado
     */
    public static Claims parsearToken(String token) {
        try {
            return Jwts.parserBuilder()
                    .setSigningKey(KEY)
                    .build()
                    .parseClaimsJws(token)
                    .getBody();
        } catch (JwtException | IllegalArgumentException e) {
            return null;
        }
    }

    /**
     * Extrae el token del encabezado Authorization o de la cookie.
     *
     * @param authHeader valor del header "Authorization"
     * @return token sin el prefijo "Bearer ", o null
     */
    public static String extraerDeHeader(String authHeader) {
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7);
        }
        return null;
    }
}
