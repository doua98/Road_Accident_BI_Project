# Road Accidents Business Intelligence Project

## 1. Présentation du projet

**Titre :** Conception et réalisation d’une solution de Business Intelligence pour l’analyse des accidents de la route, l’identification des zones accidentogènes et l’aide à la prévention.

Ce projet consiste à concevoir et réaliser une solution de Business Intelligence (BI) permettant d'exploiter les données relatives aux accidents de la route. Il vise à transformer les données brutes en informations pertinentes afin de faciliter l'analyse des accidents, l'identification des zones accidentogènes et l'aide à la prise de décision en matière de prévention routière.

La solution repose sur une architecture de traitement de données organisée en plusieurs couches : Bronze, Silver et Gold.

## 2. Objectifs du projet

Les principaux objectifs sont :

- Collecter et intégrer les données relatives aux accidents de la route.
- Nettoyer et transformer les données afin d'améliorer leur qualité.
- Identifier les facteurs associés aux accidents.
- Analyser la fréquence et la gravité des accidents.
- Identifier les zones présentant une fréquence élevée d'accidents.
- Construire un entrepôt de données adapté à l'analyse décisionnelle.
- Développer des tableaux de bord interactifs avec Power BI.
- Faciliter la prise de décision et contribuer à la prévention routière.

## 3. Source des données

Le projet utilise le jeu de données **Road Traffic Accidents (RTA Dataset)** disponible sur Kaggle.

Lien : https://www.kaggle.com/datasets/saurabhshahane/road-traffic-accidents

Le fichier principal utilisé est `RTA Dataset.csv`.

Les données contiennent notamment des informations sur :
- L'heure et le jour de l'accident.
- Les caractéristiques des conducteurs.
- Les caractéristiques des véhicules.
- Les conditions météorologiques et routières.
- Le lieu ou la zone de l'accident.
- Le nombre de véhicules et de victimes.
- Les causes et la gravité des accidents.

**Limitation :** le jeu de données ne fournit pas de coordonnées géographiques précises ni de date complète pour chaque accident. Les analyses géographiques seront donc basées sur les zones déclarées dans le jeu de données.

## 4. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Python | Extraction, nettoyage et transformation des données |
| PostgreSQL | Stockage des données et entrepôt décisionnel |
| Apache Airflow | Orchestration des traitements |
| dbt | Transformation et modélisation des données |
| Great Expectations | Validation de la qualité des données |
| Docker | Conteneurisation et gestion de l'environnement |
| Power BI | Création des tableaux de bord interactifs |

## 5. Architecture du projet

La solution adopte une architecture Medallion composée de trois couches :

### Bronze
Stockage des données brutes importées depuis le fichier CSV original.

### Silver
Nettoyage, standardisation et validation des données avec Python, Great Expectations et dbt.

### Gold
Construction des tables analytiques, notamment les tables de faits et de dimensions, dans PostgreSQL.

### Visualisation
Connexion de Power BI à la couche Gold afin de créer des tableaux de bord décisionnels.

Apache Airflow assure l'orchestration des différentes étapes du pipeline.

## 6. Structure du projet

```text
Road_Accidents_BI_Project/
│
├── data/                  # Jeux de données
├── airflow/               # DAGs et configuration Airflow
├── src/                   # Scripts Python ETL et validation
├── dbt/                   # Modèles de transformation dbt
├── sql/                   # Scripts SQL et schémas
├── powerbi/               # Rapports et tableaux de bord
├── docs/                  # Documentation
│
├── .env                   # Variables d'environnement
├── .gitignore             # Fichiers exclus de Git
├── docker-compose.yml     # Services Docker
└── README.md              # Documentation du projet
```

## 7. Installation et configuration

Les étapes suivantes décrivent l'installation prévue de l'environnement. Les commandes seront ajustées selon la configuration finale du projet.

### Prérequis

Installer les outils suivants :

- Python 3.10 ou version compatible avec les dépendances retenues.
- Docker Desktop.
- Visual Studio Code.
- Git.
- Power BI Desktop.
- PostgreSQL et dbt via l'environnement Docker lorsque leur configuration sera finalisée.

### Étape 1 : Récupération du projet

Cloner le dépôt Git :

```bash
git clone <URL_DU_DEPOT>
cd Road_Accidents_BI_Project
```

### Étape 2 : Configuration des variables d'environnement

Créer un fichier `.env` à la racine du projet et y définir les paramètres nécessaires :

```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_password
POSTGRES_DB=road_accidents
POSTGRES_PORT=5432
```

Les paramètres seront complétés selon les services utilisés.

Ne jamais publier le fichier `.env` contenant des informations confidentielles.

### Étape 3 : Préparation des données

Télécharger le dataset depuis Kaggle et placer le fichier `RTA Dataset.csv` dans le dossier `data/`.

### Étape 4 : Construction et démarrage des services

Construire les images Docker :

```bash
docker compose build
```

Démarrer les services :

```bash
docker compose up -d
```

Vérifier leur état :

```bash
docker compose ps
```

### Étape 5 : Exécution du pipeline

Le pipeline sera exécuté à l'aide d'Apache Airflow.

Les principales étapes sont :

1. Extraction du fichier CSV.
2. Chargement des données dans la couche Bronze.
3. Nettoyage et validation des données.
4. Transformation des données avec dbt.
5. Construction des tables analytiques dans la couche Gold.
6. Vérification des résultats dans PostgreSQL.

### Étape 6 : Visualisation avec Power BI

Connecter Power BI à PostgreSQL et sélectionner les tables analytiques de la couche Gold pour créer les tableaux de bord.

## 8. Exemples d'analyses attendues

Les tableaux de bord permettront notamment d'étudier :

- Le nombre d'accidents selon le jour et l'heure.
- La répartition des accidents selon leur gravité.
- Les zones présentant une fréquence élevée d'accidents.
- Les conditions météorologiques et routières associées aux accidents.
- Les causes déclarées des accidents.
- Le nombre de véhicules et de victimes impliqués.

## 9. Résultats attendus

À la fin du projet, la solution devra fournir :

- Un pipeline ETL automatisé.
- Une base de données organisée selon l'architecture Medallion.
- Un entrepôt de données décisionnel.
- Des données nettoyées et validées.
- Des tableaux de bord Power BI interactifs.
- Des indicateurs facilitant l'analyse des accidents et l'aide à la prévention.

## 10. État d'avancement

Le projet est actuellement en phase de conception et de mise en place de l'environnement technique. Les fonctionnalités, les commandes d'installation et les procédures d'exécution seront mises à jour au fur et à mesure de leur implémentation et de leur validation.