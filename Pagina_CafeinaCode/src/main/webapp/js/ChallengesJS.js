/*
 * ChallengesJS.js - Lógica para carga de ejercicios aleatorios, racha y resumen
 */

let ejercicioActual = { id: null, texto: "" };
let historialSesion = [];
let esperandoRetro  = false;

const PLANTILLA_JAVA =
`public class Solucion {
    public static void main(String[] args) {
        // Escribe tu código aquí
        
    }
}`;


window.onload = function () {
    cargarEjercicioAleatorio();

    var nombre = localStorage.getItem("nombreMascota");
    if (nombre && document.getElementById("nombreMascotaDisplay")) {
        document.getElementById("nombreMascotaDisplay").innerText = nombre;
    }

    actualizarPantallaRacha();
};


function cargarEjercicioAleatorio() {
    var contenedor = document.getElementById("descripcionEjercicio");
    var retro      = document.getElementById("retroalimentacion");
    if (!contenedor) return;
    contenedor.innerText = "Cargando desafío...";

    // Limpiar retroalimentación anterior al cargar nuevo ejercicio
    if (retro) {
        retro.innerText = "";
        retro.className = "retroalimentacion-box";
    }

    // Ocultar botón terminar al cargar nuevo ejercicio
    var wrapper = document.getElementById("btn-siguiente-wrapper");
    if (wrapper) wrapper.style.display = "none";

    fetch('/Pagina_CafeinaCode/obtenerEjercicio')
        .then(function (response) {
            if (!response.ok) throw new Error("Error en la respuesta del servidor");
            return response.json();
        })
        .then(function (data) {
            ejercicioActual.id    = data.id;
            ejercicioActual.texto = data.ejercicio;
            contenedor.innerText  = data.ejercicio;

            // Poner plantilla Java en el textarea (siempre al cargar ejercicio)
            var ta = document.getElementById("codigoUsuario");
            if (ta) {
                ta.value = PLANTILLA_JAVA;
                // Dejar el cursor dentro del main, en la línea del comentario
                var pos = ta.value.indexOf("// Escribe tu código aquí");
                if (pos !== -1) {
                    ta.focus();
                    ta.setSelectionRange(pos, pos);
                }
            }

            esperandoRetro = false;
        })
        .catch(function (error) {
            console.error('Error:', error);
            contenedor.innerText = "Error al cargar el ejercicio. ¿Iniciaste el servidor?";
        });
}

function mostrarAlertaCodigo() {
    var alerta = document.getElementById("alertaCodigo");
    if (!alerta) return;
    alerta.classList.add("visible");
    setTimeout(function () { alerta.classList.remove("visible"); }, 3000);
}

function mostrarAlertaEspera() {
    var alerta = document.getElementById("alertaEspera");
    if (!alerta) return;
    alerta.classList.add("visible");
    setTimeout(function () { alerta.classList.remove("visible"); }, 3500);
}

function enviarRespuesta() {
    var codigo     = document.getElementById("codigoUsuario").value;
    var retro      = document.getElementById("retroalimentacion");

    // Considerar vacío si solo tiene la plantilla sin modificar o está limpio
    var soloPlantilla = codigo.trim() === PLANTILLA_JAVA.trim();
    if (!codigo.trim() || soloPlantilla || !ejercicioActual.id) {
        mostrarAlertaCodigo();
        return;
    }

    // Bloquear salida mientras la IA evalúa
    esperandoRetro = true;
    setBloqueoBtnTerminar(true);

    // Mostrar mensaje de espera en el div de retroalimentación, NO en el ejercicio
    if (retro) {
        retro.innerText = "Espera, estamos evaluando tu respuesta... ☕";
        retro.className = "retroalimentacion-box retro-cargando";
    }

    var params = new URLSearchParams();
    params.append("codigo",      codigo);
    params.append("ejercicio",   ejercicioActual.texto);
    params.append("idEjercicio", ejercicioActual.id);

    fetch('/Pagina_CafeinaCode/evaluarRespuesta', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: params.toString()
    })
    .then(function (response) {
        if (!response.ok) throw new Error("Error en la respuesta del servidor");
        return response.json();
    })
    .then(function (data) {
        var retroTexto = data.retroalimentacion;

        // Determinar resultado
        var retroUpper = retroTexto.toUpperCase();
        var resultado  = "Incorrecto";
        var claseRetro = "retro-incorrecto";

        if (retroUpper.includes("PARCIALMENTE")) {
            resultado  = "Parcialmente correcto";
            claseRetro = "retro-parcial";
        } else if (retroUpper.startsWith("CORRECTO") || retroUpper.includes("CORRECTO")) {
            resultado  = "Correcto";
            claseRetro = "retro-correcto";
            aumentarRacha();
        }

        // Mostrar retroalimentación debajo del ejercicio, el ejercicio NO se toca
        if (retro) {
            retro.innerText = retroTexto;
            retro.className = "retroalimentacion-box " + claseRetro;
        }

        // Guardar en historial de sesión
        historialSesion.push({
            ejercicio:         ejercicioActual.texto,
            resultado:         resultado,
            retroalimentacion: retroTexto
        });

        // Contar respondidos en localStorage (para Challenges_2)
        var respondidos = parseInt(localStorage.getItem("challengesRespondidos") || 0);
        respondidos++;
        localStorage.setItem("challengesRespondidos", respondidos);

        // Mostrar botón terminar y desbloquear
        var wrapper = document.getElementById("btn-siguiente-wrapper");
        if (wrapper) wrapper.style.display = "block";

        esperandoRetro = false;
        setBloqueoBtnTerminar(false);
    })
    .catch(function (error) {
        console.error('Error:', error);
        if (retro) {
            retro.innerText = "Error al evaluar la respuesta. ¿Iniciaste el servidor?";
            retro.className = "retroalimentacion-box retro-incorrecto";
        }
        esperandoRetro = false;
        setBloqueoBtnTerminar(false);
    });
}

// ── BLOQUEO DEL BOTÓN TERMINAR ────────────────────────────────────────────────

function setBloqueoBtnTerminar(bloqueado) {
    var btn = document.getElementById("btnTerminar");
    if (!btn) return;
    if (bloqueado) {
        btn.classList.add("btn-bloqueado");
        btn.disabled = true;
    } else {
        btn.classList.remove("btn-bloqueado");
        btn.disabled = false;
    }
}

function intentarTerminar() {
    if (esperandoRetro) {
        mostrarAlertaEspera();
        return;
    }
    mostrarResumen();
}

function aumentarRacha() {
    var racha = parseInt(localStorage.getItem("rachaDias") || 0);
    racha++;
    localStorage.setItem("rachaDias", racha);
    actualizarPantallaRacha();
}

function actualizarPantallaRacha() {
    var elementoRacha = document.getElementById("contadorRacha");
    if (elementoRacha) {
        elementoRacha.innerText = localStorage.getItem("rachaDias") || 0;
    }
}

// ── PANTALLA DE RESUMEN ───────────────────────────────────────────────────────

function mostrarResumen() {
    var overlay = document.getElementById("overlayResumen");
    var lista   = document.getElementById("listaResumen");
    var total   = document.getElementById("totalResumen");
    if (!overlay || !lista || !total) {
        window.location.href = "Challenges_2.jsp";
        return;
    }

    lista.innerHTML = "";

    if (historialSesion.length === 0) {
        lista.innerHTML = '<p class="resumen-vacio">No respondiste ningún ejercicio esta sesión.</p>';
    } else {
        historialSesion.forEach(function (item, index) {
            var clase = item.resultado === "Correcto"
                ? "resumen-correcto"
                : item.resultado === "Parcialmente correcto"
                    ? "resumen-parcial"
                    : "resumen-incorrecto";

            var icono = item.resultado === "Correcto"
                ? "✅"
                : item.resultado === "Parcialmente correcto"
                    ? "⚡"
                    : "❌";

            var tarjeta = document.createElement("div");
            tarjeta.className = "resumen-tarjeta " + clase;
            tarjeta.innerHTML =
                '<div class="resumen-numero">EJERCICIO ' + (index + 1) + '</div>' +
                '<div class="resumen-resultado-label">' + icono + ' ' + item.resultado.toUpperCase() + '</div>' +
                '<div class="resumen-ejercicio-texto">' + item.ejercicio + '</div>' +
                '<div class="resumen-retro-texto">' + item.retroalimentacion + '</div>';

            lista.appendChild(tarjeta);
        });
    }

    var correctos   = historialSesion.filter(function (i) { return i.resultado === "Correcto"; }).length;
    var parciales   = historialSesion.filter(function (i) { return i.resultado === "Parcialmente correcto"; }).length;
    var incorrectos = historialSesion.filter(function (i) { return i.resultado === "Incorrecto"; }).length;

    total.innerHTML =
        '<span class="total-num">' + historialSesion.length + '</span> ' +
        'ejercicio' + (historialSesion.length !== 1 ? 's' : '') + ' realizados &nbsp;·&nbsp; ' +
        '<span class="total-correcto">✅ ' + correctos + ' correctos</span> &nbsp;' +
        '<span class="total-parcial">⚡ ' + parciales + ' parciales</span> &nbsp;' +
        '<span class="total-incorrecto">❌ ' + incorrectos + ' incorrectos</span>';

    overlay.classList.add("visible");
}

function cerrarResumenYSalir() {
    window.location.href = "Challenges_2.jsp";
}

function cerrarResumenYContinuar() {
    var overlay = document.getElementById("overlayResumen");
    if (overlay) overlay.classList.remove("visible");

    var wrapper = document.getElementById("btn-siguiente-wrapper");
    if (wrapper) wrapper.style.display = "none";

    cargarEjercicioAleatorio();
}