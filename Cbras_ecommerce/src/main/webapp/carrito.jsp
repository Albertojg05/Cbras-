<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Cbras+ | Mi Carrito</title>
        <link rel="stylesheet" href="styles/carrito.css">
    </head>
    <body>
        <div class="container">
            <header class="top-header"><%@include file="./jspf/header.jspf"%></header>
            <aside class="sidebar"><%@include file="./jspf/sidebar.jspf"%></aside>
            <main class="main-content">
                <h1 class="page-title">Mi Carrito</h1>

                <% if ("compra".equals(request.getParameter("error"))) { %>
                <div class="alert alert-danger">Error al procesar la compra. Intenta de nuevo.</div>
                <% }%>

                <div class="carrito-container">
                    <div>
                        <div id="carritoItems"><p>Cargando carrito...</p></div>
                    </div>

                    <div class="summary-card">
                        <h2 style="font-size:1.1rem; margin-bottom:1rem;">Resumen del Pedido</h2>
                        <div class="summary-row">
                            <span>Subtotal</span>
                            <span id="subtotal">$0.00</span>
                        </div>
                        <div class="summary-row">
                            <span>Envío</span>
                            <span>$0.00</span>
                        </div>
                        <div class="summary-row summary-total">
                            <span>Total</span>
                            <span id="total">$0.00</span>
                        </div>
                        <a href="compra.jsp" class="btn btn-primary" style="width:100%; margin-top:1rem; text-align:center;" id="btnCheckout">
                            Proceder al Pago →
                        </a>
                        <a href="catalogo.jsp" class="btn btn-outline" style="width:100%; margin-top:.5rem; text-align:center;">
                            Seguir comprando
                        </a>
                    </div>
                </div>
            </main>
            <footer class="footer"><%@include file="./jspf/footer.jspf"%></footer>
        </div>
        <script>
            var BASE_URL = window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/') + 1);
            let carritoData = [];

            const cargarCarrito = async () => {
                try {
                    const res = await fetch('Carrito');
                    if (res.status === 401) {
                        window.location.href = 'login.jsp?error=sesion_requerida';
                        return;
                    }
                    carritoData = await res.json();
                    renderCarrito();
                } catch (e) {
                    document.getElementById('carritoItems').innerHTML = '<div class="alert alert-danger">Error al cargar el carrito.</div>';
                }
            };

            const renderCarrito = () => {
                const container = document.getElementById('carritoItems');
                if (carritoData.length === 0) {
                    container.innerHTML =
                            '<div style="text-align:center; padding:3rem; color:#9ca3af;">' +
                            '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="#d1d5db" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" style="margin-bottom:1rem; display:block; margin:0 auto 1rem;">' +
                            '<circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/>' +
                            '<path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>' +
                            '</svg>' +
                            '<h3 style="margin-bottom:.75rem; color:#374151;">Tu carrito est\u00e1 vac\u00edo</h3>' +
                            '<a href="catalogo.jsp" class="btn btn-primary" style="margin-top:.5rem;">Ver cat\u00e1logo</a>' +
                            '</div>';
                    actualizarTotales();
                    return;
                }
                var html = '';
                carritoData.forEach(function (item) {
                    var trashIcon = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/><path d="M10 11v6"/><path d="M14 11v6"/><path d="M9 6V4h6v2"/></svg>';
                    html +=
                            '<div class="item-row" id="item-' + item.idCarrito + '">' +
                            '<img src="' + (item.imagen || 'https://via.placeholder.com/70') + '" alt="' + item.nombre + '" onerror="this.src=\'https://via.placeholder.com/70\'">' +
                            '<div class="item-info">' +
                            '<div class="item-name">' + item.nombre + '</div>' +
                            '<div class="item-price">$' + item.precio.toFixed(2) + ' c/u</div>' +
                            '</div>' +
                            '<div class="qty-ctrl">' +
                            '<button class="qty-btn" onclick="cambiarCantidad(' + item.idCarrito + ', ' + (item.cantidad - 1) + ')">\u2212</button>' +
                            '<span class="qty-val">' + item.cantidad + '</span>' +
                            '<button class="qty-btn" onclick="cambiarCantidad(' + item.idCarrito + ', ' + (item.cantidad + 1) + ')">+</button>' +
                            '</div>' +
                            '<div style="font-weight:700; min-width:70px; text-align:right; color:#000000;">$' + item.subtotal.toFixed(2) + '</div>' +
                            '<button onclick="eliminarItem(' + item.idCarrito + ')" style="background:none; border:none; color:#ef4444; cursor:pointer; padding:.25rem;" title="Eliminar">' + trashIcon + '</button>' +
                            '</div>';
                });
                container.innerHTML = html;
                actualizarTotales();
            };
            const actualizarTotales = () => {
                const total = carritoData.reduce((acc, it) => acc + it.subtotal, 0);
                document.getElementById('subtotal').textContent = '$' + total.toFixed(2);
                document.getElementById('total').textContent = '$' + total.toFixed(2);
            };

            const cambiarCantidad = async (idCarrito, nuevaCantidad) => {
                const params = new URLSearchParams();
                params.append('accion', 'actualizar');
                params.append('idCarrito', idCarrito);
                params.append('cantidad', nuevaCantidad);
                const res = await fetch('Carrito', {method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: params.toString()});
                const data = await res.json();
                if (data.exito)
                    await cargarCarrito();
            };

            const eliminarItem = async (idCarrito) => {
                const params = new URLSearchParams();
                params.append('accion', 'eliminar');
                params.append('idCarrito', idCarrito);
                const res = await fetch('Carrito', {method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: params.toString()});
                const data = await res.json();
                if (data.exito)
                    await cargarCarrito();
            };

            cargarCarrito();
        </script>
    </body>
</html>
