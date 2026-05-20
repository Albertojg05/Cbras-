<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Iniciar Sesión</title>
        <link rel="stylesheet" href="styles/login.css">
    </head>
    <body>
        <div class="login-box">
            <div class="login-logo"> Cbras+</div>
            <h2>Iniciar Sesión</h2>

            <% if ("sesion_requerida".equals(request.getParameter("error"))) { %>
            <div class="alert alert-warning">Debes iniciar sesión para continuar.</div>
            <% } else if ("acceso_denegado".equals(request.getParameter("error"))) { %>
            <div class="alert alert-danger">Acceso denegado. Se requieren permisos de administrador.</div>
            <% } else if ("sesion_expirada".equals(request.getParameter("error"))) { %>
            <div class="alert alert-warning">Tu sesión ha expirado. Por favor inicia sesión de nuevo.</div>
            <% } %>
            <% if ("true".equals(request.getParameter("logout"))) { %>
            <div class="alert alert-success">Sesión cerrada correctamente.</div>
            <% } %>
            <% if ("exito".equals(request.getParameter("registro"))) { %>
            <div class="alert alert-success">¡Registro exitoso! Ya puedes iniciar sesión.</div>
            <% } %>
            <% if (request.getAttribute("error") != null) {%>
            <div class="alert alert-danger"><%= request.getAttribute("error")%></div>
            <% }%>

            <form action="Login" method="POST">
                <div class="form-group">
                    <label for="correo">Correo electrónico</label>
                    <input type="email" id="correo" name="correo" class="form-control" required placeholder="tucorreo@email.com">
                </div>
                <div class="form-group">
                    <label for="password">Contraseña</label>
                    <input type="password" id="password" name="password" class="form-control" required placeholder="••••••••">
                </div>
                <button type="submit" class="btn btn-primary" style="width:100%; margin-top:0.5rem;">Iniciar Sesión</button>
            </form>
            <p style="text-align:center; margin-top:1.2rem; font-size:0.9rem; color:#6b7280;">
                ¿No tienes cuenta? <a href="registro.jsp" style="color:#000000; font-weight:600;">Regístrate aquí</a>
            </p>
        </div>
    </body>
</html>
