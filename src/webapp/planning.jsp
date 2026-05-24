<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, algorithme.optimisation.*,
                 java.util.List" %>
<%
  Utilisateur user = (Utilisateur) session.getAttribute("user");
  if (user == null) { response.sendRedirect("login.jsp"); return; }
  boolean isAdmin = "admin".equals(user.getRole());
  List<ZonePeche> zones =
    (List<ZonePeche>) request.getAttribute("zones");
  Integer budget =
    (Integer) request.getAttribute("budget");
  OptimiseurPlanningPeche.ResultatPlanning dp =
    (OptimiseurPlanningPeche.ResultatPlanning)
      request.getAttribute("dp");
  OptimiseurPlanningPeche.ResultatPlanning glouton =
    (OptimiseurPlanningPeche.ResultatPlanning)
      request.getAttribute("glouton");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Planning de Peche</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
    <% if (isAdmin) { %>
     	<a href="dashboard_admin.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
      	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
      	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
    <% } else { %>
      	<a href="dashboard_pecheur.jsp" class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
       	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="route"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
     	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
      	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signaler</a>
     
    <% } %>
    <a href="logout" class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Accueil / Planning</div>
    <h1 class="page-title"> <img alt="" src="evolution.png" width=24px> Optimisation du Planning</h1>
    <p class="page-subtitle">
      Programmation Dynamique — Maximiser les captures selon votre budget carburant
    </p>
  </div>

  <!-- Formulaire -->
  <div class="card fade-in fade-in-2" style="margin-bottom:20px;">
    <div class="card-header">
      <div class="card-title"><img alt="" src="parametres.png"> Parametres</div>
      <span class="badge badge-teal">Sac a dos 0/1 — O(n × B)</span>
    </div>
    <form method="post" action="planning">
      <div class="form-row" style="margin-bottom:16px;">
        <div"/home/mimi/Geston_peche_maritime/BlueOcean" class="form-group" style="max-width:200px;">
          <label class="form-label">Budget carburant (litres)</label>
          <input type="number" name="budget" class="form-control"
                 min="1" max="500"
                 value="<%= budget != null ? budget : 50 %>"
                 required/>
        </div>
      </div>

      <!-- Zones disponibles -->
      <div style="margin-bottom:16px;">
        <label class="form-label">
          Zones de peche — cochez celles fermées (alerte meteo)
        </label>
        <div style="display:grid;
                    grid-template-columns:repeat(auto-fill,minmax(280px,1fr));
                    gap:10px; margin-top:8px;">
          <% if (zones != null) for (ZonePeche z : zones) { %>
          <label style="display:flex; align-items:center; gap:10px;
                        background:var(--bg); border:1px solid var(--border);
                        border-radius:var(--radius); padding:10px 14px;
                        cursor:pointer; font-size:13px;">
            <input type="checkbox" name="ferme"
                   value="<%= z.getId() %>"
                   <%= !z.isDisponible() ? "checked" : "" %>/>
            <span>
              <strong><%= z.getNom() %></strong><br/>
              <span style="color:var(--text-muted);">
                🛢 <%= z.getCoutCarburant() %>L
                &nbsp;|&nbsp;
                <img alt="" src="poisson(2).png" width=20px> <%= z.getCaptureAttendue() %> kg attendus
              </span>
            </span>
          </label>
          <% } %>
        </div>
      </div>
      <button type="submit" class="btn btn-primary">
         Optimiser le planning
      </button>
    </form>
  </div>

  <!-- Résultats -->
  <% if (dp != null && glouton != null) { %>
  <div class="fade-in">

    <!-- Comparaison DP vs Glouton -->
    <div style="display:grid; grid-template-columns:1fr 1fr;
                gap:16px; margin-bottom:20px;">

      <!-- DP -->
      <div class="card" style="border-left:4px solid var(--primary);">
        <div class="card-title" style="color:var(--primary);">
          ✅ Programmation Dynamique (optimise)
        </div>
        <div style="font-size:40px; font-weight:700;
                    color:var(--text); margin:8px 0;">
          <%= String.format("%.1f", dp.captureKg) %> kg
        </div>
        <div style="color:var(--text-muted); font-size:13px;
                    margin-bottom:14px;">
          Capture maximale garantie
        </div>
        <div style="font-size:13px; margin-bottom:4px;">
          <strong>Zones selectionnees :</strong>
        </div>
        <% int coutDP = 0;
           for (ZonePeche z : dp.zonesSelectionnees) {
             coutDP += z.getCoutCarburant(); %>
        <div style="display:flex; align-items:center; gap:8px;
                    margin-bottom:6px;">
          <span class="badge badge-teal"><%= z.getNom() %></span>
          <span style="font-size:12px; color:var(--text-muted);">
            🛢 <%= z.getCoutCarburant() %>L
            | <img alt="" src="poisson(2).png" width=24px> <%= z.getCaptureAttendue() %> kg
          </span>
        </div>
        <% } %>
        <div class="divider"></div>
        <div style="font-size:13px;">
          <strong>Carburant utilise :</strong>
          <%= coutDP %> L /
          <%= budget %> L
          &nbsp;|&nbsp;
          <strong>Temps :</strong>
          <%= String.format("%.3f", dp.tempsNs/1_000_000.0) %> ms
        </div>
      </div>

      <!-- Glouton -->
      <div class="card" style="border-left:4px solid var(--text-light);">
        <div class="card-title" style="color:var(--text-muted);">
          📊 Algorithme Glouton (baseline)
        </div>
        <div style="font-size:40px; font-weight:700;
                    color:var(--text-muted); margin:8px 0;">
          <%= String.format("%.1f", glouton.captureKg) %> kg
        </div>
        <div style="color:var(--text-muted); font-size:13px;
                    margin-bottom:14px;">
          Capture par ratio capture/cout
        </div>
        <div style="font-size:13px; margin-bottom:4px;">
          <strong>Zones selectionnees :</strong>
        </div>
        <% int coutG = 0;
           for (ZonePeche z : glouton.zonesSelectionnees) {
             coutG += z.getCoutCarburant(); %>
        <div style="display:flex; align-items:center; gap:8px;
                    margin-bottom:6px;">
          <span class="badge badge-gray"><%= z.getNom() %></span>
          <span style="font-size:12px; color:var(--text-muted);">
            🛢 <%= z.getCoutCarburant() %>L
            | 🐟 <%= z.getCaptureAttendue() %> kg
          </span>
        </div>
        <% } %>
        <div class="divider"></div>
        <div style="font-size:13px;">
          <strong>Carburant utilise :</strong>
          <%= coutG %> L /
          <%= budget %> L
          &nbsp;|&nbsp;
          <strong>Temps :</strong>
          <%= String.format("%.3f", glouton.tempsNs/1_000_000.0) %> ms
        </div>
      </div>
    </div>

    <!-- Gain -->
    <% double gain = dp.captureKg - glouton.captureKg; %>
    <div class="alert <%= gain > 0 ? "alert-success" : "alert-info" %>"
         style="margin-bottom:20px;">
      <strong>Resultat comparatif :</strong>
      <% if (gain > 0) { %>
        La programmation dynamique trouve
        <strong><%= String.format("%.1f", gain) %> kg de plus</strong>
        que le glouton, soit
        <strong>
          +<%= String.format("%.1f",
            gain / glouton.captureKg * 100) %>%
        </strong>.
        Le glouton est sous-optimal sur cette configuration.
      <% } else { %>
        Les deux algorithmes trouvent la meme solution sur cette
        configuration. La DP garantit l'optimalite, le glouton
        peut etre sous-optimal dans d'autres cas.
      <% } %>
    </div>

    <!-- Tableau comparatif -->
    <div class="table-wrapper fade-in">
      <table class="data-table">
        <thead>
          <tr>
            <th>Critere</th>
            <th>Glouton (baseline)</th>
            <th>DP (optimise)</th>
            <th>Avantage</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><strong>Capture totale</strong></td>
            <td><%= String.format("%.1f",glouton.captureKg) %> kg</td>
            <td><strong><%= String.format("%.1f",dp.captureKg) %> kg</strong></td>
            <td>
              <span class="badge <%= gain > 0 ? "badge-success" : "badge-blue" %>">
                <%= gain > 0 ? "+"+String.format("%.1f",gain)+" kg" : "Egal" %>
              </span>
            </td>
          </tr>
          <tr>
            <td><strong>Optimalite</strong></td>
            <td>Non garantie</td>
            <td>Garantie (O/1 optimal)</td>
            <td><span class="badge badge-teal">DP</span></td>
          </tr>
          <tr>
            <td><strong>Complexite</strong></td>
            <td>O(n log n)</td>
            <td>O(n × B)</td>
            <td><span class="badge badge-gray">Glouton plus rapide</span></td>
          </tr>
          <tr>
            <td><strong>Temps execution</strong></td>
            <td>
              <%= String.format("%.3f",glouton.tempsNs/1_000_000.0) %> ms
            </td>
            <td>
              <%= String.format("%.3f",dp.tempsNs/1_000_000.0) %> ms
            </td>
            <td><span class="badge badge-blue">Equivalent</span></td>
          </tr>
          <tr>
            <td><strong>Zones fermees respectees</strong></td>
            <td>Oui</td>
            <td>Oui</td>
            <td><span class="badge badge-success">Les deux</span></td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
  <% } %>

  <!-- Explication algorithme -->
  <div class="card fade-in fade-in-3" style="margin-top:20px;">
    <div class="card-title">📖 Comment fonctionne la DP ?</div>
    <div style="font-size:13px; color:var(--text-muted); line-height:1.8;">
      La programmation dynamique construit une table
      <strong>dp[i][c]</strong> representant la capture maximale
      en considerant les <em>i</em> premieres zones avec un budget
      de <em>c</em> litres. Chaque cellule est calculee en O(1) par
      la recurrence : <br/>
      <strong>dp[i][c] = max(dp[i-1][c],
      dp[i-1][c - cout[i]] + capture[i])</strong><br/>
      Cette approche garantit l'optimalite du sous-ensemble selectionne,
      contrairement au glouton qui peut manquer la meilleure combinaison.
    </div>
  </div>
</div>
</body>
</html>