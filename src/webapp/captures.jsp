<%-- ============================================
     captures.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Capture, java.util.List" %>
<%
  Utilisateur user = (Utilisateur) session.getAttribute("user");
  if (user == null) { response.sendRedirect("login.jsp"); return; }
  boolean isAdmin = "admin".equals(user.getRole());
  List<Capture> captures = (List<Capture>) request.getAttribute("captures");
  if (captures == null) captures = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Captures</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
    <% if (isAdmin) { %>
		<a href="route"   class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>    
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="statistiques.png"> Planning</a> 	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement.png"> Signalement</a>
	
	<% } else { %>
     	<a href="dashboard_pecheur.jsp"   class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
   		<a href="bateau" class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a> 
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>    	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signaler</a>
    <% } %>
    <a href="logout" class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb"><a href="dashboard_pecheur.jsp">Accueil</a> / Captures</div>
    <h1 class="page-title"><img alt="" src="poisson(1).png" width=24pX> Mes Captures</h1>
    <p class="page-subtitle">Enregistrez et consultez l'historique de vos captures</p>
  </div>

  <div class="card fade-in fade-in-2" style="margin-bottom:20px;">
    <div class="card-header">
      <div class="card-title">✚ Nouvelle capture</div>
    </div>
    <form method="post" action="captures">
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Espece</label>
          <input type="text" name="typePoisson" class="form-control"
                 placeholder="Ex: Thon, Capitaine, Merou..." required/>
        </div>
        <div class="form-group" style="max-width:160px;">
          <label class="form-label">Poids (kg)</label>
          <input type="number" name="poids" step="0.1" min="0.1"
                 class="form-control" placeholder="0.0" required/>
        </div>
        <div>
          <button type="submit" class="btn btn-primary">
            + Enregistrer
          </button>
        </div>
      </div>
    </form>
  </div>

  <div class="table-wrapper fade-in fade-in-3">
    <% if (captures.isEmpty()) { %>
    <div class="empty-state">
      <div class="empty-icon"><img alt="" src="poisson(2).png" width=100px></div>
      <p>Aucune capture enregistree</p>
      <small>Utilisez le formulaire ci-dessus pour ajouter votre premiere capture</small>
    </div>
    <% } else { %>
    <table class="data-table">
      <thead><tr>
        <th>#</th><th>Espece</th><th>Poids</th><th>Date</th>
      </tr></thead>
      <tbody>
        <% int i=1; for (Capture c : captures) { %>
        <tr>
          <td><span class="badge badge-gray"><%= i++ %></span></td>
          <td><strong><%= c.getTypePoisson() %></strong></td>
          <td><span class="badge badge-teal"><%= c.getPoids() %> kg</span></td>
          <td style="color:var(--text-muted)"><%= c.getDateCapture() %></td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <% } %>
  </div>
</div>
</body>
</html>
