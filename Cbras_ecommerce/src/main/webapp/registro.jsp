<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Registro</title>
        <link rel="stylesheet" href="styles/registro.css">
    </head>
    <body>
        <div class="reg-box">
            <div class="reg-logo"> Cbras+</div>
            <h2>Crear Cuenta</h2>

            <% if ("datos".equals(request.getParameter("error"))) { %>
            <div class="alert alert-danger">Error al registrar. El correo puede estar en uso o los datos son inválidos.</div>
            <% }%>

            <form action="Usuario" method="POST">
                <input type="hidden" name="accion" value="registrar">

                <div class="form-group">
                    <label for="fullname">Nombre completo *</label>
                    <input type="text" id="fullname" name="fullname" class="form-control" required placeholder="Ej: Juan García">
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label for="email">Correo electrónico *</label>
                        <input type="email" id="email" name="email" class="form-control" required placeholder="tucorreo@email.com">
                    </div>
                    <div class="form-group">
                        <label for="telefono">Teléfono *</label>
                        <input type="tel" id="telefono" name="telefono" class="form-control" required placeholder="6441234567">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label for="password">Contraseña *</label>
                        <input type="password" id="password" name="password" class="form-control" required placeholder="Mínimo 6 caracteres" minlength="6">
                    </div>
                    <div class="form-group">
                        <label for="confirm">Confirmar contraseña *</label>
                        <input type="password" id="confirm" name="confirm" class="form-control" required placeholder="Repite tu contraseña">
                    </div>
                </div>

                <fieldset style="border:1px solid #e5e7eb; border-radius:8px; padding:1rem; margin-bottom:1rem;">
                    <legend style="font-weight:600; font-size:0.9rem; padding: 0 0.5rem; color:#000000;"> Dirección de envío</legend>
                    <div class="form-group">
                        <label for="calle">Calle y número *</label>
                        <input type="text" id="calle" name="calle" class="form-control" required placeholder="Ej: Blvd. Hidalgo 123">
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="ciudad">Ciudad *</label>
                            <input type="text" id="ciudad" name="ciudad" class="form-control" required placeholder="Cd. Obregón">
                        </div>
                        <div class="form-group">
                            <label for="estado_dir">Estado *</label>
                            <input type="text" id="estado_dir" name="estado_dir" class="form-control" required placeholder="Sonora">
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="cp">Código Postal *</label>
                        <input type="text" id="cp" name="cp" class="form-control" required placeholder="85000" maxlength="5">
                    </div>
                </fieldset>

                <button type="submit" class="btn btn-primary" style="width:100%;" id="btnRegistrar">Crear Cuenta</button>
            </form>
            <p style="text-align:center; margin-top:1rem; font-size:0.9rem; color:#6b7280;">
                    ¿Ya tienes cuenta? <a href="login.jsp" style="color:#000000; font-weight:600;">Inicia sesión</a>
            </p>
        </div>
        <script>
            document.querySelector('form').addEventListener('submit', function (e) {
                const pass = document.getElementById('password').value;
                const conf = document.getElementById('confirm').value;
                if (pass !== conf) {
                    e.preventDefault();
                    alert('Las contraseñas no coinciden.');
                }
            });
        </script>
    </body>
</html>
