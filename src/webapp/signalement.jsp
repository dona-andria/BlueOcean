<%-- ============================================
     signalement.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Signalement, java.util.List" %>
<%
  Utilisateur userS = (Utilisateur) session.getAttribute("user");
  if (userS == null) { response.sendRedirect("login.jsp"); return; }
  boolean isAdminS = "admin".equals(userS.getRole());
  List<Signalement> signalements =
    (List<Signalement>) request.getAttribute("signalements");
  if (signalements == null) signalements = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Signalement</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
    <% if (isAdminS) { %>
    	<a href="dashboard_admin.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
    	<a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
      	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>
   
    <% } else { %>
      	<a href="dashboard_pecheur.jsp" class="nav-link">  <img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
        <a href="captures" class="nav-link"><img alt="" src="poisson.png"> Captures</a>
    	<a href="route"   class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
      	<a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>
   
	  
    <% } %>
    <a href="logout" class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Accueil / Signalement</div>
    <h1 class="page-title">⚠️ Signalement</h1>
    <p class="page-subtitle">Signalez un probleme ou un danger observe en mer</p>
  </div>

  <% if (request.getParameter("succes") != null) { %>
  <div class="alert alert-success fade-in">✅ Signalement envoye avec succes !</div>
  <% } %>

  <% if (!isAdminS) { %>
  <div class="card fade-in fade-in-2" style="margin-bottom:20px;">
    <div class="card-header">
      <div class="card-title">✚ Nouveau signalement</div>
    </div>
    <form method="post" action="signalement">
      <div class="form-row" style="margin-bottom:14px;">
        <div class="form-group">
          <label class="form-label">Type de probleme</label>

<select name="type" class="form-control" required>
            <option value="">— Choisir —</option>
            <option value="peche">🚫 Peche illegale</option>
            <option value="meteo">🌪️ Danger meteo</option>
            <option value="securite">🆘 Securite</option>
            <option value="autre">📋 Autre</option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Localisation</label>
          <input type="text" name="localisation" class="form-control"
                 placeholder="Ex: Baie de Toamasina..."/>
        </div>
      </div>
      <div class="form-group">
        <label class="form-label">Description</label>
        <textarea name="description" class="form-control"
                  placeholder="Decrivez le probleme en detail..." required></textarea>
      </div>
      <button type="submit" class="btn btn-danger">
        📤 Envoyer le signalement
      </button>
    </form>
  </div>
  <% } %>

  <div class="fade-in fade-in-3">
    <div style="margin-bottom:16px;">
      <h2 class="page-title" style="font-size:18px;">Mes signalements</h2>
    </div>
    <div class="table-wrapper">
      <% if (signalements.isEmpty()) { %>
      <div class="empty-state">
        <div class="empty-icon">📋</div>
        <p>Aucun signalement enregistre</p>
      </div>
      <% } else { %>
      <table class="data-table">
        <thead><tr>
          <th>Type</th><th>Localisation</th><th>Description</th><th>Date</th>
        </tr></thead>
        <tbody>
          <% for (Signalement s : signalements) {
             String bc = "peche".equals(s.getType()) ? "badge-danger"
               : "meteo".equals(s.getType()) ? "badge-warning"
               : "securite".equals(s.getType()) ? "badge-blue" : "badge-gray";
          %>
          <tr>
            <td><span class="badge <%= bc %>"><%= s.getType() %></span></td>
            <td style="color:var(--text-muted)"><%= s.getLocalisation() != null ? s.getLocalisation() : "—" %></td>
            <td><%= s.getDescription() %></td>
            <td style="color:var(--text-muted); font-size:12.5px;"><%= s.getDateSignalement() %></td>
          </tr>
          <% } %>
        </tbody>
      </table>
      <% } %>
    </div>
  </div>
</div>
</body>
</html>

