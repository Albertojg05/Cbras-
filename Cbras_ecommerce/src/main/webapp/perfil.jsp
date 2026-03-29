<%-- 
    Document   : perfil
    Created on : 29 mar 2026, 11:48:54 a.m.
    Author     : Alberto Jimenez
--%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Direccion"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Usuario"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    Usuario user = (Usuario) session.getAttribute("usuarioLogueado");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    UsuarioDAO uDao = new UsuarioDAO();
    Direccion dir = uDao.obtenerDireccionPorUsuario(user.getId());
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Cbras+ | Mi Cuenta</title>
        <link rel="stylesheet" href="styles/perfil.css">
    </head>

    <body>
        <div class="container">
            <header class="top-header">
                <%@include file="./jspf/header.jspf"%>
            </header>

            <aside class="sidebar">
                <%@include file="./jspf/sidebar.jspf" %>
            </aside>

            <main class="main-content">
                <h1>Mi cuenta</h1>

                <div class="user-profile-header">
                    <img src="https://www.pngall.com/wp-content/uploads/5/User-Profile-PNG-Free-Download.png" alt="Usuario">
                    <div class="user-info-text">
                        <%-- Datos dinámicos del encabezado --%>
                        <h2><%= user.getNombre()%></h2>
                        <p><%= user.getCorreo()%></p>
                    </div>
                </div>

                <div class="profile-card">
                    <%-- 3. Configurar Formulario: Action a Usuario y método POST --%>
                    <form action="Usuario" method="POST">
                        <input type="hidden" name="accion" value="actualizar_perfil">
                        <input type="hidden" name="idUsuario" value="<%= user.getId()%>">

                        <div class="form-grid">
                            <div class="form-group">
                                <label for="fullname">Nombre completo</label>
                                <%-- Agregamos name="fullname" y el valor real --%>
                                <input type="text" name="fullname" id="fullname" class="form-input" value="<%= user.getNombre()%>" required>
                            </div>

                            <div class="form-group">
                                <label for="email">Correo Electrónico</label>
                                <%-- El correo es solo lectura por seguridad --%>
                                <input type="email" name="email" id="email" class="form-input" value="<%= user.getCorreo()%>" readonly>
                            </div>

                            <%-- 4. Campos desglosados para la tabla DIRECCIONES --%>
                            <div class="form-group">
                                <label for="calle">Calle y Número</label>
                                <input type="text" name="calle" id="calle" class="form-input" 
                                       value="<%= (dir != null) ? dir.getCalle() : ""%>" required>
                            </div>

                            <div class="form-group">
                                <label for="ciudad">Ciudad</label>
                                <input type="text" name="ciudad" id="ciudad" class="form-input" 
                                       value="<%= (dir != null) ? dir.getCiudad() : ""%>" required>
                            </div>

                            <div class="form-group">
                                <label for="estado_dir">Estado</label>
                                <input type="text" name="estado_dir" id="estado_dir" class="form-input" 
                                       value="<%= (dir != null) ? dir.getEstado() : ""%>" required>
                            </div>

                            <div class="form-group">
                                <label for="cp">Código Postal</label>
                                <input type="text" name="cp" id="cp" class="form-input" 
                                       value="<%= (dir != null) ? dir.getCodigoPostal() : ""%>" required>
                            </div>
                        </div>

                        <div class="button-container">
                            <button type="submit" class="btn-save">Guardar Cambios</button>
                        </div>
                    </form>
                </div>
            </main>

            <footer class="footer">
                <%@include file="./jspf/footer.jspf"%>
            </footer>
        </div>
    </body>
</html>
