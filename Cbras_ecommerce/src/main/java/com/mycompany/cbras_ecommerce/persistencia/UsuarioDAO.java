/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.cbras_ecommerce.persistencia;

import com.mycompany.cbras_ecommerce.modelo.Direccion;
import com.mycompany.cbras_ecommerce.modelo.Usuario;
import com.mycompany.cbras_ecommerce.util.ConexionBD;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author Alberto Jimenez
 */
public class UsuarioDAO {

    public boolean registrarConDireccion(Usuario u, String calle, String ciudad, String estado, String cp) {
        String sqlUser = "INSERT INTO usuarios (nombre, correo, password, rol, estado) VALUES (?, ?, ?, ?, ?)";
        String sqlDir = "INSERT INTO direcciones (usuario_id, calle, ciudad, estado, codigo_postal) VALUES (?, ?, ?, ?, ?)";

        try (Connection con = ConexionBD.obtenerConexion()) {
            con.setAutoCommit(false);

            try (PreparedStatement psU = con.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS)) {
                psU.setString(1, u.getNombre());
                psU.setString(2, u.getCorreo());
                psU.setString(3, u.getPassword());
                psU.setString(4, u.getRol());
                psU.setString(5, u.getEstado());
                psU.executeUpdate();

                ResultSet rs = psU.getGeneratedKeys();
                if (rs.next()) {
                    int idRecienCreado = rs.getInt(1);

                    try (PreparedStatement psD = con.prepareStatement(sqlDir)) {
                        psD.setInt(1, idRecienCreado);
                        psD.setString(2, calle);
                        psD.setString(3, ciudad);
                        psD.setString(4, estado);
                        psD.setString(5, cp);
                        psD.executeUpdate();
                    }
                }
                con.commit();
                return true;
            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }
        } catch (Exception e) {
            return false;
        }
    }

    public Usuario validar(String correo, String password) {
        String sql = "SELECT * FROM usuarios WHERE correo = ? AND password = ?";
        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, correo);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                Usuario u = new Usuario();
                u.setId(rs.getInt("id_usuario"));
                u.setNombre(rs.getString("nombre"));
                u.setCorreo(rs.getString("correo"));
                u.setRol(rs.getString("rol"));
                return u;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Usuario> listarTodos() {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT * FROM usuarios";
        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Usuario u = new Usuario();
                u.setId(rs.getInt("id_usuario"));
                u.setNombre(rs.getString("nombre"));
                u.setCorreo(rs.getString("correo"));
                u.setRol(rs.getString("rol"));
                u.setEstado(rs.getString("estado") != null ? rs.getString("estado") : "Activo");
                lista.add(u);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Usuario> buscarPorNombre(String busqueda) {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT * FROM usuarios WHERE nombre LIKE ?";

        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, "%" + busqueda + "%");

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id_usuario"));
                    u.setNombre(rs.getString("nombre"));
                    u.setCorreo(rs.getString("correo"));
                    u.setRol(rs.getString("rol"));
                    u.setEstado(rs.getString("estado") != null ? rs.getString("estado") : "Activo");
                    lista.add(u);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean eliminar(int id) {
        String sql = "DELETE FROM usuarios WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstado(int id, String nuevoEstado) {
        String sql = "UPDATE usuarios SET estado = ? WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarPerfil(int idUsuario, String nombre, String calle, String ciudad, String estado, String cp) {
        String sqlUser = "UPDATE usuarios SET nombre = ? WHERE id_usuario = ?";
        String sqlDir = "UPDATE direcciones SET calle = ?, ciudad = ?, estado = ?, codigo_postal = ? WHERE usuario_id = ?";

        try (Connection con = ConexionBD.obtenerConexion()) {
            con.setAutoCommit(false);

            try (PreparedStatement psU = con.prepareStatement(sqlUser); PreparedStatement psD = con.prepareStatement(sqlDir)) {

                psU.setString(1, nombre);
                psU.setInt(2, idUsuario);
                psU.executeUpdate();

                psD.setString(1, calle);
                psD.setString(2, ciudad);
                psD.setString(3, estado);
                psD.setString(4, cp);
                psD.setInt(5, idUsuario);
                psD.executeUpdate();

                con.commit();
                return true;
            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }
        } catch (Exception e) {
            return false;
        }
    }

    public Direccion obtenerDireccionPorUsuario(int idUsuario) {
        String sql = "SELECT * FROM direcciones WHERE usuario_id = ?";
        try (Connection con = ConexionBD.obtenerConexion(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Direccion d = new Direccion();
                d.setCalle(rs.getString("calle"));
                d.setCiudad(rs.getString("ciudad"));
                d.setEstado(rs.getString("estado"));
                d.setCodigoPostal(rs.getString("codigo_postal"));
                return d;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}
