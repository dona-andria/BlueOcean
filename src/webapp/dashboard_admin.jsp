<%-- ============================================
     dashboard_admin.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, java.util.List,
                 dao.UtilisateurDAO, dao.CaptureDAO,
                 dao.SignalementDAO, dao.BateauDAO" %>
<%
  Utilisateur userAdm = (Utilisateur) session.getAttribute("user");
  if (userAdm == null || !"admin".equals(userAdm.getRole())) {
    response.sendRedirect("login.jsp"); return;
  }
  int nbUsers    = new UtilisateurDAO().listerTous().size();
  int nbCaptures = new CaptureDAO().listerToutes().size();
  int nbSig      = new SignalementDAO().listerTous().size();
  int nbBateaux  = new BateauDAO().listerTous().size();
  List utilisateurs = new UtilisateurDAO().listerTous();
  List signalements = new SignalementDAO().listerTous();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Administration</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<nav class="navbar">
  <a href="dashboard_admin.jsp" class="navbar-brand">BlueOcean Admin</a>
  <div class="navbar-links">
    	<a href="gps"         class="nav-link" > <img alt="" src="marqueur-de-carte.png"> GPS</a>
    	<a href="captures" class="nav-link"><img alt="" src="voilier.png"> Captures</a>	
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png"> Signalements</a>
    <a href="logout"      class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb">Administration</div>
    <h1 class="page-title">Tableau de bord</h1>
    <p class="page-subtitle">Vue d'ensemble de la plateforme BlueOcean</p>
  </div>

  <!-- Stats -->
  <div class="stats-grid">
    <div class="stat-card fade-in fade-in-1">
      <div class="stat-icon"><img alt="" src="connexion.png"width=24px></div>
      <div class="stat-number"><%= nbUsers %></div>
      <div class="stat-label">Utilisateurs</div>
    </div>
    <div class="stat-card fade-in fade-in-2">
      <div class="stat-icon"><img alt="" src="voilier(1).png"width=24p></div>
      <div class="stat-number"><%= nbBateaux %></div>
      <div class="stat-label">Bateaux</div>
    </div>
    <div class="stat-card fade-in fade-in-3">
      <div class="stat-icon"><img alt="" src="poisson(2).png"width=24p></div>
      <div class="stat-number"><%= nbCaptures %></div>
      <div class="stat-label">Captures</div>
    </div>
    <div class="stat-card fade-in fade-in-4">
      <div class="stat-icon" style="background:#FEF2F2;"><img alt="" src="danger.png"width=24px></div>
      <div class="stat-number" style="color:var(--danger);"><%= nbSig %></div>
      <div class="stat-label">Signalements</div>
    </div>
  </div>

  <div class="divider"></div>

  <!-- Utilisateurs -->
  <div class="fade-in fade-in-2" style="margin-bottom:32px;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
      <h2 class="page-title" style="font-size:18px;"><img alt="" src="connexion.png"width=24px> Gestion des utilisateurs</h2>
    </div>
    <div class="table-wrapper">
      <table class="data-table">
        <thead><tr>
          <th>ID</th><th>Username</th><th>Role</th><th>Action</th>
        </tr></thead>
        <tbody>
          <% for (Object obj : utilisateurs) {
             model.Utilisateur u = (model.Utilisateur) obj; %>
          <tr>
            <td style="color:var(--text-muted);">#<%= u.getIdUser() %></td>
            <td><strong><%= u.getUsername() %></strong></td>
            <td>
              <span class="badge <%= "admin".equals(u.getRole()) ? "badge-admin" : "badge-teal" %>">
                <%= u.getRole() %>
              </span>
            </td>
            <td>
              <form method="post" action="admin/supprimerUser" style="display:inline">
                <input type="hidden" name="idUser" value="<%= u.getIdUser() %>"/>
                <button class="btn btn-danger btn-sm"
                  onclick="return confirm('Supprimer <%= u.getUsername() %> ?')">
                  <img alt="" src="corbeille.png"width=24px> Supprimer
                </button>
              </form>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </div>

  <!-- Signalements -->
  <div class="fade-in fade-in-3">
    <div style="margin-bottom:16px;">
      <h2 class="page-title" style="font-size:18px;"><img alt="" src="danger.png"width=24px> Derniers signalements</h2>
    </div>
    <div class="table-wrapper">
      <% if (signalements.isEmpty()) { %>
      <div class="empty-state">
        <div class="empty-icon">📋</div>
        <p>Aucun signalement</p>
      </div>
      <% } else { %>
      <table class="data-table">
        <thead><tr>
          <th>Type</th><th>Description</th><th>Localisation</th><th>Date</th>
        </tr></thead>
        <tbody>
          <% for (Object obj : signalements) {
             model.Signalement s = (model.Signalement) obj;
             String bc = "peche".equals(s.getType()) ? "badge-danger"
               : "meteo".equals(s.getType()) ? "badge-warning"
               : "securite".equals(s.getType()) ? "badge-blue" : "badge-gray";
          %>
          <tr>
            <td><span class="badge <%= bc %>"><%= s.getType() %></span></td>
            <td><%= s.getDescription() %></td>
            <td style="color:var(--text-muted)"><%= s.getLocalisation() != null ? s.getLocalisation() : "—" %></td>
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
