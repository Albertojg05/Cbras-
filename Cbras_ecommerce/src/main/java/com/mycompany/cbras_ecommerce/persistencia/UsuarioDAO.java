package com.mycompany.cbras_ecommerce.persistencia;

import com.mycompany.cbras_ecommerce.modelo.Direccion;
import com.mycompany.cbras_ecommerce.modelo.Usuario;
import com.mycompany.cbras_ecommerce.util.ConexionBD;
import org.mindrot.jbcrypt.BCrypt;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Repositorio de usuarios.
 * Las contraseñas se almacenan con BCrypt (req. 8.2).
 */
public class UsuarioDAO {

    /**
     * Registra un nuevo usuario con su dirección en una transacción atómica.
     * La contraseña se hashea con BCrypt antes de persistir.
     */
    public boolean registrarConDireccion(Usuario u, String calle, String ciudad, String estado, String cp,
                                          String telefono) {
        String sqlUser = "INSERT INTO usuarios (nombre, correo, password, telefono, rol, estado) VALUES (?, ?, ?, ?, ?, ?)";
        String sqlDir  = "INSERT INTO direcciones (usuario_id, calle, ciudad, estado, codigo_postal) VALUES (?, ?, ?, ?, ?)";

        try (Connection con = ConexionBD.obtenerConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement psU = con.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS)) {
                // Hash BCrypt - req. 8.2
                String hashPassword = BCrypt.hashpw(u.getPassword(), BCrypt.gensalt(12));

                psU.setString(1, u.getNombre());
                psU.setString(2, u.getCorreo());
                psU.setString(3, hashPassword);
                psU.setString(4, telefono);
                psU.setString(5, u.getRol());
                psU.setString(6, u.getEstado());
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
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Valida las credenciales usando BCrypt.
     */
    public Usuario validar(String correo, String passwordPlano) {
        String sql = "SELECT * FROM usuarios WHERE correo = ? AND estado = 'Activo'";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String hashAlmacenado = rs.getString("password");
                // Verificar contra BCrypt
                if (BCrypt.checkpw(passwordPlano, hashAlmacenado)) {
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id_usuario"));
                    u.setNombre(rs.getString("nombre"));
                    u.setCorreo(rs.getString("correo"));
                    u.setTelefono(rs.getString("telefono"));
                    u.setRol(rs.getString("rol"));
                    u.setEstado(rs.getString("estado"));
                    return u;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Usuario> listarTodos() {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT id_usuario, nombre, correo, telefono, rol, estado FROM usuarios";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Usuario u = mapear(rs);
                lista.add(u);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Usuario> buscarPorNombre(String busqueda) {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT id_usuario, nombre, correo, telefono, rol, estado FROM usuarios WHERE nombre LIKE ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + busqueda + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapear(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public Usuario obtenerPorId(int id) {
        String sql = "SELECT id_usuario, nombre, correo, telefono, rol, estado FROM usuarios WHERE id_usuario = ?";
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

    public boolean eliminar(int id) {
        String sql = "DELETE FROM usuarios WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstado(int id, String nuevoEstado) {
        String sql = "UPDATE usuarios SET estado = ? WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Actualiza nombre, teléfono y dirección del usuario.
     */
    public boolean actualizarPerfil(int idUsuario, String nombre, String telefono,
                                     String calle, String ciudad, String estado, String cp) {
        String sqlUser = "UPDATE usuarios SET nombre = ?, telefono = ? WHERE id_usuario = ?";
        String sqlDir  = "UPDATE direcciones SET calle = ?, ciudad = ?, estado = ?, codigo_postal = ? WHERE usuario_id = ?";

        try (Connection con = ConexionBD.obtenerConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement psU = con.prepareStatement(sqlUser);
                 PreparedStatement psD = con.prepareStatement(sqlDir)) {

                psU.setString(1, nombre);
                psU.setString(2, telefono);
                psU.setInt(3, idUsuario);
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
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Cambia la contraseña del usuario (hash BCrypt).
     */
    public boolean cambiarPassword(int idUsuario, String passwordActual, String passwordNuevo) {
        String sqlGet = "SELECT password FROM usuarios WHERE id_usuario = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement psGet = con.prepareStatement(sqlGet)) {
            psGet.setInt(1, idUsuario);
            ResultSet rs = psGet.executeQuery();
            if (rs.next()) {
                String hashActual = rs.getString("password");
                if (BCrypt.checkpw(passwordActual, hashActual)) {
                    String nuevoHash = BCrypt.hashpw(passwordNuevo, BCrypt.gensalt(12));
                    String sqlUpd = "UPDATE usuarios SET password = ? WHERE id_usuario = ?";
                    try (PreparedStatement psUpd = con.prepareStatement(sqlUpd)) {
                        psUpd.setString(1, nuevoHash);
                        psUpd.setInt(2, idUsuario);
                        return psUpd.executeUpdate() > 0;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Direccion obtenerDireccionPorUsuario(int idUsuario) {
        String sql = "SELECT * FROM direcciones WHERE usuario_id = ?";
        try (Connection con = ConexionBD.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Direccion d = new Direccion();
                d.setIdDireccion(rs.getInt("id_direccion"));
                d.setUsuarioId(rs.getInt("usuario_id"));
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

    private Usuario mapear(ResultSet rs) throws SQLException {
        Usuario u = new Usuario();
        u.setId(rs.getInt("id_usuario"));
        u.setNombre(rs.getString("nombre"));
        u.setCorreo(rs.getString("correo"));
        u.setTelefono(rs.getString("telefono"));
        u.setRol(rs.getString("rol"));
        u.setEstado(rs.getString("estado") != null ? rs.getString("estado") : "Activo");
        return u;
    }
}
