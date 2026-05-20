<%@page import="com.mycompany.cbras_ecommerce.util.JwtHelper"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Usuario"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Direccion"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO"%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (!JwtHelper.isAuthenticated(request)) { response.sendRedirect("login.jsp?error=sesion_requerida"); return; }

    int idUsuario = JwtHelper.getIdUsuario(request);
    UsuarioDAO uDAO = new UsuarioDAO();
    Usuario usuario = uDAO.obtenerPorId(idUsuario);
    Direccion dir = uDAO.obtenerDireccionPorUsuario(idUsuario);
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Mi Perfil</title>
        <link rel="stylesheet" href="styles/perfil.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Mi Perfil</h1>

                <% String msg = request.getParameter("mensaje");
            String err = request.getParameter("error"); %>
                <% if ("actualizado".equals(msg)) { %><div class="alert alert-success"> Perfil actualizado correctamente.</div><% } %>
                <% if ("password_actualizado".equals(msg)) { %><div class="alert alert-success"> Contraseña actualizada correctamente.</div><% } %>
                <% if ("passwords_no_coinciden".equals(err)) { %><div class="alert alert-danger"> Las contraseñas nuevas no coinciden.</div><% } %>
                <% if ("password_incorrecto".equals(err)) { %><div class="alert alert-danger"> La contraseña actual es incorrecta.</div><% } %>
                <% if ("db".equals(err)) { %><div class="alert alert-danger"> Error al guardar los cambios.</div><% }%>

                <div style="display:flex; align-items:center; gap:1.5rem; margin-bottom:2rem;">
                    <div class="profile-avatar">
                        <%= usuario != null && usuario.getNombre() != null ? usuario.getNombre().charAt(0) : "?"%>
                    </div>
                    <div>
                        <h2 style="font-size:1.3rem;"><%= usuario != null ? usuario.getNombre() : ""%></h2>
                        <p style="color:#6b7280; font-size:.9rem;"><%= usuario != null ? usuario.getCorreo() : ""%></p>
                        <span class="badge <%= "ADMIN".equals(usuario != null ? usuario.getRol() : "") ? "badge-primary" : "badge-secondary"%>">
                            <%= usuario != null ? usuario.getRol() : ""%>
                        </span>
                    </div>
                </div>

                <div class="tabs">
                    <div class="tab active" onclick="showTab('datos')"> Datos personales</div>
                    <div class="tab" onclick="showTab('direccion')"> Dirección</div>
                    <div class="tab" onclick="showTab('password')"> Contraseña</div>
                </div>

                <div class="tab-panel active" id="tab-datos">
                    <div class="card">
                        <form action="Usuario" method="POST">
                            <input type="hidden" name="accion" value="actualizar_perfil">
                            <input type="hidden" name="idUsuario" value="<%= idUsuario%>">
                            <!-- Campos dirección ocultos (se actualizan en tab dirección) -->
                            <input type="hidden" name="calle"      value="<%= dir != null ? dir.getCalle() : ""%>">
                            <input type="hidden" name="ciudad"     value="<%= dir != null ? dir.getCiudad() : ""%>">
                            <input type="hidden" name="estado_dir" value="<%= dir != null ? dir.getEstado() : ""%>">
                            <input type="hidden" name="cp"         value="<%= dir != null ? dir.getCodigoPostal() : ""%>">

                            <div class="form-row">
                                <div class="form-group">
                                    <label for="fullname">Nombre completo</label>
                                    <input type="text" id="fullname" name="fullname" class="form-control" required
                                           value="<%= usuario != null ? usuario.getNombre() : ""%>">
                                </div>
                                <div class="form-group">
                                    <label for="telefono">Teléfono</label>
                                    <input type="tel" id="telefono" name="telefono" class="form-control"
                                           value="<%= usuario != null && usuario.getTelefono() != null ? usuario.getTelefono() : ""%>">
                                </div>
                            </div>
                            <div class="form-group">
                                <label>Correo electrónico</label>
                                <input type="email" class="form-control" value="<%= usuario != null ? usuario.getCorreo() : ""%>" disabled
                                       style="background:#f9fafb; color:#6b7280;">
                                <small style="color:#9ca3af;">El correo no puede modificarse.</small>
                            </div>
                            <button type="submit" class="btn btn-primary"> Guardar cambios</button>
                        </form>
                    </div>
                </div>

                <div class="tab-panel" id="tab-direccion">
                    <div class="card">
                        <form action="Usuario" method="POST">
                            <input type="hidden" name="accion" value="actualizar_perfil">
                            <input type="hidden" name="idUsuario" value="<%= idUsuario%>">
                            <input type="hidden" name="fullname"  value="<%= usuario != null ? usuario.getNombre() : ""%>">
                            <input type="hidden" name="telefono"  value="<%= usuario != null && usuario.getTelefono() != null ? usuario.getTelefono() : ""%>">

                            <div class="form-group">
                                <label for="calle">Calle y número</label>
                                <input type="text" id="calle" name="calle" class="form-control" required
                                       value="<%= dir != null ? dir.getCalle() : ""%>"
                                       placeholder="Ej: Blvd. Hidalgo 123">
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="ciudad">Ciudad</label>
                                    <input type="text" id="ciudad" name="ciudad" class="form-control" required
                                           value="<%= dir != null ? dir.getCiudad() : ""%>">
                                </div>
                                <div class="form-group">
                                    <label for="estado_dir">Estado</label>
                                    <input type="text" id="estado_dir" name="estado_dir" class="form-control" required
                                           value="<%= dir != null ? dir.getEstado() : ""%>">
                                </div>
                            </div>
                            <div class="form-group">
                                <label for="cp">Código Postal</label>
                                <input type="text" id="cp" name="cp" class="form-control" required
                                       value="<%= dir != null ? dir.getCodigoPostal() : ""%>"
                                       maxlength="5" placeholder="85000">
                            </div>
                            <button type="submit" class="btn btn-primary"> Guardar dirección</button>
                        </form>
                    </div>
                </div>

                <div class="tab-panel" id="tab-password">
                    <div class="card">
                        <form action="Usuario" method="POST" onsubmit="return validarPasswords()">
                            <input type="hidden" name="accion" value="cambiar_password">
                            <input type="hidden" name="idUsuario" value="<%= idUsuario%>">
                            <div class="form-group">
                                <label for="passwordActual">Contraseña actual</label>
                                <input type="password" id="passwordActual" name="passwordActual"
                                       class="form-control" required placeholder="Tu contraseña actual">
                            </div>
                            <div class="form-group">
                                <label for="passwordNuevo">Nueva contraseña</label>
                                <input type="password" id="passwordNuevo" name="passwordNuevo"
                                       class="form-control" required placeholder="Mínimo 6 caracteres" minlength="6">
                            </div>
                            <div class="form-group">
                                <label for="passwordConfirm">Confirmar nueva contraseña</label>
                                <input type="password" id="passwordConfirm" name="passwordConfirm"
                                       class="form-control" required placeholder="Repite la nueva contraseña">
                            </div>
                            <button type="submit" class="btn btn-primary"> Cambiar contraseña</button>
                        </form>
                    </div>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>

        <script>
            const showTab = (tabId) => {
                document.querySelectorAll('.tab').forEach((t, i) => {
                    const ids = ['datos', 'direccion', 'password'];
                    t.classList.toggle('active', ids[i] === tabId);
                });
                document.querySelectorAll('.tab-panel').forEach(p => {
                    p.classList.toggle('active', p.id === 'tab-' + tabId);
                });
            };

            const err = new URLSearchParams(window.location.search).get('error');
            if (err === 'passwords_no_coinciden' || err === 'password_incorrecto')
                showTab('password');

            const validarPasswords = () => {
                const n = document.getElementById('passwordNuevo').value;
                const c = document.getElementById('passwordConfirm').value;
                if (n !== c) {
                    alert('Las contraseñas nuevas no coinciden.');
                    return false;
                }
                return true;
            };
        </script>
    </body>
</html>
