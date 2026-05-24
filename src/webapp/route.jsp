<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, algorithme.graphe.*,
                 java.util.List, java.util.Collection" %>
<%
  Utilisateur user = (Utilisateur) session.getAttribute("user");
  if (user == null) { response.sendRedirect("login.jsp"); return; }
  boolean isAdmin = "admin".equals(user.getRole());
  Collection<NoeudMaritime> noeuds =
    (Collection<NoeudMaritime>) request.getAttribute("noeuds");
  Dijkstra.ResultatChemin dijkstra =
    (Dijkstra.ResultatChemin) request.getAttribute("resultatDijkstra");
  Dijkstra.ResultatChemin bfs =
    (Dijkstra.ResultatChemin) request.getAttribute("resultatBFS");
  List<String> cheminNoms =
    (List<String>) request.getAttribute("cheminNoms");
  Long tempsD = (Long) request.getAttribute("tempsD");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Route Maritime Optimale</title>
  <link rel="stylesheet" href="blueocean.css"/>
  <link rel="stylesheet"
        href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
    <% if (isAdmin) { %>
   	 	<a href="dashboard_admin.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
      	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
     	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>    	
     	<a href="route"   class="nav-link"><img alt="" src="nuages-soleil.png"> Météo</a>
      	<a href="planning" class="nav-link"><img alt="" src="statistiques.png">Planning</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
   
    <% } else { %>
    	<a href="dashboard_pecheur.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
    	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
    	<a href="route"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>    	
     	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>    	
     	<a href="route"   class="nav-link"><img alt="" src="nuages-soleil.png"> Météo</a>
      	<a href="planning" class="nav-link"><img alt="" src="statistiques.png">Planning</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
   
    <% } %>
    <a href="logout" class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Accueil / Route Maritime</div>
    <h1 class="page-title">🗺️ Route Maritime Optimale</h1>
    <p class="page-subtitle">
      Algorithme Dijkstra — Chemin le plus sur entre deux points maritimes
    </p>
  </div>

  <!-- Formulaire -->
  <div class="card fade-in fade-in-2" style="margin-bottom:20px;">
    <div class="card-header">
      <div class="card-title">⚙️ Parametres du calcul</div>
      <span class="badge badge-blue">Dijkstra + MinHeap — O((V+E) log V)</span>
    </div>
    <form method="post" action="route">
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Port de depart</label>
          <select name="idDepart" class="form-control" required>
            <option value="">— Choisir —</option>
            <% if (noeuds != null) for (NoeudMaritime n : noeuds) { %>
            <option value="<%= n.getId() %>">
              <%= n.getNom() %>
              <%= n.isZoneDangereuse() ? " ⚠️" : "" %>
            </option>
            <% } %>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Destination</label>
          <select name="idDest" class="form-control" required>
            <option value="">— Choisir —</option>
            <% if (noeuds != null) for (NoeudMaritime n : noeuds) { %>
            <option value="<%= n.getId() %>">
              <%= n.getNom() %>
              <%= n.isZoneDangereuse() ? " ⚠️" : "" %>
            </option>
            <% } %>
          </select>
        </div>
        <div>
          <button type="submit" class="btn btn-primary">
            🔍 Calculer la route
          </button>
        </div>
      </div>
    </form>
  </div>

  <!-- Résultats -->
  <% if (dijkstra != null) { %>
  <div class="fade-in">

    <!-- Comparaison Dijkstra vs BFS -->
    <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;
                margin-bottom:20px;">

      <!-- Dijkstra -->
      <div class="card" style="border-left: 4px solid var(--primary);">
        <div class="card-title" style="color:var(--primary);">
          ✅ Dijkstra (optimise)
        </div>
        <% if (dijkstra.chemin != null) { %>
        <div style="font-size:32px; font-weight:700; color:var(--text);
                    margin:8px 0;">
          <%= String.format("%.1f", dijkstra.poidsTotalKm) %> km
        </div>
        <div style="color:var(--text-muted); font-size:13px;
                    margin-bottom:12px;">
          Poids total (distance + securite)
        </div>
        <div style="font-size:13px; margin-bottom:8px;">
          <strong>Chemin :</strong>
          <% if (cheminNoms != null) {
             for (int i=0; i<cheminNoms.size(); i++) { %>
            <span class="badge badge-blue">
              <%= cheminNoms.get(i) %>
            </span>
            <% if (i < cheminNoms.size()-1) { %> → <% } %>
          <% }} %>
        </div>
        <% if (tempsD != null) { %>
        <div style="font-size:12px; color:var(--text-muted);">
          ⏱ <%= String.format("%.3f", tempsD/1_000_000.0) %> ms
        </div>
        <% } %>
        <% } else { %>
        <div class="alert alert-warning" style="margin-top:8px;">
          ⚠️ Aucun chemin accessible
        </div>
        <% } %>
      </div>

      <!-- BFS -->
      <div class="card" style="border-left: 4px solid var(--text-light);">
        <div class="card-title" style="color:var(--text-muted);">
          📊 BFS (baseline — non pondere)
        </div>
        <% if (bfs != null && bfs.chemin != null) { %>
        <div style="font-size:32px; font-weight:700;
                    color:var(--text-muted); margin:8px 0;">
          <%= String.format("%.1f", bfs.poidsTotalKm) %> km
        </div>
        <div style="color:var(--text-muted); font-size:13px;
                    margin-bottom:12px;">
          Poids reel du chemin BFS
        </div>
        <div style="font-size:13px; margin-bottom:8px;">
          <strong>Chemin :</strong>
          <% if (bfs.chemin != null) {
             for (int i = 0; i < bfs.chemin.size(); i++) { %>
            <span class="badge badge-gray"><%= bfs.chemin.get(i) %></span>
            <% if (i < bfs.chemin.size()-1) { %> → <% } %>
          <% } } %>
        </div>
        <div style="font-size:12px; color:var(--text-muted);">
          BFS ne tient pas compte des poids ni des zones dangereuses
        </div>
        <% } else { %>
        <div class="alert alert-warning">⚠️ Aucun chemin BFS</div>
        <% } %>
      </div>
    </div>

    <!-- Gain Dijkstra vs BFS -->
    <% if (dijkstra.chemin != null && bfs != null && bfs.chemin != null) {
       double gain = bfs.poidsTotalKm - dijkstra.poidsTotalKm;
    %>
    <div class="alert <%= gain > 0 ? "alert-success" : "alert-info" %>"
         style="margin-bottom:20px;">
      <strong>Analyse :</strong>
      Dijkstra trouve un chemin
      <% if (gain > 0) { %>
        <strong><%= String.format("%.1f", gain) %> km plus court</strong>
        que BFS.
      <% } else { %>
        equivalent au BFS sur ce graphe.
      <% } %>
      Dijkstra garantit l'optimalite et evite les zones dangereuses.
    </div>
    <% } %>

    <!-- Carte Leaflet -->
    <div class="card" style="padding:0; overflow:hidden;">
      <div id="map" style="height:400px;"></div>
    </div>
  </div>
  <% } %>

  <!-- Legende -->
  <div class="card fade-in fade-in-3" style="margin-top:20px;">
    <div class="card-title">📖 Legende de l'algorithme</div>
    <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;
                font-size:13px;">
      <div>
        <div style="margin-bottom:8px;">
          <span class="badge badge-blue">Noeud normal</span>
          Poids = distance Haversine (km)
        </div>
        <div>
          <span class="badge badge-danger">⚠️ Zone dangereuse</span>
          Poids += 1000 km (penalite)
        </div>
      </div>
      <div>
        <div style="margin-bottom:8px;">
          <strong>Complexite Dijkstra :</strong>
          O((V+E) log V)
        </div>
        <div>
          <strong>Complexite BFS :</strong>
          O(V+E) mais non-optimal
        </div>
      </div>
    </div>
  </div>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
var map = L.map('map').setView([-18.0, 47.0], 5);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{
  attribution:'© OpenStreetMap'
}).addTo(map);

// Noeuds du graphe
var noeuds = {
  1: { lat:-18.1477, lng:49.4022, nom:"Port Toamasina",  danger:false },
  2: { lat:-15.7166, lng:46.3167, nom:"Port Mahajanga",  danger:false },
  3: { lat:-13.3333, lng:48.2667, nom:"Nosy Be",         danger:false },
  4: { lat:-23.3500, lng:43.6667, nom:"Port Toliara",    danger:false },
  5: { lat:-20.2833, lng:44.2833, nom:"Morondava",       danger:false },
  6: { lat:-17.5000, lng:50.5000, nom:"Zone Peche Est 1",danger:false },
  7: { lat:-12.0000, lng:49.0000, nom:"Zone Peche Nord", danger:false },
  8: { lat:-19.0000, lng:43.0000, nom:"Zone Peche Ouest",danger:false }
};

// Placer tous les marqueurs
for (var id in noeuds) {
  var n = noeuds[id];
  var icon = n.danger ? '🔴' : '🔵';
  L.circleMarker([n.lat, n.lng], {
    radius: 8,
    color: n.danger ? '#DC2626' : '#1E6FD9',
    fillColor: n.danger ? '#FEE2E2' : '#EFF6FF',
    fillOpacity: 0.9, weight: 2
  }).addTo(map)
    .bindPopup('<b>' + icon + ' ' + n.nom + '</b>'
      + (n.danger ? '<br><span style="color:red">Zone dangereuse</span>' : ''));
}

// Tracer le chemin Dijkstra
<% if (dijkstra != null && dijkstra.chemin != null
       && dijkstra.chemin.size() > 1) { %>
var cheminDijkstra = [
  <% for (int i = 0; i < dijkstra.chemin.size(); i++) {
     int id = dijkstra.chemin.get(i); %>
  <%= i > 0 ? "," : "" %><%= id %>
  <% } %>
];

var coords = [];
for (var i = 0; i < cheminDijkstra.length; i++) {
  var n = noeuds[cheminDijkstra[i]];
  if (n) coords.push([n.lat, n.lng]);
}
if (coords.length > 1) {
  L.polyline(coords, {
    color:'#1E6FD9', weight:4, opacity:0.85, dashArray:'8,4'
  }).addTo(map).bindPopup('Route optimale Dijkstra');
  map.fitBounds(L.latLngBounds(coords).pad(0.2));
}
<% } %>
</script>
</body>
</html>