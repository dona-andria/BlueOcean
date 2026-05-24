<%-- ============================================
     dashboard_pecheur.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur" %>
<%
  Utilisateur user = (Utilisateur) session.getAttribute("user");
  if (user == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Dashboard</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="dashboard_pecheur.jsp" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
     	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="bateau"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="planning" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>     	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png">Signaler</a>
   		<a href="logout"      class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Tableau de bord</div>
    <h1 class="page-title">Bonjour, <%= user.getUsername() %> <img alt="" src="vague.png" width=24px> </h1>
    <p class="page-subtitle">Que souhaitez-vous faire aujourd'hui ?</p>
  </div>

  <div class="menu-grid">
    <a href="captures" class="menu-card fade-in fade-in-1">
      <div class="menu-icon-wrap"><img alt="" src="poisson(1).png" width=24pX></div>
      <h3>Mes Captures</h3>
      <p>Enregistrer et consulter l'historique de vos captures de poisson</p>
      <span class="menu-card-arrow">→</span>
    </a>
    <a href="bateau" class="menu-card fade-in fade-in-2">
      <div class="menu-icon-wrap"><img alt="" src="voilier(1).png" width=24px></div>
      <h3>Mes Bateaux</h3>
      <p>Gerer votre flotte et enregistrer vos embarcations</p>
      <span class="menu-card-arrow">→</span>
    </a>
    <a href="gps" class="menu-card fade-in fade-in-2">
      <div class="menu-icon-wrap"><img alt="" src="carte.png" width=24px></div>
      <h3>Suivi GPS</h3>
      <p>Localiser votre bateau et envoyer votre position en temps reel</p>
      <span class="menu-card-arrow">→</span>
    </a>
    <a href="meteo" class="menu-card fade-in fade-in-3">
      <div class="menu-icon-wrap"><img alt="" src="pluie.png" width=24px></div>
      <h3>Meteo</h3>
      <p>Consulter les previsions et les alertes meteorologiques</p>
      <span class="menu-card-arrow">→</span>
    </a>
    <a href="signalement" class="menu-card fade-in fade-in-3">
      <div class="menu-icon-wrap"><img alt="" src="danger.png" width=24px></div>
      <h3>Signalement</h3>
      <p>Signaler un probleme ou danger observe en mer</p>
      <span class="menu-card-arrow">→</span>
    </a>
    <a href="route" class="menu-card fade-in fade-in-4">
	  <div class="menu-icon-wrap"><span>🗺️</span></div>
	  <h3>Route Maritime</h3>
	  <p>Calculer la route la plus sure vers une zone de peche (Dijkstra)</p>
	  <span class="menu-card-arrow">→</span>
	</a>
	<a href="algorithmes" class="menu-card fade-in fade-in-4">
	    <div class="menu-icon-wrap"><span>🧮</span></div>
	    <h3>Algorithmes</h3>
	    <p>Route maritime optimale et planning de peche intelligent</p>
	    <span class="menu-card-arrow">→</span>
	</a>

	<a href="planning" class="menu-card fade-in fade-in-4">
	  <div class="menu-icon-wrap"><span> <img alt="" src="evolution.png" width=24px></span></div>
	  <h3>Planning Optimal</h3>
	  <p>Optimiser votre planning selon votre budget carburant (DP)</p>
	  <span class="menu-card-arrow">→</span>
	</a>
  </div>
</div>
</body>
</html>
