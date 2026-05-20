package com.mycompany.cbras_ecommerce.persistencia;

import com.mycompany.cbras_ecommerce.modelo.ItemCarrito;
import com.mycompany.cbras_ecommerce.util.ConexionBD;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Repositorio para operaciones del carrito de compras.
 * El carrito se persiste en BD asociado al id_usuario.
 */
public class CarritoDAO {

    /**
     * Devuelve todos los ítems del carrito de un usuario con datos del producto.
     */
    public List<ItemCarrito> listarPorUsuario(int idUsuario) {
        List<ItemCarrito> lista = new ArrayList<>();
        String sql = "SELECT c.id_carrito, c.id_usuario, c.id_producto, c.cantidad, "
                   + "p.nombre AS nombre_producto, p.precio AS precio_unitario, p.url_imagen "
                   + "FROM carrito c "
                   + "JOIN productos p ON c.id_producto = p.id_producto "
                   + "WHERE c.id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ItemCarrito item = new ItemCarrito();
                item.setIdCarrito(rs.getInt("id_carrito"));
                item.setIdUsuario(rs.getInt("id_usuario"));
                item.setIdProducto(rs.getInt("id_producto"));
                item.setCantidad(rs.getInt("cantidad"));
                item.setNombreProducto(rs.getString("nombre_producto"));
                item.setPrecioUnitario(rs.getDouble("precio_unitario"));
                item.setUrlImagen(rs.getString("url_imagen"));
                lista.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Agrega un producto al carrito. Si ya existe, incrementa la cantidad.
     */
    public boolean agregarOActualizar(int idUsuario, int idProducto, int cantidad) {
        String sqlCheck = "SELECT id_carrito, cantidad FROM carrito WHERE id_usuario = ? AND id_producto = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement psCheck = con.prepareStatement(sqlCheck)) {
            psCheck.setInt(1, idUsuario);
            psCheck.setInt(2, idProducto);
            ResultSet rs = psCheck.executeQuery();
            if (rs.next()) {
                // Actualizar cantidad
                int nuevaCantidad = rs.getInt("cantidad") + cantidad;
                String sqlUpd = "UPDATE carrito SET cantidad = ? WHERE id_usuario = ? AND id_producto = ?";
                try (PreparedStatement psUpd = con.prepareStatement(sqlUpd)) {
                    psUpd.setInt(1, nuevaCantidad);
                    psUpd.setInt(2, idUsuario);
                    psUpd.setInt(3, idProducto);
                    return psUpd.executeUpdate() > 0;
                }
            } else {
                // Insertar nuevo
                String sqlIns = "INSERT INTO carrito (id_usuario, id_producto, cantidad) VALUES (?, ?, ?)";
                try (PreparedStatement psIns = con.prepareStatement(sqlIns)) {
                    psIns.setInt(1, idUsuario);
                    psIns.setInt(2, idProducto);
                    psIns.setInt(3, cantidad);
                    return psIns.executeUpdate() > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Actualiza la cantidad de un ítem específico del carrito.
     */
    public boolean actualizarCantidad(int idCarrito, int idUsuario, int nuevaCantidad) {
        if (nuevaCantidad <= 0) {
            return eliminarItem(idCarrito, idUsuario);
        }
        String sql = "UPDATE carrito SET cantidad = ? WHERE id_carrito = ? AND id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, nuevaCantidad);
            ps.setInt(2, idCarrito);
            ps.setInt(3, idUsuario);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Elimina un ítem del carrito.
     */
    public boolean eliminarItem(int idCarrito, int idUsuario) {
        String sql = "DELETE FROM carrito WHERE id_carrito = ? AND id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCarrito);
            ps.setInt(2, idUsuario);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Vacía completamente el carrito de un usuario.
     */
    public boolean vaciar(int idUsuario) {
        String sql = "DELETE FROM carrito WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Cuenta el número total de ítems en el carrito (para el badge del header).
     */
    public int contarItems(int idUsuario) {
        String sql = "SELECT COALESCE(SUM(cantidad), 0) FROM carrito WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
}
