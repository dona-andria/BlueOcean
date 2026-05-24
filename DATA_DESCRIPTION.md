# Description des données — BlueOcean

## Source
Données synthétiques générées pour le projet BlueOcean (L2 SIO — 2025/2026).
Basées sur des coordonnées géographiques réelles de Madagascar.

## Fichiers

### 1. captures_synthetiques.csv
- **Lignes** : 100 captures
- **Période** : Janvier 2025 — Juillet 2025
- **Colonnes** : idCapture, idPecheur, typePoisson, poids, dateCapture
- **Pêcheurs** : 5 pêcheurs (idPecheur 1 à 5)
- **Espèces** : Thon, Capitaine, Mérou, Sardine, Espadon
- **Poids** : 4.2 kg à 34.7 kg (distribution réaliste)
- **Usage** : Test module Captures + analyse CaptureService

### 2. positions_gps.csv
- **Lignes** : 200 positions GPS
- **Période** : Janvier 2025 — Décembre 2025
- **Colonnes** : idPosition, idBateau, latitude, longitude, datePosition
- **Bateaux** : 5 bateaux (idBateau 1 à 5)
- **Zone géographique** : Périmètre maritime Madagascar
  - Latitude  : [-24.0, -12.0] degrés
  - Longitude : [43.0, 51.0] degrés
- **Usage** : Test module GPS + TableHachageGPS + validation périmètre

### 3. zones_peche.json
- **Zones** : 5 zones de pêche avec coordonnées réelles
- **Données par zone** : coût carburant, capture attendue, espèces, saisonnalité
- **Historique mensuel** : 12 mois de captures moyennes par zone
- **Graphe maritime** : 8 noeuds + 9 arêtes avec distances en km
- **Statistiques globales** : agrégats sur l'ensemble des données
- **Usage** : Test Dijkstra + OptimiseurPlanningPeche + GrapheMaritime

### 4. blueocean.sql
- Script SQL complet de création de la base de données
- Tables : Utilisateur, Pecheur, Bateau, Capture, PositionGPS, Alerte, Signalement
- Données de test incluses

## Méthode de génération
Les positions GPS ont été générées en partant des ports réels de Madagascar
(Toamasina, Mahajanga, Nosy Be, Toliara, Morondava) avec des trajectoires
simulées vers les zones de pêche. Les captures ont été générées avec une
distribution aléatoire réaliste basée sur les espèces côtières malgaches.
