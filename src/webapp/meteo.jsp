<%-- ============================================
     meteo.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Alerte, java.util.List" %>
<%
  Utilisateur userM = (Utilisateur) session.getAttribute("user");
  if (userM == null) { response.sendRedirect("login.jsp"); return; }
  boolean isAdminM = "admin".equals(userM.getRole());
  String jsonMeteo = (String) request.getAttribute("jsonMeteo");
  List<Alerte> alertes = (List<Alerte>) request.getAttribute("alertes");
  if (alertes == null) alertes = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Meteo</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
    <% if (isAdminM) { %>
     	<a href="dashboard_admin.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
     	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
     	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>    	
     	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
      	<a href="planning" class="nav-link"><img alt="" src="statistiques.png">Planning</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
    <% } else { %>
      	<a href="dashboard_pecheur.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
      	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="route"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
     	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>    	
     	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
      	<a href="planning" class="nav-link"><img alt="" src="statistiques.png">Planning</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signaler</a>
   
    <% } %>
    <a href="logout" class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Accueil / Meteo</div>
    <h1 class="page-title"><img alt="" src="nuages-soleil.png"> Meteo & Alertes</h1>
    <p class="page-subtitle">Conditions meteorologiques en temps reel pour Madagascar</p>
  </div>

  <!-- Widget meteo -->
  <div class="meteo-widget fade-in fade-in-2">
    <div class="meteo-inner">
      <div class="meteo-city" id="meteo-city">Chargement...</div>
      <div class="meteo-temp" id="meteo-temp">—</div>
      <div class="meteo-desc" id="meteo-desc">Donnees en cours</div>
      <div class="meteo-details">
        <div>
          <div class="meteo-detail-label">Humidite</div>
          <div class="meteo-detail-value" id="meteo-hum">—</div>
        </div>
        <div>
          <div class="meteo-detail-label">Vent</div>
          <div class="meteo-detail-value" id="meteo-vent">—</div>
        </div>
        <div>
          <div class="meteo-detail-label">Ressenti</div>
          <div class="meteo-detail-value" id="meteo-res">—</div>
        </div>
      </div>
    </div>
  </div>

  <!-- Alertes -->
  <div class="fade-in fade-in-3">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
      <h2 class="page-title" style="font-size:18px;">⚡ Alertes actives</h2>
      <span class="badge badge-<%= alertes.isEmpty() ? "success" : "warning" %>">
        <%= alertes.isEmpty() ? "Aucune alerte" : alertes.size() + " alerte(s)" %>
      </span>
    </div>
    <div class="table-wrapper">
      <% if (alertes.isEmpty()) { %>
      <div class="empty-state">
        <div class="empty-icon">✅</div>
        <p>Aucune alerte active</p>
        <small>Les conditions meteorologiques sont normales</small>
      </div>
      <% } else { %>
      <table class="data-table">
        <thead><tr>
          <th>Type</th><th>Niveau</th><th>Message</th><th>Date</th>
        </tr></thead>
        <tbody>
          <% for (Alerte a : alertes) {
             String bc = "ELEVE".equals(a.getNiveau()) || "ÉLEVÉ".equals(a.getNiveau())
               ? "badge-danger" : "MODERE".equals(a.getNiveau()) || "MODÉRÉ".equals(a.getNiveau())
               ? "badge-warning" : "badge-success";
          %>
          <tr>
            <td><strong><%= a.getType() %></strong></td>
            <td><span class="badge <%= bc %>"><%= a.getNiveau() %></span></td>
            <td><%= a.getMessage() %></td>
            <td style="color:var(--text-muted); font-size:12.5px;"><%= a.getDateAlerte() %></td>
          </tr>
          <% } %>
        </tbody>
      </table>
      <% } %>
    </div>
  </div>
</div>

<script>

var json = <%= jsonMeteo != null ? jsonMeteo : "{}" %>;
if (json && json.main) {
  document.getElementById('meteo-city').textContent  = '📍 ' + json.name + ', Madagascar';
  document.getElementById('meteo-temp').textContent  = Math.round(json.main.temp) + '°C';
  document.getElementById('meteo-desc').textContent  = json.weather[0].description;
  document.getElementById('meteo-hum').textContent   = json.main.humidity + '%';
  document.getElementById('meteo-vent').textContent  = Math.round(json.wind.speed * 3.6) + ' km/h';
  document.getElementById('meteo-res').textContent   = Math.round(json.main.feels_like) + '°C';
} else {
  document.getElementById('meteo-city').textContent = ' API meteo indisponible';
  document.getElementById('meteo-temp').textContent = '--';
  document.getElementById('meteo-desc').textContent = 'Verifiez votre cle API OpenWeatherMap';
}
</script>
</body>
</html>