/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package Modelo.Dao;

import Configuracion.Conexion;
import Configuracion.Contrasenia;
import Modelos.Login;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.*;

/**
 *
 * @author alber
 */
public class LoginDAO {
    public int validarUsuario(String correo, String pass) {
        // 🎯 CAMBIO 1: El SQL ahora solo filtra por correo y nos traemos la columna 'contrasena'
        String sql = "SELECT id_usuario, nombre_usuario, contrasena FROM usuario WHERE correo = ?";

        try (Connection con = Conexion.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, correo);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // Extraemos la contraseña segura (Salt + Hash) almacenada en la DB
                String hashAlmacenado = rs.getString("contrasena");
                
                // 🎯 CAMBIO 2: Verificar si la contraseña plana coincide con el Hash seguro
                if (Contrasenia.verificarPassword(pass, hashAlmacenado)) {
                    int idEncontrado = rs.getInt("id_usuario");
                    System.out.println("LOG: ¡Usuario autenticado correctamente con cifrado! ID: " + idEncontrado);
                    return idEncontrado;
                } else {
                    System.out.println("LOG: El correo existe, pero la contraseña es INCORRECTA para: " + correo);
                }
            } else {
                System.out.println("LOG: El correo electrónico NO existe en la DB: " + correo);
            }

        } catch (Exception e) {
            System.out.println("LOG: Error crítico en LoginDAO durante la validación.");
            e.printStackTrace();
        }
        return -1; // Retorna -1 si no existió el usuario, la clave estuvo mal o hubo excepción
    }
}