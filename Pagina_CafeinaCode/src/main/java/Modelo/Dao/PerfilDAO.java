/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package Modelo.Dao;

import Configuracion.Conexion;
import Modelos.Perfil;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Base64;

public class PerfilDAO {

    public Perfil obtenerPerfil(int idUsuario) {
        Perfil p = null;
        String sql = "SELECT * FROM perfil WHERE id_usuario = ?";
        try (Connection con = Conexion.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                p = new Perfil();
                p.setNombre(rs.getString("nombre"));
                p.setCorreo(rs.getString("correo"));
                p.setPais(rs.getString("pais"));
                p.setNivel_del_curso(rs.getString("nivel_del_curso"));
                p.setLenguajes_conocidos(rs.getString("lenguajes_conocidos")); 
                p.setProgreso(rs.getString("progreso"));
                p.setSobre_mi(rs.getString("sobre_mi"));
                p.setRedes_sociales(rs.getString("redes_sociales"));
                
                // 🎯 Leer los bytes del BLOB y convertirlos a String Base64
                byte[] fotoBytes = rs.getBytes("foto");
                if (fotoBytes != null && fotoBytes.length > 0) {
                    String base64 = Base64.getEncoder().encodeToString(fotoBytes);
                    p.setFotoBase64("data:image/jpeg;base64," + base64);
                } else {
                    p.setFotoBase64(null); // Si es nulo, usaremos la de por defecto
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return p;
    }
    
    // 🎯 Método actualizado: Recibe un InputStream para la foto
    public boolean actualizarPerfil(int idUsuario, String nombre, String pais, String nivelCurso, String sobreMi, String redes, String lenguajesconocidos, InputStream fotoStream) {
        String sql;
        // Si el usuario no subió una foto nueva, no sobreescribimos la que ya tiene con un null
        if (fotoStream != null) {
            sql = "UPDATE perfil SET nombre = ?, pais = ?, nivel_del_curso = ?, sobre_mi = ?, redes_sociales = ?, lenguajes_conocidos = ?, foto = ? WHERE id_usuario = ?";
        } else {
            sql = "UPDATE perfil SET nombre = ?, pais = ?, nivel_del_curso = ?, sobre_mi = ?, redes_sociales = ?, lenguajes_conocidos = ? WHERE id_usuario = ?";
        }
        
        try (Connection con = Conexion.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, nombre);
            ps.setString(2, pais);
            ps.setString(3, nivelCurso);
            ps.setString(4, sobreMi);
            ps.setString(5, redes);
            ps.setString(6, lenguajesconocidos);
            
            if (fotoStream != null) {
                ps.setBlob(7, fotoStream);
                ps.setInt(8, idUsuario);
            } else {
                ps.setInt(7, idUsuario);
            }
            
            int filasAfectadas = ps.executeUpdate();
            return filasAfectadas > 0;
            
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
