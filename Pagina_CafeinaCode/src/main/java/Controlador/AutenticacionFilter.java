/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Filter.java to edit this template
 */
package Controlador;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

// 🎯 El filtro se aplicará a TODO lo que termine en .jsp o vaya a un Servlet
@WebFilter(urlPatterns = {"*.jsp", "/PerfilServlet", "/EditarPerfilServlet"}) 
public class AutenticacionFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        // 1. Obtener la ruta limpia que se está pidiendo
        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();
        String rutaRelativa = requestURI.substring(contextPath.length()).toLowerCase();

        // Monitor en consola para que veas qué está leyendo Tomcat
        System.out.println("LOG FILTRO -> Evaluando ruta: " + rutaRelativa);

        // 2. Verificar si hay sesión activa con el ID de usuario
        boolean usuarioLogueado = (session != null && session.getAttribute("id_usuario") != null);

        // 3. 🎯 LÓGICA INVERSA: Definimos qué archivos SÍ requieren inicio de sesión obligatoriamente
        // Añade aquí los .jsp o servlets que nadie debe ver si no está logueado
        boolean esRutaPrivada = rutaRelativa.contains("perfil.jsp") || 
                                rutaRelativa.contains("perfilservlet") || 
                                rutaRelativa.contains("editarperfilservlet") ||
                                rutaRelativa.contains("challenges") || // Protege tus otras vistas
                                rutaRelativa.contains("mascotas") ||
                                rutaRelativa.contains("inicio") ||
                                rutaRelativa.contains("lecciones");

        // 4. Filtro de aduana inteligente
        if (esRutaPrivada && !usuarioLogueado) {
            // REBOTE: Si es una zona privada y NO está logueado, directo al index
            System.out.println("LOG FILTRO -> ¡BLOQUEADO! Intento de acceso sin sesión a: " + rutaRelativa);
            httpResponse.sendRedirect(contextPath + "/index.jsp");
        } else {
            // ACCESO LIBRE: Si es cualquier otra cosa (Index, LoginServlet, CSS, etc.) o si ya está logueado
            chain.doFilter(request, response);
        }
    }

    @Override
    public void destroy() {
        // No requiere limpieza especial
    }
}