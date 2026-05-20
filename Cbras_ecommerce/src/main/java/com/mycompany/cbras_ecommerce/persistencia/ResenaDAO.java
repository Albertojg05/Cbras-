package com.mycompany.cbras_ecommerce.persistencia;

import com.mycompany.cbras_ecommerce.modelo.Resena;
import com.mycompany.cbras_ecommerce.util.ConexionBD;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Repositorio para operaciones sobre reseñas y calificaciones (req. 7).
 */
public class ResenaDAO {

    public List<Resena> listarTodas() {
        List<Resena> lista = new ArrayList<>();
        String sql = "SELECT r.id_resena, p.nombre AS nombre_producto, u.nombre AS nombre_usuario, "
                   + "r.calificacion, r.comentario, r.fecha "
                   + "FROM resenas r "
                   + "JOIN productos p ON r.id_producto = p.id_producto "
                   + "JOIN usuarios u ON r.id_usuario = u.id_usuario "
                   + "ORDER BY r.fecha DESC";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Lista reseñas de un producto específico (para la ficha de producto).
     */
    public List<Resena> listarPorProducto(int idProducto) {
        List<Resena> lista = new ArrayList<>();
        String sql = "SELECT r.id_resena, p.nombre AS nombre_producto, u.nombre AS nombre_usuario, "
                   + "r.calificacion, r.comentario, r.fecha "
                   + "FROM resenas r "
                   + "JOIN productos p ON r.id_producto = p.id_producto "
                   + "JOIN usuarios u ON r.id_usuario = u.id_usuario "
                   + "WHERE r.id_producto = ? "
                   + "ORDER BY r.fecha DESC";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Obtiene la calificación promedio de un producto.
     */
    public double promedioCalificacion(int idProducto) {
        String sql = "SELECT AVG(calificacion) FROM resenas WHERE id_producto = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * Agrega una nueva reseña (req. 7.1). Solo usuarios autenticados (req. 8.3).
     */
    public boolean agregar(int idProducto, int idUsuario, int calificacion, String comentario) {
        String sql = "INSERT INTO resenas (id_producto, id_usuario, calificacion, comentario) VALUES (?, ?, ?, ?)";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ps.setInt(2, idUsuario);
            ps.setInt(3, calificacion);
            ps.setString(4, comentario);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminar(int id) {
        String sql = "DELETE FROM resenas WHERE id_resena = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Resena mapear(ResultSet rs) throws SQLException {
        Resena r = new Resena();
        r.setIdResena(rs.getInt("id_resena"));
        r.setNombreProducto(rs.getString("nombre_producto"));
        r.setNombreUsuario(rs.getString("nombre_usuario"));
        r.setCalificacion(rs.getInt("calificacion"));
        r.setComentario(rs.getString("comentario"));
        r.setFecha(rs.getTimestamp("fecha"));
        return r;
    }
}
