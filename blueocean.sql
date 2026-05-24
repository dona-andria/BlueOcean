-- phpMyAdmin SQL Dump
-- version 5.2.1deb3
-- https://www.phpmyadmin.net/
--
-- Hôte : localhost:3306
-- Généré le : jeu. 23 avr. 2026 à 08:50
-- Version du serveur : 8.0.45-0ubuntu0.24.04.1
-- Version de PHP : 8.3.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `blueocean`
--

-- --------------------------------------------------------

--
-- Structure de la table `Alerte`
--

CREATE TABLE `Alerte` (
  `idAlerte` int NOT NULL,
  `message` text,
  `dateAlerte` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `Bateau`
--

CREATE TABLE `Bateau` (
  `idBateau` int NOT NULL,
  `idPecheur` int DEFAULT NULL,
  `typeBateau` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `Capture`
--

CREATE TABLE `Capture` (
  `idCapture` int NOT NULL,
  `idPecheur` int DEFAULT NULL,
  `typePoisson` varchar(100) DEFAULT NULL,
  `poids` double DEFAULT NULL,
  `dateCapture` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `Pecheur`
--

CREATE TABLE `Pecheur` (
  `idPecheur` int NOT NULL,
  `nom` varchar(100) DEFAULT NULL,
  `CIN` varchar(50) DEFAULT NULL,
  `telephone` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `PositionGPS`
--

CREATE TABLE `PositionGPS` (
  `idPosition` int NOT NULL,
  `idBateau` int DEFAULT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `datePosition` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `Utilisateur`
--

CREATE TABLE `Utilisateur` (
  `idUser` int NOT NULL,
  `username` varchar(50) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `role` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `Alerte`
--
ALTER TABLE `Alerte`
  ADD PRIMARY KEY (`idAlerte`);

--
-- Index pour la table `Bateau`
--
ALTER TABLE `Bateau`
  ADD PRIMARY KEY (`idBateau`),
  ADD KEY `idPecheur` (`idPecheur`);

--
-- Index pour la table `Capture`
--
ALTER TABLE `Capture`
  ADD PRIMARY KEY (`idCapture`),
  ADD KEY `idPecheur` (`idPecheur`);

--
-- Index pour la table `Pecheur`
--
ALTER TABLE `Pecheur`
  ADD PRIMARY KEY (`idPecheur`);

--
-- Index pour la table `PositionGPS`
--
ALTER TABLE `PositionGPS`
  ADD PRIMARY KEY (`idPosition`),
  ADD KEY `idBateau` (`idBateau`);

--
-- Index pour la table `Utilisateur`
--
ALTER TABLE `Utilisateur`
  ADD PRIMARY KEY (`idUser`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `Alerte`
--
ALTER TABLE `Alerte`
  MODIFY `idAlerte` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `Bateau`
--
ALTER TABLE `Bateau`
  MODIFY `idBateau` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `Capture`
--
ALTER TABLE `Capture`
  MODIFY `idCapture` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `Pecheur`
--
ALTER TABLE `Pecheur`
  MODIFY `idPecheur` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `PositionGPS`
--
ALTER TABLE `PositionGPS`
  MODIFY `idPosition` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `Utilisateur`
--
ALTER TABLE `Utilisateur`
  MODIFY `idUser` int NOT NULL AUTO_INCREMENT;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `Bateau`
--
ALTER TABLE `Bateau`
  ADD CONSTRAINT `Bateau_ibfk_1` FOREIGN KEY (`idPecheur`) REFERENCES `Pecheur` (`idPecheur`);

--
-- Contraintes pour la table `Capture`
--
ALTER TABLE `Capture`
  ADD CONSTRAINT `Capture_ibfk_1` FOREIGN KEY (`idPecheur`) REFERENCES `Pecheur` (`idPecheur`);

--
-- Contraintes pour la table `PositionGPS`
--
ALTER TABLE `PositionGPS`
  ADD CONSTRAINT `PositionGPS_ibfk_1` FOREIGN KEY (`idBateau`) REFERENCES `Bateau` (`idBateau`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
