<%@page import="com.mycompany.cbras_ecommerce.util.JwtHelper"%>
<%@page import="com.mycompany.cbras_ecommerce.modelo.Direccion"%>
<%@page import="com.mycompany.cbras_ecommerce.persistencia.UsuarioDAO"%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String _token = null;
    if (request.getCookies() != null) {
        for (jakarta.servlet.http.Cookie _c : request.getCookies()) {
            if ("jwt".equals(_c.getName())) {
                _token = _c.getValue();
                break;
            }
        }
    }
    if (!JwtHelper.isAuthenticated(request)) {
        response.sendRedirect("login.jsp?error=sesion_requerida");
        return;
    }

    int idUsuario = JwtHelper.getIdUsuario(request);
    String nombreUsuario = JwtHelper.getNombre(request);

    UsuarioDAO uDAO = new UsuarioDAO();
    Direccion dir = uDAO.obtenerDireccionPorUsuario(idUsuario);
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Proceso de Compra</title>
        <link rel="stylesheet" href="styles/compra.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Proceso de Compra</h1>

                <%-- Req. 4.1 + 4.2: Selección de dirección, método de pago y confirmación --%>
                <form action="Pedido" method="POST" id="formCompra">
                    <input type="hidden" name="accion" value="finalizar_compra">
                    <input type="hidden" name="idDireccion" id="hiddenIdDireccion"
                           value="<%= dir != null ? dir.getIdDireccion() : 0%>">
                    <input type="hidden" name="metodoPago" id="hiddenMetodoPago" value="Tarjeta">

                    <div class="checkout-grid">
                        <div>
                            <div class="card">
                                <div class="step-header">
                                    <span class="step-number">1</span> Dirección de Envío
                                </div>
                                <% if (dir != null) {%>
                                <div style="background:#d9d9d9; border-radius:8px; padding:1rem; border-left:4px solid #000000;">
                                    <p><strong> <%= nombreUsuario%></strong></p>
                                    <p> <%= dir.getCalle()%></p>
                                    <p> <%= dir.getCiudad()%>, <%= dir.getEstado()%> <%= dir.getCodigoPostal()%></p>
                                </div>
                                <a href="perfil.jsp" style="font-size:0.85rem; color:#000000; margin-top:0.5rem; display:inline-block;">
                                    Cambiar dirección
                                </a>
                                <% } else { %>
                                <div class="alert alert-warning">
                                    No tienes una dirección registrada.
                                    <a href="perfil.jsp" style="color:#8b5cf6; font-weight:600;">Agrega una aquí →</a>
                                </div>
                                <% }%>
                            </div>

                            <div class="card">
                                <div class="step-header">
                                    <span class="step-number">2</span> Método de Pago
                                </div>

                                <label class="payment-option" id="opt-tarjeta">
                                    <input type="radio" name="metodo" value="Tarjeta" checked
                                           onchange="seleccionarPago('Tarjeta')">
                                    <span style="font-size:1.5rem;"></span>
                                    <div>
                                        <div style="font-weight:600;">Tarjeta de crédito / débito</div>
                                        <div style="font-size:0.8rem; color:#6b7280;">Visa, Mastercard, American Express</div>
                                    </div>
                                </label>
                                <div class="card-fields show" id="camposTarjeta">
                                    <div class="form-group">
                                        <label for="numTarjeta">Número de tarjeta</label>
                                        <input type="text" id="numTarjeta" class="form-control"
                                               placeholder="1234 5678 9012 3456" maxlength="19"
                                               oninput="formatearTarjeta(this)">
                                    </div>
                                    <div style="display:grid; grid-template-columns:1fr 1fr; gap:1rem;">
                                        <div class="form-group">
                                            <label for="expDate">Fecha de vencimiento</label>
                                            <input type="text" id="expDate" class="form-control"
                                                   placeholder="MM/AA" maxlength="5"
                                                   oninput="formatearFecha(this)">
                                        </div>
                                        <div class="form-group">
                                            <label for="cvv">CVV</label>
                                            <input type="text" id="cvv" class="form-control"
                                                   placeholder="123" maxlength="3">
                                        </div>
                                    </div>
                                    <div class="form-group">
                                        <label for="titular">Nombre del titular</label>
                                        <input type="text" id="titular" class="form-control"
                                               placeholder="Nombre como aparece en la tarjeta">
                                    </div>
                                </div>

                                <label class="payment-option" id="opt-transferencia">
                                    <input type="radio" name="metodo" value="Transferencia"
                                           onchange="seleccionarPago('Transferencia')">
                                    <span style="font-size:1.5rem;"></span>
                                    <div>
                                        <div style="font-weight:600;">Transferencia bancaria</div>
                                        <div style="font-size:0.8rem; color:#6b7280;">SPEI / depósito bancario</div>
                                    </div>
                                </label>

                                <label class="payment-option" id="opt-entrega">
                                    <input type="radio" name="metodo" value="ContraEntrega"
                                           onchange="seleccionarPago('ContraEntrega')">
                                    <span style="font-size:1.5rem;"></span>
                                    <div>
                                        <div style="font-weight:600;">Contra entrega</div>
                                        <div style="font-size:0.8rem; color:#6b7280;">Paga al recibir tu pedido</div>
                                    </div>
                                </label>
                            </div>

                            <div class="card">
                                <div class="step-header">
                                    <span class="step-number">3</span> Confirmar Pedido
                                </div>
                                <p style="color:#6b7280; font-size:0.9rem; margin-bottom:1rem;">
                                    Revisa el resumen y haz clic en <strong>Confirmar Compra</strong> para finalizar.
                                </p>
                                <label style="display:flex; align-items:center; gap:0.5rem; font-size:0.9rem; cursor:pointer;">
                                    <input type="checkbox" id="aceptaTerminos" required>
                                    Acepto los términos y condiciones de compra
                                </label>
                            </div>
                        </div>

                        <div>
                            <div class="card" style="position:sticky; top:80px;">
                                <h2 style="font-size:1.1rem; margin-bottom:1rem;">Resumen del Pedido</h2>
                                <div id="resumenItems">
                                    <p style="color:#9ca3af; font-size:0.85rem;">Cargando productos...</p>
                                </div>
                                <div style="border-top:2px solid #e5e7eb; margin-top:0.75rem; padding-top:0.75rem;">
                                    <div class="resumen-total">
                                        <span>Total</span>
                                        <span id="resumenTotal">$0.00</span>
                                    </div>
                                </div>
                                <button type="submit" class="btn btn-primary" style="width:100%; margin-top:1.5rem; font-size:1rem; padding:0.75rem;"
                                        id="btnConfirmar" onclick="return validarCompra()">
                                    Confirmar Compra
                                </button>
                                <a href="carrito.jsp" class="btn btn-outline" style="width:100%; margin-top:0.5rem; text-align:center;">
                                    ← Volver al carrito
                                </a>
                            </div>
                        </div>
                    </div>
                </form>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>

        <script>
            var BASE_URL = window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/') + 1);
            const cargarResumen = async () => {
                try {
                    const res = await fetch('Carrito');
                    if (res.status === 401) {
                        window.location.href = 'login.jsp?error=sesion_requerida';
                        return;
                    }
                    const items = await res.json();

                    if (items.length === 0) {
                        document.getElementById('resumenItems').innerHTML = '<p style="color:#ef4444;">Tu carrito está vacío.</p>';
                        document.getElementById('btnConfirmar').disabled = true;
                        return;
                    }

                    let html = '';
                    let total = 0;
                    items.forEach(it => {
                        total += it.subtotal;
                        html += `<div class="resumen-item">
                        <span>${it.nombre} x${it.cantidad}</span>
                        <span>$${it.subtotal.toFixed(2)}</span>
                    </div>`;
                    });
                    document.getElementById('resumenItems').innerHTML = html;
                    document.getElementById('resumenTotal').textContent = '$' + total.toFixed(2);
                } catch (e) {
                    console.error(e);
                }
            };

            const seleccionarPago = (metodo) => {
                document.getElementById('hiddenMetodoPago').value = metodo;
                const camposTarjeta = document.getElementById('camposTarjeta');
                camposTarjeta.classList.toggle('show', metodo === 'Tarjeta');
                ['tarjeta', 'transferencia', 'entrega'].forEach(id => {
                    const el = document.getElementById('opt-' + id);
                    if (el)
                        el.style.borderColor = '#e5e7eb';
                });
                const mapa = {Tarjeta: 'tarjeta', Transferencia: 'transferencia', ContraEntrega: 'entrega'};
                const target = document.getElementById('opt-' + mapa[metodo]);
                if (target)
                    target.style.borderColor = '#8b5cf6';
            };

            const validarCompra = () => {
                const metodo = document.getElementById('hiddenMetodoPago').value;
                const acepta = document.getElementById('aceptaTerminos').checked;

                if (!acepta) {
                    alert('Debes aceptar los términos y condiciones.');
                    return false;
                }

                if (metodo === 'Tarjeta') {
                    const num = document.getElementById('numTarjeta').value.replace(/\s/g, '');
                    const exp = document.getElementById('expDate').value;
                    const cvv = document.getElementById('cvv').value;
                    const tit = document.getElementById('titular').value;

                    if (num.length < 16 || !/^\d+$/.test(num)) {
                        alert('Número de tarjeta inválido. Debe tener 16 dígitos.');
                        return false;
                    }
                    if (!/^\d{2}\/\d{2}$/.test(exp)) {
                        alert('Fecha de vencimiento inválida. Formato: MM/AA');
                        return false;
                    }
                    if (cvv.length < 3 || !/^\d+$/.test(cvv)) {
                        alert('CVV inválido. Debe tener 3 dígitos.');
                        return false;
                    }
                    if (tit.trim().length < 3) {
                        alert('Ingresa el nombre del titular de la tarjeta.');
                        return false;
                    }
                }

                return confirm('¿Confirmas tu pedido por ' + document.getElementById('resumenTotal').textContent + '?');
            };

            const formatearTarjeta = (input) => {
                let v = input.value.replace(/\D/g, '').substring(0, 16);
                input.value = v.replace(/(.{4})/g, '$1 ').trim();
            };

            const formatearFecha = (input) => {
                let v = input.value.replace(/\D/g, '').substring(0, 4);
                if (v.length >= 2)
                    v = v.substring(0, 2) + '/' + v.substring(2);
                input.value = v;
            };

            cargarResumen();
            seleccionarPago('Tarjeta');
        </script>
    </body>
</html>
