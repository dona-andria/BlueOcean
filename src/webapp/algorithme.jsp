<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Signalement,
                 algorithme.graphe.Dijkstra,
                 algorithme.graphe.GrapheMaritime,
                 algorithme.optimisation.OptimiseurPlanningPeche,
                 algorithme.optimisation.ZonePeche,
                 java.util.List" %>
<%
    Utilisateur user = (Utilisateur) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    boolean isAdmin = "admin".equals(user.getRole());

    String action = (String) request.getAttribute("action");

    Dijkstra.ResultatChemin resultDijkstra =
        (Dijkstra.ResultatChemin) request.getAttribute("resultDijkstra");
    Dijkstra.ResultatChemin resultBaseline =
        (Dijkstra.ResultatChemin) request.getAttribute("resultBaseline");
    Double tempsDijkstra =
        (Double) request.getAttribute("tempsDijkstraMs");

    OptimiseurPlanningPeche.ResultatPlanning resultDP =
        (OptimiseurPlanningPeche.ResultatPlanning)
            request.getAttribute("resultDP");
    OptimiseurPlanningPeche.ResultatPlanning resultGlouton =
        (OptimiseurPlanningPeche.ResultatPlanning)
            request.getAttribute("resultGlouton");
    Double tempsDP      = (Double) request.getAttribute("tempsDP");
    Double tempsGlouton = (Double) request.getAttribute("tempsGlouton");

    List<ZonePeche> toutesZones =
        (List<ZonePeche>) request.getAttribute("toutes_zones");
    List<Signalement> signalements =
        (List<Signalement>) request.getAttribute("signalements");

    int portDepart = request.getAttribute("portDepart") != null
        ? (Integer) request.getAttribute("portDepart") : 1;
    int zoneDest   = request.getAttribute("zoneDest") != null
        ? (Integer) request.getAttribute("zoneDest") : 6;
    int budget     = request.getAttribute("budget") != null
        ? (Integer) request.getAttribute("budget") : 50;
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>BlueOcean — Algorithmes</title>
    <link rel="stylesheet" href="css/blueocean.css"/>
    <style>
        .algo-tabs {
            display: flex; gap: 0; margin-bottom: 24px;
            border-bottom: 2px solid var(--border);
        }
        .tab-btn {
            padding: 12px 28px; background: none; border: none;
            font-size: 14px; font-weight: 600; cursor: pointer;
            color: var(--text-muted); border-bottom: 3px solid transparent;
            margin-bottom: -2px; transition: var(--transition);
        }
        .tab-btn.active, .tab-btn:hover {
            color: var(--primary);
            border-bottom-color: var(--primary);
        }
        .tab-panel { display: none; }
        .tab-panel.active { display: block; }

        .result-box {
            border-radius: var(--radius-lg);
            padding: 20px 24px;
            border: 1.5px solid var(--border);
            margin-top: 20px;
        }
        .result-box.success {
            background: #ECFDF5;
            border-color: #A7F3D0;
        }
        .result-box.danger {
            background: #FEF2F2;
            border-color: #FECACA;
        }
        .result-box.info {
            background: var(--primary-light);
            border-color: #BFDBFE;
        }

        .chemin-steps {
            display: flex; flex-wrap: wrap;
            align-items: center; gap: 8px;
            margin-top: 12px;
        }
        .chemin-step {
            background: var(--primary);
            color: white; padding: 6px 14px;
            border-radius: 20px; font-size: 13px;
            font-weight: 600;
        }
        .chemin-arrow {
            color: var(--primary); font-size: 18px; font-weight: bold;
        }

        .compare-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px; margin-top: 20px;
        }
        .compare-card {
            border-radius: var(--radius-lg);
            padding: 20px;
            border: 1.5px solid var(--border);
            background: white;
        }
        .compare-card.baseline {
            border-color: #FDE68A;
            background: #FFFBEB;
        }
        .compare-card.optimise {
            border-color: #A7F3D0;
            background: #ECFDF5;
        }
        .compare-label {
            font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.8px;
            margin-bottom: 8px;
        }
        .compare-card.baseline .compare-label { color: #D97706; }
        .compare-card.optimise .compare-label { color: #059669; }
        .compare-value {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 36px; font-weight: 800;
            line-height: 1; margin-bottom: 4px;
        }
        .compare-card.baseline .compare-value { color: #D97706; }
        .compare-card.optimise .compare-value { color: #059669; }
        .compare-sub { font-size: 13px; color: var(--text-muted); }

        .zone-chip {
            display: inline-flex; align-items: center; gap: 6px;
            background: #EFF6FF; color: var(--primary);
            border: 1.5px solid #BFDBFE;
            padding: 6px 14px; border-radius: 20px;
            font-size: 13px; font-weight: 600; margin: 4px;
        }
        .zone-chip.selected {
            background: var(--primary); color: white;
            border-color: var(--primary);
        }

        .gain-badge {
            display: inline-block;
            background: #ECFDF5; color: #059669;
            border: 1.5px solid #A7F3D0;
            padding: 4px 12px; border-radius: 20px;
            font-size: 13px; font-weight: 700;
        }

        .complexity-row {
            display: flex; align-items: center;
            gap: 12px; padding: 10px 0;
            border-bottom: 1px solid var(--border);
            font-size: 13px;
        }
        .complexity-row:last-child { border-bottom: none; }
        .complexity-tag {
            background: #EEF2FF; color: #4F46E5;
            padding: 3px 10px; border-radius: 6px;
            font-family: monospace; font-size: 13px;
            font-weight: 600; white-space: nowrap;
        }
    </style>
</head>
<body>

<nav class="navbar">
    <a href="#" class="navbar-brand">BlueOcean</a>
    <div class="navbar-links">
        <% if (isAdmin) { %>
     	<a href="dashboard_admin.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
        <a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
    	<a href="captures" class="nav-link"><img alt="" src="voilier.png"> Bateau</a>	
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
      	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
      	<a href="planning" class="nav-link"><img alt="" src="statistiques.png">Planning</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
        <% } else { %>
       	<a href="dashboard_pecheur.jsp"   class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
        <a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="route"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="planning" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>     	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png">Signaler</a>
        <% } %>
        <a href="gps"    class="nav-link">📍 GPS</a>
        <a href="meteo"  class="nav-link">🌦 Météo</a>
        <a href="logout" class="nav-link nav-logout">Déconnexion</a>
    </div>
</nav>

<div class="container">

    <div class="page-header fade-in fade-in-1">
        <div class="breadcrumb">Accueil / Algorithmes</div>
        <h1 class="page-title">🧮 Modules algorithmiques</h1>
        <p class="page-subtitle">
            Dijkstra (route maritime optimale) &amp;
            Programmation Dynamique (planning de pêche)
        </p>
    </div>

    <!-- ONGLETS -->
    <div class="algo-tabs fade-in fade-in-1">
        <button class="tab-btn <%= !"planning".equals(action) ? "active" : "" %>"
                onclick="showTab('dijkstra')">
            📍 Route Maritime — Dijkstra
        </button>
        <button class="tab-btn <%= "planning".equals(action) ? "active" : "" %>"
                onclick="showTab('planning')">
            🐟 Planning de Pêche — DP
        </button>
        <button class="tab-btn" onclick="showTab('complexite')">
            📊 Analyse de complexité
        </button>
    </div>

    <!-- ═══════════════════════════════════════════════════
         ONGLET 1 — DIJKSTRA
         ═══════════════════════════════════════════════════ -->
    <div id="tab-dijkstra"
         class="tab-panel <%= !"planning".equals(action) ? "active" : "" %>">

        <div class="card fade-in fade-in-2">
            <div class="card-header">
                <div class="card-title">
                    📍 Calculer la route maritime optimale
                </div>
                <span class="badge badge-blue">
                    O((V+E) log V)
                </span>
            </div>

            <p style="color:var(--text-muted); font-size:13px; margin-bottom:20px;">
                Trouve le chemin le plus sûr entre un port de départ et une zone
                de pêche, en évitant les zones avec signalements actifs
                (pénalité +1000 km).
            </p>

            <form method="post" action="algorithmes">
                <input type="hidden" name="action" value="dijkstra"/>
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Port de départ</label>
                        <select name="portDepart" class="form-control">
                            <option value="1" <%= portDepart==1?"selected":"" %>>
                                🏖️ Port Toamasina
                            </option>
                            <option value="2" <%= portDepart==2?"selected":"" %>>
                                🏖️ Port Mahajanga
                            </option>
                            <option value="4" <%= portDepart==4?"selected":"" %>>
                                🏖️ Port Toliara
                            </option>
                            <option value="5" <%= portDepart==5?"selected":"" %>>
                                🏖️ Morondava
                            </option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Zone de pêche cible</label>
                        <select name="zoneDest" class="form-control">
                            <option value="6" <%= zoneDest==6?"selected":"" %>>
                                🐟 Zone Est 1
                            </option>
                            <option value="7" <%= zoneDest==7?"selected":"" %>>
                                🐟 Zone Nord
                            </option>
                            <option value="8" <%= zoneDest==8?"selected":"" %>>
                                🐟 Zone Ouest
                            </option>
                        </select>
                    </div>
                    <div>
                        <button type="submit" class="btn btn-primary">
                            🚀 Calculer la route
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Résultats Dijkstra -->
        <% if (resultDijkstra != null) { %>
        <div class="fade-in">

            <!-- Résultat optimal -->
            <div class="result-box <%=
                resultDijkstra.chemin != null ? "success" : "danger" %>">
                <div style="display:flex; justify-content:space-between;
                            align-items:center; margin-bottom:12px;">
                    <strong style="font-size:15px;">
                        ✅ Route Dijkstra (optimale)
                    </strong>
                    <span class="badge badge-success">
                        <%= String.format("%.2f", tempsDijkstra) %> ms
                    </span>
                </div>

                <% if (resultDijkstra.chemin != null) { %>
                <div class="chemin-steps">
                    <% for (int i = 0; i < resultDijkstra.chemin.size(); i++) {
                        int idN = resultDijkstra.chemin.get(i);
                        String nomN = idN==1?"Toamasina":idN==2?"Mahajanga":
                            idN==3?"Nosy Be":idN==4?"Toliara":
                            idN==5?"Morondava":idN==6?"Zone Est 1":
                            idN==7?"Zone Nord":"Zone Ouest";
                    %>
                    <span class="chemin-step">
                        <%= nomN %>
                    </span>
                    <% if (i < resultDijkstra.chemin.size()-1) { %>
                    <span class="chemin-arrow">→</span>
                    <% } } %>
                </div>
                <p style="margin-top:12px; font-size:13px;
                          color:var(--text-muted);">
                    <%= resultDijkstra.description %>
                </p>
                <% } else { %>
                <p>❌ Aucun chemin accessible — toutes les routes sont
                   bloquées par des zones dangereuses.</p>
                <% } %>
            </div>

            <!-- Comparaison Dijkstra vs BFS -->
            <% if (resultBaseline != null) { %>
            <h3 style="margin:20px 0 12px; color:var(--text); font-size:16px;">
                ⚖️ Comparaison Baseline vs Optimisé
            </h3>
            <div class="compare-grid">
                <div class="compare-card baseline">
                    <div class="compare-label">BFS — Baseline (naïf)</div>
                    <div class="compare-value">
                        <%= resultBaseline.chemin != null
                            ? resultBaseline.chemin.size()-1 : "?" %>
                        <span style="font-size:18px;">sauts</span>
                    </div>
                    <div class="compare-sub">
                        Poids total :
                        <%= String.format("%.1f",
                            resultBaseline.poidsTotalKm) %> km
                    </div>
                    <div class="compare-sub" style="margin-top:4px;">
                        ⚠️ Non optimal sur graphe pondéré
                    </div>
                </div>
                <div class="compare-card optimise">
                    <div class="compare-label">Dijkstra — Optimisé</div>
                    <div class="compare-value">
                        <%= resultDijkstra.chemin != null
                            ? resultDijkstra.chemin.size()-1 : "?" %>
                        <span style="font-size:18px;">sauts</span>
                    </div>
                    <div class="compare-sub">
                        Poids total :
                        <%= String.format("%.1f",
                            resultDijkstra.poidsTotalKm) %> km
                    </div>
                    <div class="compare-sub" style="margin-top:4px;">
                        ✅ Solution exacte garantie
                    </div>
                </div>
            </div>

            <% if (resultDijkstra.chemin != null
                    && resultBaseline.chemin != null
                    && resultBaseline.poidsTotalKm > 0) {
                double gain = resultBaseline.poidsTotalKm
                    - resultDijkstra.poidsTotalKm;
                double pct  = gain / resultBaseline.poidsTotalKm * 100;
                if (gain > 0) { %>
            <div style="margin-top:12px;">
                <span class="gain-badge">
                    ↓ <%= String.format("%.1f", gain) %> km économisés
                    (<%= String.format("%.0f", pct) %>% de gain)
                </span>
            </div>
            <% } } } %>

            <!-- Signalements actifs -->
            <% if (signalements != null && !signalements.isEmpty()) { %>
            <div class="result-box info" style="margin-top:16px;">
                <strong>⚠️ Signalements actifs impactant les routes :</strong>
                <ul style="margin-top:8px; margin-left:20px;
                           font-size:13px; color:var(--text-muted);">
                    <% for (Signalement s : signalements) {
                       if ("meteo".equals(s.getType())
                           || "securite".equals(s.getType())) { %>
                    <li><%= s.getType() %> — <%= s.getDescription() %>
                        (<%= s.getLocalisation() != null
                            ? s.getLocalisation() : "localisation inconnue" %>)
                    </li>
                    <% } } %>
                </ul>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>

    <!-- ═══════════════════════════════════════════════════
         ONGLET 2 — PROGRAMMATION DYNAMIQUE
         ═══════════════════════════════════════════════════ -->
    <div id="tab-planning"
         class="tab-panel <%= "planning".equals(action) ? "active" : "" %>">

        <div class="card fade-in fade-in-2">
            <div class="card-header">
                <div class="card-title">
                    🐟 Optimiser le planning de pêche
                </div>
                <span class="badge badge-blue">O(n × B)</span>
            </div>

            <p style="color:var(--text-muted); font-size:13px;
                      margin-bottom:20px;">
                Sélectionne les zones de pêche maximisant les captures
                sous contrainte de budget carburant. Sac à dos 0/1 résolu
                par Programmation Dynamique vs Algorithme Glouton.
            </p>

            <!-- Zones disponibles -->
            <div style="margin-bottom:20px;">
                <p style="font-size:13px; font-weight:600;
                          margin-bottom:10px;">
                    Zones disponibles :
                </p>
                <div>
                    <span class="zone-chip">Zone Est 1 — 20L / 85kg</span>
                    <span class="zone-chip">Zone Nord — 35L / 140kg</span>
                    <span class="zone-chip">Zone Ouest — 15L / 60kg</span>
                    <span class="zone-chip">Zone Sud — 40L / 120kg</span>
                    <span class="zone-chip">Zone Centre E — 25L / 95kg</span>
                </div>
            </div>

            <form method="post" action="algorithmes">
                <input type="hidden" name="action" value="planning"/>
                <div class="form-row">
                    <div class="form-group" style="max-width:280px;">
                        <label class="form-label">
                            Budget carburant (litres)
                        </label>
                        <input type="number" name="budget"
                               class="form-control"
                               min="10" max="200" step="5"
                               value="<%= budget %>"/>
                    </div>
                    <div>
                        <button type="submit" class="btn btn-primary">
                            🚀 Optimiser le planning
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Résultats DP -->
        <% if (resultDP != null && resultGlouton != null) { %>
        <div class="fade-in">

            <h3 style="margin:20px 0 12px; color:var(--text); font-size:16px;">
                ⚖️ Comparaison Glouton vs Programmation Dynamique
            </h3>

            <div class="compare-grid">
                <!-- Glouton -->
                <div class="compare-card baseline">
                    <div class="compare-label">
                        Glouton — Baseline (ratio décroissant)
                    </div>
                    <div class="compare-value">
                        <%= String.format("%.1f", resultGlouton.captureKg) %>
                        <span style="font-size:18px;">kg</span>
                    </div>
                    <div class="compare-sub">
                        Temps :
                        <%= String.format("%.3f", tempsGlouton) %> ms
                    </div>
                    <div class="compare-sub" style="margin-top:8px;">
                        <strong>Zones sélectionnées :</strong><br/>
                        <% for (ZonePeche z :
                                resultGlouton.zonesSelectionnees) { %>
                        <span class="zone-chip">
                            <%= z.getNom() %>
                            (<%= z.getCoutCarburant() %>L)
                        </span>
                        <% } %>
                    </div>
                    <div class="compare-sub" style="margin-top:8px;">
                        ⚠️ Non optimal — peut rater la meilleure combinaison
                    </div>
                </div>

                <!-- DP -->
                <div class="compare-card optimise">
                    <div class="compare-label">
                        Programmation Dynamique — Optimisé
                    </div>
                    <div class="compare-value">
                        <%= String.format("%.1f", resultDP.captureKg) %>
                        <span style="font-size:18px;">kg</span>
                    </div>
                    <div class="compare-sub">
                        Temps :
                        <%= String.format("%.3f", tempsDP) %> ms
                    </div>
                    <div class="compare-sub" style="margin-top:8px;">
                        <strong>Zones sélectionnées :</strong><br/>
                        <% for (ZonePeche z :
                                resultDP.zonesSelectionnees) { %>
                        <span class="zone-chip selected">
                            <%= z.getNom() %>
                            (<%= z.getCoutCarburant() %>L)
                        </span>
                        <% } %>
                    </div>
                    <div class="compare-sub" style="margin-top:8px;">
                        ✅ Solution exacte — maximale garantie
                    </div>
                </div>
            </div>

            <!-- Gain -->
            <% double gain = resultDP.captureKg - resultGlouton.captureKg; %>
            <div style="margin-top:16px; display:flex;
                        align-items:center; gap:12px; flex-wrap:wrap;">
                <% if (gain > 0) { %>
                <span class="gain-badge">
                    ↑ +<%= String.format("%.1f", gain) %> kg
                    grâce à la DP
                    (+<%= String.format("%.1f",
                        gain/resultGlouton.captureKg*100) %>%)
                </span>
                <% } else { %>
                <span class="badge badge-gray">
                    Glouton optimal sur ce cas
                    (résultat identique à la DP)
                </span>
                <% } %>
                <span style="font-size:13px; color:var(--text-muted);">
                    Budget utilisé DP :
                    <% int budgetUtilise = 0;
                       for (ZonePeche z : resultDP.zonesSelectionnees)
                           budgetUtilise += z.getCoutCarburant(); %>
                    <%= budgetUtilise %>L / <%= budget %>L
                </span>
            </div>

            <!-- Tableau récapitulatif toutes zones -->
            <% if (toutesZones != null) { %>
            <div style="margin-top:24px;">
                <h3 style="font-size:15px; margin-bottom:12px;
                           color:var(--text);">
                    Détail des zones — budget <%= budget %>L
                </h3>
                <div class="table-wrapper">
                    <table class="data-table">
                        <thead><tr>
                            <th>Zone</th>
                            <th>Carburant</th>
                            <th>Capture attendue</th>
                            <th>Ratio kg/L</th>
                            <th>Glouton</th>
                            <th>DP</th>
                        </tr></thead>
                        <tbody>
                            <% for (ZonePeche z : toutesZones) {
                                boolean dansGlouton = false;
                                boolean dansDP = false;
                                for (ZonePeche g :
                                     resultGlouton.zonesSelectionnees)
                                    if (g.getId()==z.getId())
                                        dansGlouton = true;
                                for (ZonePeche d :
                                     resultDP.zonesSelectionnees)
                                    if (d.getId()==z.getId())
                                        dansDP = true;
                            %>
                            <tr>
                                <td><strong><%= z.getNom() %></strong></td>
                                <td>
                                    <span class="badge badge-gray">
                                        <%= z.getCoutCarburant() %> L
                                    </span>
                                </td>
                                <td>
                                    <span class="badge badge-blue">
                                        <%= z.getCaptureAttendue() %> kg
                                    </span>
                                </td>
                                <td style="color:var(--text-muted);">
                                    <%= String.format("%.2f",
                                        z.getCaptureAttendue()
                                        / z.getCoutCarburant()) %> kg/L
                                </td>
                                <td>
                                    <% if (dansGlouton) { %>
                                    <span class="badge badge-warning">
                                        ✓ Sélectionné
                                    </span>
                                    <% } else { %>
                                    <span style="color:var(--text-light);">
                                        —
                                    </span>
                                    <% } %>
                                </td>
                                <td>
                                    <% if (dansDP) { %>
                                    <span class="badge badge-success">
                                        ✓ Sélectionné
                                    </span>
                                    <% } else { %>
                                    <span style="color:var(--text-light);">
                                        —
                                    </span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>

    <!-- ═══════════════════════════════════════════════════
         ONGLET 3 — COMPLEXITÉ
         ═══════════════════════════════════════════════════ -->
    <div id="tab-complexite" class="tab-panel">
        <div class="card fade-in fade-in-2">
            <div class="card-header">
                <div class="card-title">📊 Analyse de complexité</div>
            </div>

            <h3 style="margin-bottom:12px; color:var(--primary);">
                Algorithme 1 — Dijkstra
            </h3>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    Dijkstra + Min-Heap (implémentation BlueOcean)
                </span>
                <span class="complexity-tag">O((V+E) log V)</span>
                <span class="badge badge-success">Optimal</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    BFS baseline (solution naïve)
                </span>
                <span class="complexity-tag">O(V+E)</span>
                <span class="badge badge-warning">Non optimal</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; color:var(--text-muted);">
                    Min-Heap insert / extractMin
                </span>
                <span class="complexity-tag">O(log n)</span>
                <span class="badge badge-gray">Par opération</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; color:var(--text-muted);">
                    Haversine (distance GPS)
                </span>
                <span class="complexity-tag">O(1)</span>
                <span class="badge badge-gray">Constant</span>
            </div>

            <h3 style="margin:20px 0 12px; color:var(--primary);">
                Algorithme 2 — Programmation Dynamique
            </h3>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    DP Sac à dos 0/1 (implémentation BlueOcean)
                </span>
                <span class="complexity-tag">O(n × B)</span>
                <span class="badge badge-success">Exact</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    Glouton baseline (tri par ratio)
                </span>
                <span class="complexity-tag">O(n log n)</span>
                <span class="badge badge-warning">Non optimal</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; color:var(--text-muted);">
                    Mémoire table DP
                </span>
                <span class="complexity-tag">O(n × B)</span>
                <span class="badge badge-gray">~4 Ko prototype</span>
            </div>

            <h3 style="margin:20px 0 12px; color:var(--primary);">
                Structures de données
            </h3>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    Table de hachage GPS (get / put)
                </span>
                <span class="complexity-tag">O(1) amorti</span>
                <span class="badge badge-success">Cache offline</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; font-weight:500;">
                    Graphe maritime (liste adjacence)
                </span>
                <span class="complexity-tag">O(V+E)</span>
                <span class="badge badge-blue">Mémoire</span>
            </div>
            <div class="complexity-row">
                <span style="flex:1; color:var(--text-muted);">
                    Requête SQL baseline (sans cache)
                </span>
                <span class="complexity-tag">O(log n)</span>
                <span class="badge badge-warning">20-80 ms</span>
            </div>
        </div>
    </div>

</div>

<script>
function showTab(name) {
    document.querySelectorAll('.tab-panel').forEach(p => {
        p.classList.remove('active');
    });
    document.querySelectorAll('.tab-btn').forEach(b => {
        b.classList.remove('active');
    });
    document.getElementById('tab-' + name).classList.add('active');
    event.target.classList.add('active');
}
</script>
</body>
</html>