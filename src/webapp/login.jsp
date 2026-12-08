<%-- ============================================
     login.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Connexion</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<div class="login-page">

  <!-- Gauche : présentation -->
  <div class="login-left">
    <div class="login-left-content">
      <span class="login-logo-big">🌊</span>
      <h1>Gestion intelligente de la peche</h1>
      <p>Plateforme numerique pour les pecheurs artisanaux de Madagascar. Suivi GPS, meteo en temps reel et gestion des captures.</p>
      <div class="login-features">
        <div class="login-feature">
          <div class="login-feature-icon"><img alt="" src="carte.png" width=24px></div>
          <span>Suivi GPS de vos bateaux en temps reel</span>
        </div>
        <div class="login-feature">
          <div class="login-feature-icon"><img alt="" src="nuages-soleil.png" width=24px></div>
          <span>Alertes meteorologiques automatiques</span>
        </div>
        <div class="login-feature">
          <div class="login-feature-icon"><img alt="" src="poisson(1).png" width=24px></div>
          <span>Enregistrement et historique des captures</span>
        </div>
        <div class="login-feature">
          <div class="login-feature-icon"><img alt="" src="danger.png" width=24px></div>
          <span>Signalement de problemes en mer</span>
        </div>
      </div>
    </div>
  </div>

  <!-- Droite : formulaire -->
  <div class="login-right">
    <div class="login-form-wrap">
      <h2>Bon retour <img alt="" src="vague.png" width=24px></h2>
      <p class="login-hint">Connectez-vous a votre compte BlueOcean</p>

      <% if (request.getAttribute("erreur") != null) { %>
      <div class="alert alert-danger">
        ⚠️ <%= request.getAttribute("erreur") %>
      </div>
      <% } %>
      <% if (request.getParameter("inscription") != null) { %>
      <div class="alert alert-success">
        ✅ Inscription reussie ! Vous pouvez vous connecter.
      </div>
      <% } %>

      <form method="post" action="login">
        <div class="form-group">
          <label class="form-label">Nom d'utilisateur</label>
          <input type="text" name="username" class="form-control"
                 placeholder="Entrez votre username" required/>
        </div>
        <div class="form-group">
          <label class="form-label">Mot de passe</label>
          <input type="password" name="password" class="form-control"
                 placeholder="••••••••" required/>
        </div>
        <button type="submit" class="btn btn-primary btn-lg"
                style="width:100%; justify-content:center; margin-top:6px;">
          Se connecter
        </button>
      </form>

      <div class="login-footer">
        Pas encore inscrit ?
        <a href="inscription">Creer un compte</a>
      </div>
    </div>
  </div>
</div>
</body>
</html>
