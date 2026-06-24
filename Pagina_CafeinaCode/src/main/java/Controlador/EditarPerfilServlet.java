package Controlador;

import Modelo.Dao.PerfilDAO;
import java.io.IOException;
import java.io.InputStream;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig; 
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part; 

@WebServlet(name = "EditarPerfilServlet", urlPatterns = {"/EditarPerfilServlet"})
@MultipartConfig(maxFileSize = 1024 * 1024 * 5) 
public class EditarPerfilServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("PerfilServlet");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id_usuario") == null) {
            response.sendRedirect("index.jsp");
            return;
        }
        
        int idUsuario = (int) session.getAttribute("id_usuario");
        
        // 1. Recuperar parámetros de texto
        String nombre = request.getParameter("nombre") != null ? request.getParameter("nombre").trim() : "";
        String pais = request.getParameter("pais") != null ? request.getParameter("pais").trim() : "";
        String nivelCurso = request.getParameter("nivel_del_curso") != null ? request.getParameter("nivel_del_curso").trim() : "";
        String sobreMi = request.getParameter("sobre_mi") != null ? request.getParameter("sobre_mi").trim() : "";
        String redes = request.getParameter("redes_sociales") != null ? request.getParameter("redes_sociales").trim() : "";
        String lenguajesconocidos = request.getParameter("lenguajes_conocidos") != null ? request.getParameter("lenguajes_conocidos").trim() : "";
        
        // ==================== SECCIÓN DE VALIDACIONES (REGEX) ====================
        
        // Validar Nombre: 3 a 20 caracteres alfanuméricos y espacios
        if (!nombre.matches("^[A-Za-z0-9ñÑáéíóúÁÉÍÓÚ\\s]{3,20}$")) {
            response.sendRedirect("PerfilServlet?msg=invalid_name");
            return;
        }

        // Validar País: Solo letras y espacios (no números, no especiales)
        if (!pais.isEmpty() && !pais.matches("^[A-Za-zñÑáéíóúÁÉÍÓÚ\\s]+$")) {
            response.sendRedirect("PerfilServlet?msg=invalid_country");
            return;
        }

        // Validar Lenguajes Conocidos: No puede contener números
        if (!lenguajesconocidos.isEmpty() && !lenguajesconocidos.matches("^[^0-9]+$")) {
            response.sendRedirect("PerfilServlet?msg=invalid_languages");
            return;
        }

        // Validar Longitud de campos largos (Evitar desbordamientos en BD)
        if (sobreMi.length() > 500 || redes.length() > 150) {
            response.sendRedirect("PerfilServlet?msg=text_too_long");
            return;
        }
        
        // =========================================================================
        
        // 2. Procesar el archivo binario de la imagen
        InputStream fotoStream = null;
        try {
            Part filePart = request.getPart("fotoInput"); 
            if (filePart != null && filePart.getSize() > 0) {
                String contentType = filePart.getContentType();
                if (contentType.startsWith("image/")) {
                    fotoStream = filePart.getInputStream();
                    System.out.println("¡Imagen recibida con éxito! Tamaño: " + filePart.getSize() + " bytes");
                }
            }
        } catch (Exception e) {
            System.out.println("Error real al procesar la parte del archivo:");
            e.printStackTrace(); 
        }
        
        // 3. Llamar al DAO pasando el InputStream de la foto
        PerfilDAO dao = new PerfilDAO();
        boolean actualizado = dao.actualizarPerfil(idUsuario, nombre, pais, nivelCurso, sobreMi, redes, lenguajesconocidos, fotoStream);
        
        if (actualizado) {
            session.setAttribute("nombre_usuario", nombre);
            response.sendRedirect("PerfilServlet?msg=success");
        } else {
            response.sendRedirect("PerfilServlet?msg=error");
        }
    }
}
