<%-- 
    Document   : Perfil
    Created on : 7 may 2026, 18:42:59
    Author     : alber
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (request.getAttribute("miPerfil") == null) {
        response.sendRedirect("PerfilServlet");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Perfil</title>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/Perfil.css">
    </head>
    <body>
        <div class="menu">
            <img src="${pageContext.request.contextPath}/imagenes/logo_cafeina_code.png" class="logo">
            <a href="${pageContext.request.contextPath}/Inicio.jsp">Inicio</a>
            <a href="${pageContext.request.contextPath}/lecciones.jsp">Guía</a>
            <a href="${pageContext.request.contextPath}/Challenges.jsp">Challenges</a>
            <a href="${pageContext.request.contextPath}/Mascotas.jsp">Mascotas</a>
            <a href="${pageContext.request.contextPath}/PerfilServlet" class="activo">Perfil</a>
        </div>
                
        <%
            String msg = request.getParameter("msg");
            if (msg != null) {
                String mensajeAlerta = "";
                String colorAlerta = "#ff007f"; // Rosa neón para errores

                if (msg.equals("success")) {
                    mensajeAlerta = "¡Perfil actualizado correctamente!";
                    colorAlerta = "#00f0ff"; // Azul neón para éxito
                } else if (msg.equals("invalid_name")) {
                    mensajeAlerta = "Nombre inválido (Usa de 3 a 20 caracteres alfanuméricos).";
                } else if (msg.equals("invalid_country")) {
                    mensajeAlerta = "El país no puede contener números ni caracteres especiales.";
                } else if (msg.equals("country_is_city")) {
                    mensajeAlerta = "Por favor, introduce un País válido, no un Estado o Ciudad.";
                } else if (msg.equals("invalid_languages")) {
                    mensajeAlerta = "Los lenguajes conocidos no pueden contener números.";
                } else if (msg.equals("text_too_long")) {
                    mensajeAlerta = "Has superado el límite de caracteres en 'Sobre mí' o 'Redes'.";
                } else if (msg.equals("error")) {
                    mensajeAlerta = "Error interno al guardar en la base de datos.";
                }

                if (!mensajeAlerta.isEmpty()) {
        %>
                    <div style="background: rgba(0,0,0,0.8); border: 2px solid <%= colorAlerta %>; color: #fff; padding: 15px; text-align: center; font-family: inherit; margin: 20px auto; width: 80%; box-shadow: 0 0 10px <%= colorAlerta %>;">
                        <%= mensajeAlerta %>
                    </div>
        <%
                }
            }
        %>

        <div class="perfil_pantalla">
            <h1 class="titulo_seccion">Información básica</h1>
            <div class="perfil_layout">
                <div class="columna_foto">
                    <div class="foto_marco">
                        <img id="foto-avatar" 
                             src="${not empty miPerfil.fotoBase64 ? miPerfil.fotoBase64 : pageContext.request.contextPath.concat('/imagenes/usuario.png')}" 
                             class="foto_circular" 
                             alt="Perfil"
                             style="width: 150px; height: 150px; border-radius: 50%; object-fit: cover; border: 2px solid #ff007f;">
                    </div>
                    <br>
                    <button type="button" id="btn-editar" class="btn">Editar Perfil</button>
                    <button type="button" 
                            class="btn-perfil btn-outline" 
                            
                            onclick="location.href='${pageContext.request.contextPath}/index.jsp'">
                        Cerrar Sesión
                    </button>
                </div>
                
                <div class="columna_datos" id="vista-datos">
                    <p>Nombre de usuario: <span class="valor">${miPerfil.nombre}</span></p>
                    <p>Correo: <span class="valor">${miPerfil.correo}</span></p>
                    <p>Pais: <span class="valor">${miPerfil.pais}</span></p>
                    <p>Nivel en Java: <span class="valor">${miPerfil.nivel_del_curso}</span></p>
                    <p>Lenguajes conocidos: <span class="valor">${miPerfil.lenguajes_conocidos}</span></p>
                    <br>
                    <p>Progreso completado: <span class="valor">${miPerfil.progreso}</span></p>
                    <br>
                    <p>Sobre mi:</p>
                    <p class="valor">${miPerfil.sobre_mi}</p>
                    <br>
                    <p>Redes sociales: <span class="valor">${miPerfil.redes_sociales}</span></p>
                </div>

                <div class="columna_datos" id="formulario-edicion" style="display: none;">
                    <form action="${pageContext.request.contextPath}/EditarPerfilServlet" method="POST" enctype="multipart/form-data">

                        <p>Nombre de usuario: 
                            <input type="text" name="nombre" value="${miPerfil.nombre}" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 3px 8px; font-family: inherit;">
                        </p>

                        <p>Correo: <span class="valor" style="opacity: 0.6;">${miPerfil.correo} (No modificable)</span></p>
                        
                        <p>Nueva foto de perfil: 
                            <input type="file" name="fotoInput" accept="image/*" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 5px; font-family: inherit; cursor: pointer;">
                        </p>

                        <p>Pais: 
                            <input type="text" name="pais" value="${miPerfil.pais}" pattern="^[a-zA-ZÁéíóúÁÉÍÓÚñÑ ]+$" title="El país solo debe contener letras" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 3px 8px; font-family: inherit;">
                        </p>

                        <p>Nivel en Java: 
                            <select name="nivel_del_curso" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 3px 8px; font-family: inherit; cursor: pointer;">
                                <option value="Principiante" ${miPerfil.nivel_del_curso == 'Principiante' ? 'selected' : ''}>Principiante</option>
                                <option value="Intermedio" ${miPerfil.nivel_del_curso == 'Intermedio' ? 'selected' : ''}>Intermedio</option>
                                <option value="Avanzado" ${miPerfil.nivel_del_curso == 'Avanzado' ? 'selected' : ''}>Avanzado</option>
                            </select>
                        </p>

                        <p>Lenguajes conocidos: 
                            <input type="text" name="lenguajes_conocidos" value="${miPerfil.lenguajes_conocidos}" pattern="^([^0-9]*)$" title="No se permiten números en este campo" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 3px 8px; font-family: inherit; width: 70%;" placeholder="Ej. Java, C, SQL">
                        </p>

                        <p>Progreso completado: <span class="valor">${miPerfil.progreso}</span></p>
                        <br>

                        <p>Sobre mi:</p>
                        <textarea name="sobre_mi" rows="4" style="width: 100%; background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 8px; font-family: inherit; resize: none;">${miPerfil.sobre_mi}</textarea>
                        <br><br>

                        <p>Redes sociales: 
                            <input type="text" name="redes_sociales" value="${miPerfil.redes_sociales}" class="valor" style="background: rgba(0,0,0,0.5); border: 1px solid #ff007f; color: #fff; padding: 3px 8px; font-family: inherit; width: 80%;">
                        </p>
                        <br>

                        <button type="submit" class="btn_e" style="background: #00f0ff; color: #000; font-weight: bold;">Guardar Cambios</button>
                        <button type="button" id="btn-cancelar" class="btn_e" style="background: #ff007f; color: #fff; margin-left: 10px;">Cancelar</button>
                    </form>
                </div>
            </div>
        </div>

        <footer class="footer">
            Aviso de privacidad | @2025 Cafeína Code
        </footer>

        <script>
        // ==========================================
        // 2. LÓGICA DE INTERCAMBIO DE VISTAS Y FOTO
        // ==========================================
        const btnEditar = document.getElementById('btn-editar');
        const btnCancelar = document.getElementById('btn-cancelar');
        const vistaDatos = document.getElementById('vista-datos');
        const formularioEdicion = document.getElementById('formulario-edicion');

        // Variables para la foto de perfil
        const fotoInput = document.querySelector('input[name="fotoInput"]');
        const fotoAvatar = document.getElementById('foto-avatar');

        // Almacena la foto inicial para restaurarla en caso de cancelación
        const fotoOriginalSrc = fotoAvatar ? fotoAvatar.src : ''; 

        // Evento para activar modo edición
        if (btnEditar && vistaDatos && formularioEdicion) {
            btnEditar.addEventListener('click', function() {
                vistaDatos.style.display = 'none';
                formularioEdicion.style.display = 'block';
                btnEditar.style.display = 'none'; 
            });
        }

        // Evento para cancelar edición
        if (btnCancelar && vistaDatos && formularioEdicion && btnEditar) {
            btnCancelar.addEventListener('click', function() {
                formularioEdicion.style.display = 'none';
                vistaDatos.style.display = 'block';
                btnEditar.style.display = 'block'; 

                // Si seleccionó una foto nueva pero canceló, restauramos el avatar original
                if (fotoAvatar && fotoInput) {
                    fotoAvatar.src = fotoOriginalSrc;
                    fotoInput.value = ''; 
                }
            });
        }

        // Evento para capturar el cambio del archivo y generar la Vista Previa
        if (fotoInput && fotoAvatar) {
            fotoInput.addEventListener('change', function(e) {
                const archivo = e.target.files[0];

                if (archivo) {
                    // Validación del tipo de archivo en el cliente
                    if (!archivo.type.startsWith('image/')) {
                        alert('Por favor selecciona un archivo de imagen válido.');
                        fotoInput.value = ''; 
                        return;
                    }

                    // Generar flujo de lectura local
                    const reader = new FileReader();
                    reader.onload = function(event) {
                        fotoAvatar.src = event.target.result; // Cambia la imagen en tiempo real
                    };
                    reader.readAsDataURL(archivo);
                }
            });
        }
    </script>
    </body>
</html>