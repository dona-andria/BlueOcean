<%-- ============================================
     gps.jsp
     ============================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Utilisateur, model.Bateau, java.util.List" %>
<%
  Utilisateur userGps = (Utilisateur) session.getAttribute("user");
  if (userGps == null) { response.sendRedirect("login.jsp"); return; }
  List<Bateau> bateaux = (List<Bateau>) request.getAttribute("bateaux");
  if (bateaux == null) bateaux = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>BlueOcean — GPS</title>
  <link rel="stylesheet" href="blueocean.css"/>
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
</head>
<body>


<nav class="navbar">
  <a href="#" class="navbar-brand">BlueOcean</a>
  <div class="navbar-links">
   		<a href="dashboard_pecheur.jsp"   class="nav-link"><img alt="" src="cheminee-de-la-maison.png"> Accueil</a>
      	<a href="gps"         class="nav-link" > <img alt="" src="poisson.png"> Capture</a>
   		<a href="captures" class="nav-link"><img alt="" src="voilier.png"> Bateau</a>
	    <a href="meteo"       class="nav-link"><img alt="" src="nuages-soleil.png"> Meteo</a>
	    <a href="route"   class="nav-link"><img alt="" src="suivi-de-localisation-sur-la-carte.png"> Route</a>
	    <a href="signalement" class="nav-link"><img alt="" src="statistiques.png"> Planning</a>     	
	    <a href="signalement" class="nav-link"><img alt="" src="avertissement-triangulaire.png">Signaler</a>
    <a href="logout"   class="nav-link nav-logout">Deconnexion</a>
  </div>
</nav>

<div class="container">
  <div class="page-header fade-in fade-in-1">
    <div class="breadcrumb"><a href="dashboard_pecheur.jsp">Accueil</a> / GPS</div>
    <h1 class="page-title"><img alt="" src="marqueur-de-carte.png"> Suivi GPS</h1>
    <p class="page-subtitle">Cliquez sur la carte ou activez la geolocalisation pour enregistrer votre position</p>
  </div>

  <div class="fade-in fade-in-2">
    <div id="map"></div>
  </div>

  <div class="card fade-in fade-in-3">
    <div class="card-header">
      <div class="card-title">📡 Envoyer ma position</div>
    </div>

    <% if (bateaux == null || bateaux.isEmpty()) { %>
    <div class="alert alert-warning">
      ⚠️ Vous n'avez pas encore de bateau enregistre.
      <a href="bateau" style="color:var(--primary); font-weight:600;">
        Ajouter un bateau →
      </a>
    </div>
    <% } else { %>
    <div class="form-row">
      <div class="form-group">
        <label class="form-label">Bateau</label>
        <select id="idBateau" class="form-control">
          <% for (Bateau b : bateaux) { %>
          <option value="<%= b.getIdBateau() %>">
            ⛵ <%= b.getTypeBateau() %> — #<%= b.getIdBateau() %>
          </option>
          <% } %>
        </select>
      </div>
      <div class="form-group" style="max-width:160px;">
        <label class="form-label">Latitude</label>
        <input type="number" id="lat" step="0.0001" class="form-control" placeholder="-18.9137"/>
      </div>
      <div class="form-group" style="max-width:160px;">
        <label class="form-label">Longitude</label>
        <input type="number" id="lng" step="0.0001" class="form-control" placeholder="47.5361"/>
      </div>
      <div>
        <button onclick="envoyerPosition()" class="btn btn-primary">
          📡 Envoyer
        </button>
      </div>
    </div>
    <% } %>
    <div id="msg" style="margin-top:14px;"></div>
  </div>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
var map = L.map('map').setView([-18.9137, 47.5361], 6);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  attribution: '© OpenStreetMap'
}).addTo(map);
var marker = null;

if (navigator.geolocation) {
  navigator.geolocation.getCurrentPosition(function(pos) {
    var lat = pos.coords.latitude, lng = pos.coords.longitude;
    document.getElementById('lat').value = lat.toFixed(6);
    document.getElementById('lng').value = lng.toFixed(6);
    marker = L.marker([lat, lng]).addTo(map)
      .bindPopup('<b> Votre position</b>').openPopup();
    map.setView([lat, lng], 12);
  }, function() {
    document.getElementById('msg').innerHTML =
      '<div class="alert alert-warning"> <img alt="" src="danger.png">Geolocalisation non disponible — cliquez sur la carte</div>';
  }, { enableHighAccuracy: true, timeout: 10000 });
}

map.on('click', function(e) {
  var lat = e.latlng.lat.toFixed(6), lng = e.latlng.lng.toFixed(6);
  document.getElementById('lat').value = lat;
  document.getElementById('lng').value = lng;
  if (marker) marker.setLatLng([lat, lng]);
  else marker = L.marker([lat, lng]).addTo(map).bindPopup('<img alt="" src="marqueur-de-carte.png"> Position selectionnee').openPopup();
  document.getElementById('msg').innerHTML =
    '<div class="alert alert-info"><img alt="" src="marqueur-de-carte.png"> Position : ' + lat + ', ' + lng + '</div>';
});

function envoyerPosition() {
  var idBateau = document.getElementById('idBateau')?.value;
  var lat = document.getElementById('lat').value;
  var lng = document.getElementById('lng').value;
  if (!lat || !lng) {
    document.getElementById('msg').innerHTML =
      '<div class="alert alert-danger"> Cliquez sur la carte ou activez la geolocalisation.</div>';
    return;
  }
  document.getElementById('msg').innerHTML = '<div class="alert alert-info">⏳ Envoi en cours...</div>';
  fetch('gps', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: 'idBateau=' + idBateau + '&latitude=' + lat + '&longitude=' + lng
  })
  .then(r => r.json())
  .then(data => {
    document.getElementById('msg').innerHTML = data.status === 'ok'
      ? '<div class="alert alert-success"> Position enregistree avec succes !</div>'
      : '<div class="alert alert-danger"> ' + (data.message || 'Erreur') + '</div>';
  })
  .catch(() => {
    document.getElementById('msg').innerHTML =
      '<div class="alert alert-danger">❌ Erreur reseau.</div>';
  });
}
</script>
</body>
</html>

