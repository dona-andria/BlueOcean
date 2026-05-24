package servlet;

import algorithme.graphe.Dijkstra;
import algorithme.optimisation.OptimiseurPlanningPeche;
import algorithme.optimisation.ZonePeche;
import dao.SignalementDAO;
import model.Signalement;
import model.Utilisateur;
import service.AlgorithmeService;
import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AlgorithmeServlet extends HttpServlet {

    private AlgorithmeService algoService = new AlgorithmeService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        // Valeurs par défaut
        req.setAttribute("portDepart",   1);
        req.setAttribute("zoneDest",     6);
        req.setAttribute("budget",       50);
        req.setAttribute("resultDijkstra", null);
        req.setAttribute("resultDP",       null);
        req.setAttribute("resultGlouton",  null);

        // Récupérer les signalements actifs pour affichage
        List<Signalement> signalements =
            new SignalementDAO().listerTous();
        req.setAttribute("signalements", signalements);
        req.setAttribute("graphe", algoService.getGraphe());

        req.getRequestDispatcher("algorithmes.jsp")
           .forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        String action = req.getParameter("action");

        // ── DIJKSTRA ────────────────────────────────────────────────
        if ("dijkstra".equals(action)) {
            int idPortDepart = Integer.parseInt(
                req.getParameter("portDepart"));
            int idZoneDest   = Integer.parseInt(
                req.getParameter("zoneDest"));

            long debut = System.nanoTime();
            Dijkstra.ResultatChemin resultat =
                algoService.calculerRouteSure(idPortDepart, idZoneDest);
            long fin = System.nanoTime();

            // Baseline BFS
            algorithme.graphe.Dijkstra dijkstra =
                new algorithme.graphe.Dijkstra(algoService.getGraphe());
            dijkstra.executer(idPortDepart);
            Dijkstra.ResultatChemin baseline =
                dijkstra.baselineBFS(idPortDepart, idZoneDest);

            req.setAttribute("resultDijkstra", resultat);
            req.setAttribute("resultBaseline", baseline);
            req.setAttribute("tempsDijkstraMs",
                (fin - debut) / 1_000_000.0);
            req.setAttribute("portDepart", idPortDepart);
            req.setAttribute("zoneDest",   idZoneDest);
            req.setAttribute("action",     "dijkstra");

            System.out.println("[AlgorithmeServlet] Dijkstra execute : "
                + resultat.description);
        }

        // ── PROGRAMMATION DYNAMIQUE ──────────────────────────────────
        else if ("planning".equals(action)) {
            int budget = Integer.parseInt(
                req.getParameter("budget"));
            Utilisateur u =
                (Utilisateur) session.getAttribute("user");

            // Construire les zones
            List<ZonePeche> zones = new java.util.ArrayList<>();
            zones.add(new ZonePeche(1,"Zone Est 1",   -17.5,50.5,20,85.0));
            zones.add(new ZonePeche(2,"Zone Nord",    -12.0,49.0,35,140.0));
            zones.add(new ZonePeche(3,"Zone Ouest",   -19.0,43.0,15,60.0));
            zones.add(new ZonePeche(4,"Zone Sud",     -24.0,44.5,40,120.0));
            zones.add(new ZonePeche(5,"Zone Centre E",-18.5,51.0,25,95.0));

            OptimiseurPlanningPeche optimiseur =
                new OptimiseurPlanningPeche(zones);

            long debutDP = System.nanoTime();
            OptimiseurPlanningPeche.ResultatPlanning resultDP =
                optimiseur.optimiserDP(budget);
            long finDP = System.nanoTime();

            long debutG = System.nanoTime();
            OptimiseurPlanningPeche.ResultatPlanning resultGlouton =
                optimiseur.baselineGlouton(budget);
            long finG = System.nanoTime();

            req.setAttribute("resultDP",      resultDP);
            req.setAttribute("resultGlouton", resultGlouton);
            req.setAttribute("tempsDP",
                (finDP - debutDP) / 1_000_000.0);
            req.setAttribute("tempsGlouton",
                (finG - debutG) / 1_000_000.0);
            req.setAttribute("budget",  budget);
            req.setAttribute("action",  "planning");
            req.setAttribute("toutes_zones", zones);

            System.out.println("[AlgorithmeServlet] DP execute : "
                + resultDP.captureKg + " kg | Glouton : "
                + resultGlouton.captureKg + " kg");
        }

        List<Signalement> signalements =
            new SignalementDAO().listerTous();
        req.setAttribute("signalements", signalements);
        req.setAttribute("graphe", algoService.getGraphe());

        req.getRequestDispatcher("algorithmes.jsp")
           .forward(req, res);
    }
}