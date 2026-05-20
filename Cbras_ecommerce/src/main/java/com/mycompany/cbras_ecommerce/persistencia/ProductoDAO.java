package com.mycompany.cbras_ecommerce.persistencia;

import com.mycompany.cbras_ecommerce.modelo.Producto;
import com.mycompany.cbras_ecommerce.util.ConexionBD;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Repositorio para operaciones CRUD sobre productos.
 * Incluye soporte de categorías (req. 2.2, 2.4, 2.5).
 */
public class ProductoDAO {

    private static final String SELECT_BASE =
        "SELECT p.*, COALESCE(c.nombre, 'Sin categoría') AS nombre_categoria "
      + "FROM productos p "
      + "LEFT JOIN categorias c ON p.id_categoria = c.id_categoria ";

    public List<Producto> listarTodos() {
        List<Producto> lista = new ArrayList<>();
        String sql = SELECT_BASE + "ORDER BY p.nombre";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public Producto obtenerPorId(int id) {
        String sql = SELECT_BASE + "WHERE p.id_producto = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Búsqueda filtrada por nombre, categoría y precio máximo (req. 2.2).
     */
    public List<Producto> buscarPorFiltros(String nombre, String precioStr, String idCategoriaStr) {
        List<Producto> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(SELECT_BASE + "WHERE 1=1");

        boolean filtrarNombre    = nombre != null && !nombre.trim().isEmpty();
        boolean filtrarPrecio    = precioStr != null && !precioStr.trim().isEmpty();
        boolean filtrarCategoria = idCategoriaStr != null && !idCategoriaStr.trim().isEmpty();

        if (filtrarNombre)    sql.append(" AND p.nombre LIKE ?");
        if (filtrarCategoria) sql.append(" AND p.id_categoria = ?");
        if (filtrarPrecio)    sql.append(" AND p.precio <= ?");

        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int idx = 1;
            if (filtrarNombre)    ps.setString(idx++, "%" + nombre.trim() + "%");
            if (filtrarCategoria) ps.setInt(idx++, Integer.parseInt(idCategoriaStr.trim()));
            if (filtrarPrecio)    ps.setDouble(idx++, Double.parseDouble(precioStr.trim()));

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapear(rs));
            }
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
        }
        return lista;
    }

    /** Mantiene compatibilidad con llamadas anteriores sin filtro de categoría */
    public List<Producto> buscarPorFiltros(String nombre, String precioStr) {
        return buscarPorFiltros(nombre, precioStr, null);
    }

    public boolean agregar(Producto producto) {
        String sql = "INSERT INTO productos (nombre, descripcion, precio, stock, url_imagen, id_categoria) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, producto.getNombre());
            ps.setString(2, producto.getDescripcion());
            ps.setDouble(3, producto.getPrecio());
            ps.setInt(4, producto.getStock());
            ps.setString(5, producto.getUrlImagen());
            if (producto.getIdCategoria() > 0) ps.setInt(6, producto.getIdCategoria());
            else ps.setNull(6, Types.INTEGER);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminar(int idProducto) {
        String sql = "DELETE FROM productos WHERE id_producto = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizar(Producto producto) {
        String sql = "UPDATE productos SET nombre=?, descripcion=?, precio=?, stock=?, url_imagen=?, id_categoria=? WHERE id_producto=?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, producto.getNombre());
            ps.setString(2, producto.getDescripcion());
            ps.setDouble(3, producto.getPrecio());
            ps.setInt(4, producto.getStock());
            ps.setString(5, producto.getUrlImagen());
            if (producto.getIdCategoria() > 0) ps.setInt(6, producto.getIdCategoria());
            else ps.setNull(6, Types.INTEGER);
            ps.setInt(7, producto.getIdProducto());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Producto mapear(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setIdProducto(rs.getInt("id_producto"));
        p.setNombre(rs.getString("nombre"));
        p.setDescripcion(rs.getString("descripcion"));
        p.setPrecio(rs.getDouble("precio"));
        p.setStock(rs.getInt("stock"));
        p.setUrlImagen(rs.getString("url_imagen"));
        p.setNombreCategoria(rs.getString("nombre_categoria"));
        try { p.setIdCategoria(rs.getInt("id_categoria")); } catch (Exception ignored) {}
        return p;
    }
}
