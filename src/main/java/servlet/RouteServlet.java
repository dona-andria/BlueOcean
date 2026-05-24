package servlet;

import algorithme.graphe.*;
import dao.SignalementDAO;
import model.Utilisateur;
import model.Signalement;
import java.io.IOException;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class RouteServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        // Construire le graphe maritime
        service.AlgorithmeService algoService = new service.AlgorithmeService();
        GrapheMaritime graphe = algoService.getGraphe();

        // Passer les noeuds disponibles à la JSP
        req.setAttribute("noeuds",
            graphe.getTousLesNoeuds());
        req.getRequestDispatcher("route.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login.jsp"); return;
        }

        int idDepart = Integer.parseInt(req.getParameter("idDepart"));
        int idDest   = Integer.parseInt(req.getParameter("idDest"));

        service.AlgorithmeService algoService = new service.AlgorithmeService();

        // Dijkstra
        Dijkstra.ResultatChemin dijkstra =
            algoService.calculerRouteSure(idDepart, idDest);

        // BFS baseline
        Dijkstra d = new Dijkstra(algoService.getGraphe());
        d.executer(idDepart);
        Dijkstra.ResultatChemin bfs =
            d.baselineBFS(idDepart, idDest);

        // Construire les noms des noeuds du chemin
        GrapheMaritime graphe = algoService.getGraphe();
        List<String> cheminNoms = new ArrayList<>();
        if (dijkstra.chemin != null) {
            for (int id : dijkstra.chemin) {
                NoeudMaritime n = graphe.getNoeud(id);
                if (n != null) cheminNoms.add(n.getNom());
            }
        }

        req.setAttribute("resultatDijkstra", dijkstra);
        req.setAttribute("resultatBFS", bfs);
        req.setAttribute("cheminNoms", cheminNoms);
        req.setAttribute("noeuds", graphe.getTousLesNoeuds());
        req.setAttribute("tempsD", d.getTempsExecutionNs());
        req.getRequestDispatcher("route.jsp").forward(req, res);
    }
}