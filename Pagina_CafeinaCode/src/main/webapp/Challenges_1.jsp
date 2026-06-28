<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Challenges 1 - Cafeína Code</title>
        <link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="css/Challenges_1.css">
    </head>
    <body>
        <div class="menu">
            <img src="imagenes/logo_cafeina_code.png" class="logo">
            <a href="Inicio.jsp">Inicio</a>
            <a href="lecciones">Guía</a>
            <a href="Challenges.jsp" class="activo">Challenges</a>
            <a href="Mascotas.jsp">Mascota</a>
            <a href="Perfil.jsp">Perfil</a>
        </div>

        <div class="contenedor">
            <div class="reto">
                <h3 id="tituloReto">Desafío Java Aleatorio</h3>
                <button type="button" class="btn-refrescar" onclick="cargarEjercicioAleatorio()">
                    ↻ OTRO EJERCICIO
                </button>

                <!-- Enunciado del ejercicio — nunca se pisa -->
                <p id="descripcionEjercicio">Conectando con la base de datos... ☕</p>

                <!-- Alerta: campo vacío -->
                <div id="alertaCodigo" class="alerta-codigo">
                    ⚠ ¡Espera! Debes escribir tu código antes de enviar. ☕
                </div>

                <!-- Alerta: intentó salir antes de ver la retroalimentación -->
                <div id="alertaEspera" class="alerta-codigo alerta-espera">
                    ⏳ ¡Calma! Aún no ves tu retroalimentación. Espera un momento...
                </div>

                <textarea id="codigoUsuario" placeholder="Escribe tu código Java aquí..."></textarea>

                <!-- Retroalimentación de la IA — aparece debajo del textarea -->
                <div id="retroalimentacion" class="retroalimentacion-box"></div>
            </div>

            <button class="boton-contenedor" onclick="enviarRespuesta()">
                <img src="imagenes/Boton_Naranja.png" class="boton">
                <span class="texto-boton">ENVIAR</span>
            </button>

            <!-- Botón terminar — ahora usa intentarTerminar() -->
            <div id="btn-siguiente-wrapper" class="btn-siguiente-wrapper" style="display:none;">
                <p class="siguiente-texto">¿Listo para terminar?</p>
                <button id="btnTerminar" class="btn-siguiente" onclick="intentarTerminar()">
                    Finalizar Challenges ➜
                </button>
            </div>
        </div>

        <div id="overlayResumen" class="overlay-resumen">
            <div class="resumen-panel">
                <div class="resumen-header">
                    <span class="resumen-titulo">★ RESUMEN DE SESIÓN ★</span>
                </div>

                <div id="listaResumen" class="resumen-lista">
                    <!-- Se llena por JS -->
                </div>

                <div id="totalResumen" class="resumen-total">
                    <!-- Se llena por JS -->
                </div>

                <div class="resumen-botones">
                    <button class="btn-resumen btn-continuar" onclick="cerrarResumenYContinuar()">
                        ↻ SEGUIR PRACTICANDO
                    </button>
                    <button class="btn-resumen btn-salir" onclick="cerrarResumenYSalir()">
                        SALIR ➜
                    </button>
                </div>
            </div>
        </div>

        <img src="imagenes/Gif_Gary.gif" class="gary">
        <div class="footer">
            Aviso de privacidad | @2026 Cafeína Code
        </div>

        <script src="js/MascotasJS.js"></script>
        <script src="js/ChallengesJS.js"></script>
        <script src="js/mascota-caminando.js"></script>
    </body>
</html>
