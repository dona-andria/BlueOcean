<%-- ============================================
     bateau.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Bateau, java.util.List" %>
<%
  Utilisateur userBat = (Utilisateur) session.getAttribute("user");
  if (userBat == null) { response.sendRedirect("login.jsp"); return; }
  List<Bateau> bateaux = (List<Bateau>) request.getAttribute("bateaux");
  if (bateaux == null) bateaux = new java.util.ArrayList<>();
  String erreurBateau = (String) session.getAttribute("erreurBateau");
  if (erreurBateau != null) session.removeAttribute("erreurBateau");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Bateaux</title>

 <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
       	<a href="dashboard_pecheur.jsp"   class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
   		<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>     
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="planning" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signaler</a>
    <a href="logout"   class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb"><a href="dashboard_pecheur.jsp">Accueil</a> / Bateaux</div>
    <h1 class="page-title"><img alt="" src="voilier(1).png" width=24px> Mes Bateaux</h1>
    <p class="page-subtitle">Gerez votre flotte d'embarcations</p>
  </div>

  <% if (request.getParameter("succes") != null) { %>
  <div class="alert alert-success fade-in">✅ Operation effectuee avec succes !</div>
  <% } %>
  <% if (erreurBateau != null) { %>
  <div class="alert alert-danger fade-in">❌ <%= erreurBateau %></div>
  <% } %>

  <div class="card fade-in fade-in-2" style="margin-bottom:20px;">
    <div class="card-header">
      <div class="card-title">✚ Ajouter un bateau</div>
    </div>
    <form method="post" action="bateau">
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Type de bateau</label>
          <select name="typeBateau" class="form-control" required>
            <option value="">— Choisir —</option>
            <option value="Pirogue">🛶 Pirogue</option>
            <option value="Bateau moteur">🚤 Bateau moteur</option>
            <option value="Chalutier">🛳️ Chalutier</option>
            <option value="Voilier">⛵ Voilier</option>
            <option value="Autre">📋 Autre</option>
          </select>
        </div>
        <div>
          <button type="submit" class="btn btn-primary">➕ Ajouter</button>
        </div>
      </div>
    </form>
  </div>

  <div class="table-wrapper fade-in fade-in-3">
    <% if (bateaux.isEmpty()) { %>
    <div class="empty-state">
      <div class="empty-icon">⛵</div>
      <p>Aucun bateau enregistre</p>
      <small>Ajoutez votre premier bateau ci-dessus</small>
    </div>
    <% } else { %>
    <table class="data-table">
      <thead><tr><th>ID</th><th>Type</th><th>Action</th></tr></thead>
      <tbody>
        <% for (Bateau b : bateaux) { %>
        <tr>
          <td><span class="badge badge-gray">#<%= b.getIdBateau() %></span></td>
          <td><strong>⛵ <%= b.getTypeBateau() %></strong></td>
          <td>
            <form method="post" action="bateau" style="display:inline">
              <input type="hidden" name="action" value="supprimer"/>
              <input type="hidden" name="idBateau" value="<%= b.getIdBateau() %>"/>
              <button class="btn btn-danger btn-sm"
                onclick="return confirm('Supprimer ce bateau ?')">
                🗑 Supprimer
              </button>
            </form>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <% } %>
  </div>
</div>
</body>
</html>
