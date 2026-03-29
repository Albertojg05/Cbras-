<%-- 
    Document   : registro
    Created on : 29 mar 2026, 11:29:31 a.m.
    Author     : Alberto Jimenez
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Cbras+ | Registro</title>
        <link rel="stylesheet" href="styles/registro.css">
    </head>

    <body>

        <div class="container">

            <header class="top-header">
                <%@include  file="./jspf/header.jspf"%>
            </header>

            <aside class="sidebar">
                <%@include file="./jspf/sidebar.jspf" %>
            </aside>

            <main class="main-content">
                <h1>Registro</h1>

                <div class="register-form-container">
                    <form action="Usuario" method="POST">

                        <input type="hidden" name="accion" value="registrar">

                        <div class="form-group">
                            <label for="fullname">Nombre completo</label>
                            <input type="text" name="fullname" id="fullname" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="email">Correo Electrónico</label>
                            <input type="email" name="email" id="email" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="password">Contraseña</label>
                            <input type="password" name="password" id="password" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="confirm-password">Confirmar contraseña</label>
                            <input type="password" id="confirm-password" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="calle">Calle y Número</label>
                            <input type="text" name="calle" id="calle" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="ciudad">Ciudad</label>
                            <input type="text" name="ciudad" id="ciudad" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="estado_dir">Estado</label>
                            <input type="text" name="estado_dir" id="estado_dir" class="form-input" required>
                        </div>

                        <div class="form-group">
                            <label for="cp">Código Postal</label>
                            <input type="text" name="cp" id="cp" class="form-input" required>
                        </div>

                        <button type="submit" class="btn-register">Registrarse</button>

                        <a href="login.jsp" class="back-link">Volver</a>
                    </form>
                </div>
            </main>

            <footer class="footer">
                <%@include file="./jspf/footer.jspf"%>
            </footer>
        </div>

    </body>
</html>
