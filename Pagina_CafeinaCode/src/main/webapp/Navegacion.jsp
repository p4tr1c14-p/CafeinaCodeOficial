<%-- 
    Document   : Navegacion
    Created on : 16 jun 2026, 21:52:20
    Author     : alber
--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/Perfil.css">
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="Modelo.Dao.PerfilDAO"%>
<%@page import="Modelos.Perfil"%>
<%
    // 1. Recuperamos la sesión y los datos del perfil
    HttpSession sesionNav = request.getSession(false);
    Perfil perfilNav = null;
    if (sesionNav != null && sesionNav.getAttribute("id_usuario") != null) {
        int idUserNav = (Integer) sesionNav.getAttribute("id_usuario");
        PerfilDAO daoNav = new PerfilDAO();
        perfilNav = daoNav.obtenerPerfil(idUserNav);
    }

    // 2. Detectamos en qué página estamos para cambiar el comportamiento del menú
    // Revisamos si en el request viene el atributo "miPerfil" (propio del PerfilServlet) 
    // o si el URI actual de la página contiene "Perfil"
    boolean esPaginaPerfil = (request.getAttribute("miPerfil") != null) || request.getRequestURI().contains("Perfil");
%>
<div class="menu">
    <img src="${pageContext.request.contextPath}/imagenes/logo_cafeina_code.png" class="logo">
    <a href="${pageContext.request.contextPath}/Inicio.jsp" id="nav-inicio">Inicio</a>
    <a href="${pageContext.request.contextPath}/lecciones.jsp" id="nav-guia">Guía</a>
    <a href="${pageContext.request.contextPath}/Challenges.jsp" id="nav-challenges">Challenges</a>
    <a href="${pageContext.request.contextPath}/Mascotas.jsp" id="nav-mascotas">Mascotas</a>

    <% if (esPaginaPerfil) { %>
        <a href="${pageContext.request.contextPath}/PerfilServlet" class="activo" id="nav-perfil">Perfil</a>
        <a href="${pageContext.request.contextPath}/LogoutServlet" class="btn-cerrar-directo">Cerrar Sesión</a>
    <% } else { %>
        <div class="perfil-dropdown">
            <img src="<%= (perfilNav != null && perfilNav.getFotoBase64() != null && !perfilNav.getFotoBase64().isEmpty()) ? perfilNav.getFotoBase64() : request.getContextPath() + "/imagenes/usuario.png" %>" 
                class="avatar-nav" 
                alt="Avatar"
                style="width: 45px !important; height: 45px !important; border-radius: 50% !important; object-fit: cover !important; display: block !important;">
            <div class="dropdown-content">
                <div class="dropdown-header">¡Hola, <%= (perfilNav != null) ? perfilNav.getNombre() : "Usuario" %>!</div>
                <a href="${pageContext.request.contextPath}/PerfilServlet">Perfil</a>
                <a href="${pageContext.request.contextPath}/index.jsp" class="logout-link">Cerrar Sesión</a>
            </div>
        </div>
    <% } %>
</div>
