package servlet;

import algorithme.optimisation.*;
import model.Utilisateur;
import java.io.IOException;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class PlanningServlet extends HttpServlet {

    // Zones de peche predefinies (remplacables par données BDD)
    private static List<ZonePeche> getZonesDisponibles() {
        List<ZonePeche> zones = new ArrayList<>();
        zones.add(new ZonePeche(1, "Zone Est 1",   -17.5, 50.5, 20, 85.0));
        zones.add(new ZonePeche(2, "Zone Nord",     -12.0, 49.0, 35, 140.0));
        zones.add(new ZonePeche(3, "Zone Ouest",    -19.0, 43.0, 15, 60.0));
        zones.add(new ZonePeche(4, "Zone Sud",      -24.0, 44.5, 40, 120.0));
        zones.add(new ZonePeche(5, "Zone Centre E", -18.5, 51.0, 25, 95.0));
        zones.add(new ZonePeche(6, "Zone Mahajanga",-15.5, 45.5, 30, 110.0));
        zones.add(new ZonePeche(7, "Zone Nosy Be",  -13.5, 48.5, 45, 160.0));
        return zones;
    }

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }
        req.setAttribute("zones", getZonesDisponibles());
        req.getRequestDispatcher("planning.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        int budget = Integer.parseInt(req.getParameter("budget"));
        List<ZonePeche> zones = getZonesDisponibles();

        // Zones fermées cochées par l'utilisateur
        String[] fermeesIds = req.getParameterValues("ferme");
        if (fermeesIds != null) {
            Set<Integer> fermes = new HashSet<>();
            for (String id : fermeesIds) fermes.add(Integer.parseInt(id));
            for (ZonePeche z : zones) {
                if (fermes.contains(z.getId())) z.setDisponible(false);
            }
        }

        OptimiseurPlanningPeche optimiseur =
            new OptimiseurPlanningPeche(zones);

        // Résultats DP et Glouton
        OptimiseurPlanningPeche.ResultatPlanning dp =
            optimiseur.optimiserDP(budget);
        OptimiseurPlanningPeche.ResultatPlanning glouton =
            optimiseur.baselineGlouton(budget);

        req.setAttribute("zones",   zones);
        req.setAttribute("budget",  budget);
        req.setAttribute("dp",      dp);
        req.setAttribute("glouton", glouton);
        req.getRequestDispatcher("planning.jsp").forward(req, res);
    }
}