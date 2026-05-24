package servlet;

import dao.BateauDAO;
import dao.DBConnection;
import model.Bateau;
import model.Utilisateur;
import java.io.IOException;
import java.sql.*;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class BateauServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        Utilisateur u = (Utilisateur) session.getAttribute("user");
        Integer idPecheur = getOuMettreEnSessionIdPecheur(session, u);

        System.out.println("[BateauServlet GET] idUser="
            + u.getIdUser() + " idPecheur=" + idPecheur);

        List<Bateau> bateaux;
        if ("admin".equals(u.getRole())) {
            bateaux = new BateauDAO().listerTous();
        } else if (idPecheur != null) {
            bateaux = new BateauDAO().listerParPecheur(idPecheur);
        } else {
            bateaux = new java.util.ArrayList<>();
        }

        req.setAttribute("bateaux", bateaux);
        req.getRequestDispatcher("bateau.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        Utilisateur u     = (Utilisateur) session.getAttribute("user");
        String action     = req.getParameter("action");
        String typeBateau = req.getParameter("typeBateau");
        Integer idPecheur = getOuMettreEnSessionIdPecheur(session, u);

        System.out.println("[BateauServlet POST] action=" + action
            + " type=" + typeBateau
            + " idPecheur=" + idPecheur
            + " idUser=" + u.getIdUser());

        if ("supprimer".equals(action)) {
            int idBateau = Integer.parseInt(
                req.getParameter("idBateau"));
            boolean ok = new BateauDAO().supprimer(idBateau);
            System.out.println("[BateauServlet] Suppression id="
                + idBateau + " ok=" + ok);

        } else {
            // Ajout bateau
            if (typeBateau == null || typeBateau.isEmpty()) {
                System.out.println("[BateauServlet] ERREUR: type vide");
                res.sendRedirect("bateau");
                return;
            }
            if (idPecheur == null) {
                System.out.println(
                    "[BateauServlet] ERREUR: idPecheur null !");
                req.getSession().setAttribute("erreurBateau",
                    "Profil pêcheur introuvable. " +
                    "Vérifiez la liaison Utilisateur-Pêcheur.");
                res.sendRedirect("bateau");
                return;
            }

            Bateau b = new Bateau(0, idPecheur, typeBateau);
            boolean ok = new BateauDAO().ajouter(b);
            System.out.println("[BateauServlet] Ajout bateau type="
                + typeBateau + " idPecheur=" + idPecheur
                + " ok=" + ok);

            if (!ok) {
                req.getSession().setAttribute("erreurBateau",
                    "Erreur lors de l'ajout du bateau.");
                res.sendRedirect("bateau");
                return;
            }
        }
        res.sendRedirect("bateau?succes=1");
    }

    // Récupère idPecheur depuis session ou BDD
    private Integer getOuMettreEnSessionIdPecheur(
            HttpSession session, Utilisateur u) {

        Integer idPecheur = (Integer) session.getAttribute("idPecheur");
        if (idPecheur != null) return idPecheur;

        // Chercher dans la BDD
        String sql = "SELECT idPecheur FROM Utilisateur WHERE idUser=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, u.getIdUser());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int id = rs.getInt("idPecheur");
                if (!rs.wasNull()) {
                    session.setAttribute("idPecheur", id);
                    System.out.println(
                        "[BateauServlet] idPecheur trouvé en BDD : " + id);
                    return id;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        System.out.println(
            "[BateauServlet] idPecheur NOT FOUND pour idUser="
            + u.getIdUser());
        return null;
    }
}