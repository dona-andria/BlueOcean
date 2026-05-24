<%-- ============================================
     inscription.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — Inscription</title>
  <link rel="stylesheet" href="blueocean.css"/>
</head>
<body>
<div class="login-page">
  <div class="login-left">
    <div class="login-left-content">
      <span class="login-logo-big">🌊</span>
      <h1>Rejoignez BlueOcean</h1>
      <p>Creez votre compte pecheur et accedeez a tous les outils de la plateforme numerique de gestion de la peche artisanale.</p>
    </div>
  </div>
  <div class="login-right">
    <div class="login-form-wrap" style="max-width:420px;">
      <h2>Creer un compte</h2>
      <p class="login-hint">Remplissez vos informations personnelles</p>

      <% if (request.getAttribute("erreur") != null) { %>
      <div class="alert alert-danger">⚠️ <%= request.getAttribute("erreur") %></div>
      <% } %>

      <form method="post" action="inscription">
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Nom complet</label>
            <input type="text" name="nom" class="form-control"
                   placeholder="Jean Rakoto" required/>
          </div>
          <div class="form-group">
            <label class="form-label">CIN</label>
            <input type="text" name="cin" class="form-control"
                   placeholder="Numero CIN" required/>
          </div>
        </div>
        <div class="form-group">
          <label class="form-label">Telephone</label>
          <input type="text" name="telephone" class="form-control"
                 placeholder="034 XX XXX XX" required/>
        </div>
        <div class="form-group">
          <label class="form-label">Nom d'utilisateur</label>
          <input type="text" name="username" class="form-control"
                 placeholder="Username unique" required/>
        </div>
        <div class="form-group">
          <label class="form-label">Mot de passe</label>
          <input type="password" name="password" class="form-control"
                 placeholder="Minimum 6 caracteres" required/>
        </div>
        <button type="submit" class="btn btn-primary btn-lg"
                style="width:100%; justify-content:center; margin-top:6px;">
          Creer mon compte
        </button>
      </form>
      <div class="login-footer">
        Deja inscrit ? <a href="login">Se connecter</a>
      </div>
    </div>
  </div>
</div>
</body>
</html>
