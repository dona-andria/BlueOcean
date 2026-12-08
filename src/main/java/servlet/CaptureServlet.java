package servlet;

import dao.CaptureDAO;
import dao.PecheurDAO;
import model.Capture;
import model.Utilisateur;
import model.Pecheur;
import java.io.IOException;
import java.util.Date;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CaptureServlet extends HttpServlet {

	protected void doGet(HttpServletRequest req, HttpServletResponse res)
	        throws ServletException, IOException {
	    HttpSession session = req.getSession(false);
	    if (session == null || session.getAttribute("user") == null) {
	        res.sendRedirect("login.jsp"); return;
	    }

	    Utilisateur u = (Utilisateur) session.getAttribute("user");

	    // Log de diagnostic
	    System.out.println("[CaptureServlet] idUser=" + u.getIdUser()
	        + " role=" + u.getRole());

	    List<Capture> liste = new java.util.ArrayList<>();

	    if ("admin".equals(u.getRole())) {
	        // Admin → toutes les captures
	        liste = new CaptureDAO().listerToutes();
	        System.out.println("[CaptureServlet] Admin : "
	            + liste.size() + " captures");

	    } else {
	        // Pêcheur → chercher idPecheur depuis la BDD
	        Integer idPecheur = (Integer) session
	            .getAttribute("idPecheur");

	        if (idPecheur == null) {
	            idPecheur = getIdPecheurDepuisBDD(u.getIdUser());
	            if (idPecheur != null) {
	                session.setAttribute("idPecheur", idPecheur);
	                System.out.println("[CaptureServlet] idPecheur trouvé : "
	                    + idPecheur);
	            } else {
	                System.out.println("[CaptureServlet] idPecheur NULL !");
	            }
	        }

	        if (idPecheur != null) {
	            liste = new CaptureDAO().listerParPecheur(idPecheur);
	            System.out.println("[CaptureServlet] Pêcheur #"
	                + idPecheur + " : " + liste.size() + " captures");
	        }
	    }

	    req.setAttribute("captures", liste);
	    req.getRequestDispatcher("captures.jsp").forward(req, res);
	}

	// Méthode utilitaire — récupère idPecheur depuis la BDD
	private Integer getIdPecheurDepuisBDD(int idUser) {
	    String sql = "SELECT idPecheur FROM Utilisateur WHERE idUser=?";
	    try (java.sql.Connection con = dao.DBConnection.getConnection();
	         java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
	        ps.setInt(1, idUser);
	        java.sql.ResultSet rs = ps.executeQuery();
	        if (rs.next()) {
	            int id = rs.getInt("idPecheur");
	            if (!rs.wasNull()) return id;
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return null;
	}
	protected void doPost(HttpServletRequest req, HttpServletResponse res)
	        throws ServletException, IOException {
	    HttpSession session = req.getSession(false);
	    if (session == null || session.getAttribute("user") == null) {
	        res.sendRedirect("login.jsp"); return;
	    }

	    Utilisateur u = (Utilisateur) session.getAttribute("user");
	    String typePoisson = req.getParameter("typePoisson");
	    String poidsStr    = req.getParameter("poids");

	    if (typePoisson == null || typePoisson.isEmpty()
	            || poidsStr == null || poidsStr.isEmpty()) {
	        res.sendRedirect("captures");
	        return;
	    }

	    // Récupérer idPecheur
	    Integer idPecheur = (Integer) session.getAttribute("idPecheur");
	    if (idPecheur == null) {
	        idPecheur = getIdPecheurDepuisBDD(u.getIdUser());
	        if (idPecheur != null)
	            session.setAttribute("idPecheur", idPecheur);
	    }

	    if (idPecheur == null) {
	        System.out.println("[CaptureServlet POST] ERREUR : idPecheur null");
	        res.sendRedirect("captures");
	        return;
	    }

	    try {
	        double poids = Double.parseDouble(poidsStr);
	        Capture c = new Capture(0, idPecheur, typePoisson,
	            poids, new java.util.Date());
	        boolean ok = new CaptureDAO().ajouter(c);
	        System.out.println("[CaptureServlet POST] Ajout : "
	            + typePoisson + " " + poids + "kg → ok=" + ok
	            + " idPecheur=" + idPecheur);
	    } catch (NumberFormatException e) {
	        System.out.println("[CaptureServlet POST] Poids invalide : "
	            + poidsStr);
	    }

	    res.sendRedirect("captures");
	}
}