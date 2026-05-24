package servlet;

import dao.DBConnection;
import model.Utilisateur;
import model.Pecheur;
import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class InscriptionServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String nom      = req.getParameter("nom");
        String cin      = req.getParameter("cin");
        String tel      = req.getParameter("telephone");

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false); // Transaction

            // 1. Insérer le pêcheur
            int idPecheur = -1;
            String sqlP = "INSERT INTO Pecheur(nom, CIN, telephone) " +
                          "VALUES(?,?,?)";
            try (PreparedStatement ps = con.prepareStatement(
                    sqlP, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, nom);
                ps.setString(2, cin);
                ps.setString(3, tel);
                ps.executeUpdate();
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) idPecheur = rs.getInt(1);
            }

            System.out.println(
                "[Inscription] Pêcheur créé idPecheur=" + idPecheur);

            // 2. Insérer l'utilisateur avec idPecheur
            String sqlU = "INSERT INTO Utilisateur" +
                          "(username, password, role, idPecheur) " +
                          "VALUES(?,?,?,?)";
            try (PreparedStatement ps = con.prepareStatement(sqlU)) {
                ps.setString(1, username);
                ps.setString(2, password);
                ps.setString(3, "pecheur");
                ps.setInt(4, idPecheur);
                ps.executeUpdate();
            }

            con.commit(); // Valider la transaction
            System.out.println(
                "[Inscription] Utilisateur créé username=" + username
                + " idPecheur=" + idPecheur);

            res.sendRedirect("login.jsp?inscription=ok");

        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("erreur",
                "Erreur lors de l'inscription : " + e.getMessage());
            req.getRequestDispatcher("inscription.jsp")
               .forward(req, res);
        }
    }

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("inscription.jsp").forward(req, res);
    }
}