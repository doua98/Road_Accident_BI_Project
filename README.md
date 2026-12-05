# Road Accidents Business Intelligence Project

## 1. Présentation du projet

**Titre :** Conception et réalisation d’une solution de Business Intelligence pour l’analyse des accidents de la route, l’identification des zones accidentogènes et l’aide à la prévention.

Ce projet consiste à concevoir et à réaliser une solution de Business Intelligence permettant d'exploiter les données relatives aux accidents de la route. Il vise à transformer les données brutes en informations pertinentes afin de faciliter l'analyse des accidents, l'étude de leur gravité et l'identification des facteurs associés, dans le but de contribuer à la prévention routière.

La solution repose sur une architecture de données organisée en trois couches : **Bronze, Silver et Gold**. Elle intègre un pipeline ETL orchestré avec Apache Airflow, des transformations analytiques réalisées avec dbt, des contrôles de qualité avec Great Expectations et un entrepôt de données PostgreSQL.

Les résultats sont exploités à travers des tableaux de bord interactifs développés avec Power BI.

## 2. Objectifs du projet

Les principaux objectifs sont :

- Collecter et intégrer les données relatives aux accidents de la route.
- Nettoyer et transformer les données afin d'améliorer leur qualité.
- Identifier les facteurs associés aux accidents.
- Analyser la fréquence et la gravité des accidents.
- Étudier les zones déclarées présentant une fréquence élevée d'accidents.
- Construire un entrepôt de données adapté à l'analyse décisionnelle.
- Automatiser et orchestrer les traitements de données.
- Contrôler la qualité et la cohérence des données.
- Développer des tableaux de bord interactifs avec Power BI.
- Faciliter l'analyse et la prise de décision en matière de prévention routière.

## 3. Source des données

Le projet utilise le jeu de données **Road Traffic Accidents (RTA Dataset)** disponible sur Kaggle.

**Lien :** https://www.kaggle.com/datasets/saurabhshahane/road-traffic-accidents

**Fichier principal :** `RTA Dataset.csv`

Le dataset original contient 12 316 enregistrements et 32 colonnes.

Les données comprennent notamment :

- Le jour et l'heure de l'accident.
- Les caractéristiques des conducteurs.
- Les caractéristiques des véhicules.
- Les conditions météorologiques.
- L'état de la chaussée et les conditions routières.
- Les informations relatives aux zones et aux intersections.
- Le nombre de véhicules et de victimes.
- La gravité des accidents.

**Limites des données :**

Le dataset ne fournit pas de coordonnées géographiques GPS précises ni de date complète fiable pour chaque accident. Les analyses géographiques reposent donc sur les informations de localisation déclarées dans les données.

Les résultats représentent des fréquences observées et ne permettent pas, à eux seuls, de mesurer le risque réel d'accident ou d'établir des relations de causalité.

## 4. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Python | Extraction, nettoyage et préparation des données |
| PostgreSQL | Stockage des données et entrepôt décisionnel |
| Apache Airflow | Orchestration du pipeline ETL |
| dbt | Transformation et modélisation des données |
| Great Expectations | Validation de la qualité des données |
| Docker | Conteneurisation et gestion des services |
| FastAPI | Mise à disposition d'une API interne pour déclencher les traitements dbt |
| Power BI | Création des tableaux de bord interactifs |
| Git / GitHub | Gestion des versions et partage du projet |
| GitHub Actions | Automatisation des vérifications du code |
| Jupyter Notebook | Analyse exploratoire des données (EDA) |

## 5. Architecture du projet

La solution adopte une architecture Medallion composée de trois couches : Bronze, Silver et Gold.

### 5.1. Architecture globale

Le schéma suivant présente l'architecture globale de la solution, depuis les données sources jusqu'à leur exploitation dans Power BI.

![Architecture globale du projet](assets/diagrams/Architecture.png)

### 5.2. Couche Bronze

Cette couche permet de conserver les données brutes importées depuis le fichier CSV original, avant leur transformation.

Elle représente la source initiale utilisée par les traitements ETL.

### 5.3. Couche Silver

Cette couche contient les données nettoyées et préparées.

Les traitements comprennent notamment :

- Le nettoyage des valeurs.
- La standardisation des données.
- La préparation des informations pour les transformations analytiques.
- Le chargement des données dans PostgreSQL.

Python est utilisé pour les opérations de préparation et de chargement.

### 5.4. Couche Gold

Cette couche représente l'entrepôt de données décisionnel dans PostgreSQL.

Elle contient une table de faits et quatre tables de dimensions :

- `fact_accidents` : informations analytiques relatives aux accidents.
- `dim_location` : informations sur les zones.
- `dim_road` : caractéristiques des routes et des intersections.
- `dim_time_conditions` : informations temporelles et conditions associées.
- `dim_vehicle` : caractéristiques des véhicules.

Les modèles dbt construisent les tables analytiques dans leurs schémas de destination. Un traitement de publication intègre ensuite les résultats dans l'entrepôt Gold utilisé par Power BI, tout en préservant les identifiants des dimensions existantes.

### 5.5. Schéma en étoile

Le modèle décisionnel de la couche Gold repose sur un schéma en étoile.

La table de faits `fact_accidents` est associée aux quatre dimensions permettant d'analyser les accidents selon leur localisation, les caractéristiques routières, les conditions temporelles et les véhicules.

![Schéma en étoile](assets/diagrams/Shema_etoile.png)

### 5.6. Orchestration et visualisation

Apache Airflow orchestre les différentes étapes du pipeline ETL.

Une API interne développée avec FastAPI permet à Airflow de déclencher les commandes dbt de manière authentifiée.

Power BI se connecte à la couche Gold de PostgreSQL afin d'exploiter les données et de présenter les indicateurs sous forme de tableaux de bord interactifs.

## 6. Fonctionnement du pipeline ETL

Le pipeline est orchestré avec Apache Airflow à travers un DAG composé de sept tâches exécutées dans l'ordre suivant :

1. **extract_data :** récupération des données sources.
2. **clean_data :** nettoyage et préparation des données.
3. **load_silver :** chargement des données préparées dans la couche Silver.
4. **run_dbt :** déclenchement de l'exécution des modèles et des tests dbt à travers l'API interne.
5. **publish_dbt_gold :** publication des résultats dbt dans l'entrepôt Gold.
6. **validate_gold :** vérification des volumes de données, de l'unicité des identifiants et des relations entre les tables.
7. **great_expectations_validation :** exécution des contrôles finaux de qualité des données.

Le DAG Airflow permet de suivre l'exécution des tâches et de vérifier leur état.

L'intégration dbt est réalisée à travers un service Analytics interne. L'accès à l'API est protégé par un jeton d'authentification stocké dans les variables d'environnement.

## 7. Structure du projet

```text
Road_Accidents_BI_Project/
│
├── .github/
│   └── workflows/
│       └── ci.yml                 # Workflow GitHub Actions
│
├── airflow/                       # DAGs et configuration Airflow
│
├── assets/
│   ├── diagrams/                  # Schémas d'architecture et modèle décisionnel
│   │   ├── Architecture.png
│   │   └── Shema_etoile.png
│   │
│   └── screenshots/               # Captures d'écran et preuves du projet
│       ├── airflow/
│       ├── database/
│       ├── powerbi/
│       └── validation/
│
├── data/                          # Données sources et données traitées
│
├── dbt/                           # Projet dbt et modèles analytiques
│
├── docs/                          # Documentation et rapport du projet
│
├── notebooks/
│   └── Road_Accidents_Analysis.ipynb  # Analyse exploratoire des données
│
├── powerbi/                       # Rapports et tableaux de bord Power BI
│
├── sql/                           # Scripts SQL
│   └── 03_publish_dbt_gold.sql    # Publication des résultats dbt dans Gold
│
├── src/                           # Scripts Python ETL et qualité
│   ├── analytics_api.py           # API interne pour l'exécution de dbt
│   └── quality/
│       └── validate_data.py       # Contrôles Great Expectations
│
├── .env                           # Variables d'environnement (non publié)
├── .gitignore                     # Fichiers exclus de Git
├── Dockerfile.analytics           # Image Docker du service Analytics
├── docker-compose.yml             # Configuration des services Docker
├── requirements.txt               # Dépendances Python
└── README.md                      # Documentation principale
```

## 8. Installation et configuration

### 8.1. Prérequis

Installer les outils suivants :

- Git.
- Docker Desktop avec Docker Compose.
- Power BI Desktop.
- Un éditeur de code, par exemple Visual Studio Code.

Python, PostgreSQL, Apache Airflow et dbt sont utilisés dans l'environnement du projet. Les services et dépendances nécessaires sont gérés selon la configuration Docker du dépôt.

### 8.2. Cloner le dépôt

```bash
git clone https://github.com/doua98/Road_Accident_BI_Project.git
cd Road_Accident_BI_Project
```

### 8.3. Configurer les variables d'environnement

Créer un fichier `.env` à la racine du projet en utilisant les paramètres correspondant à la configuration Docker.

Exemple indicatif :

```env
POSTGRES_USER=your_user
POSTGRES_PASSWORD=your_password
POSTGRES_DB=your_database

ANALYTICS_API_TOKEN=your_secure_random_token
```

Les noms et valeurs doivent correspondre à ceux attendus par le fichier `docker-compose.yml`.

Le jeton `ANALYTICS_API_TOKEN` doit être configuré pour le service Analytics et les services Airflow qui communiquent avec lui.

**Important :** ne jamais publier le fichier `.env`, les mots de passe ou les autres informations confidentielles sur GitHub.

### 8.4. Préparer le dataset

Télécharger le dataset depuis Kaggle et placer le fichier CSV dans le répertoire de données attendu par le pipeline.

Vérifier que le nom du fichier et son emplacement correspondent à la configuration du projet.

### 8.5. Construire et démarrer les services

Depuis le répertoire principal du projet, exécuter :

```powershell
docker compose build
```

Démarrer les services :

```powershell
docker compose up -d
```

Vérifier leur état :

```powershell
docker compose ps
```

### 8.6. Accéder à Apache Airflow

Ouvrir l'interface Airflow dans un navigateur :

http://127.0.0.1:8080/home

Depuis l'interface, consulter le DAG `road_accidents_pipeline` et suivre l'exécution des différentes tâches.

## 9. Exécution des transformations et validation

Les commandes suivantes sont exécutées depuis le répertoire racine du projet.

### 9.1. Exécuter les modèles dbt

```powershell
docker compose run --rm analytics dbt run --project-dir /app/dbt --profiles-dir /root/.dbt
```

Cette commande exécute les modèles dbt et construit les tables analytiques.

### 9.2. Exécuter les tests dbt

```powershell
docker compose run --rm analytics dbt test --project-dir /app/dbt --profiles-dir /root/.dbt
```

Cette commande vérifie les contraintes et les règles de qualité définies dans le projet dbt.

### 9.3. Exécuter Great Expectations

```powershell
docker compose run --rm analytics python /app/src/quality/validate_data.py
```

Le script effectue cinq contrôles de qualité portant notamment sur :

- Le nombre d'enregistrements.
- L'absence de valeurs nulles dans l'identifiant des accidents.
- L'unicité de l'identifiant.
- La présence de la gravité.
- La validité des catégories de gravité.

### 9.4. Exécuter le pipeline Airflow

Le pipeline complet peut être déclenché depuis l'interface Airflow ou avec la commande suivante :

```powershell
docker compose exec airflow-scheduler airflow dags trigger road_accidents_pipeline
```

Airflow exécute les sept tâches dans l'ordre défini dans le DAG.

### 9.5. Vérifier les données dans PostgreSQL

Les tables de la couche Gold peuvent être consultées dans PostgreSQL afin de vérifier leur structure, leur contenu et leurs relations.

Exemple de vérification du nombre d'enregistrements :

```powershell
docker compose exec postgres psql -U rta_user -d road_accidents_dw -c "SELECT (SELECT COUNT(*) FROM silver.accidents_clean) AS silver_count, (SELECT COUNT(*) FROM dbt_gold_gold.fact_accidents) AS dbt_count, (SELECT COUNT(*) FROM gold.fact_accidents) AS gold_count;"
```

## 10. Tableaux de bord Power BI

Le projet comprend un rapport Power BI organisé en quatre pages analytiques.

### 10.1. Overview

Présentation générale des indicateurs :

- Nombre total d'accidents.
- Nombre de victimes.
- Répartition selon la gravité.
- Indicateurs globaux de synthèse.

### 10.2. Accident Patterns

Analyse des tendances observées :

- Répartition des accidents par jour.
- Répartition par heure.
- Analyse des périodes présentant une fréquence élevée d'accidents.

### 10.3. Environment & Road

Étude des conditions associées aux accidents :

- Conditions météorologiques.
- État de la chaussée.
- Conditions de luminosité.
- Caractéristiques de l'environnement routier.

### 10.4. Vehicles & Junctions

Analyse des caractéristiques des accidents selon :

- Les catégories de véhicules.
- Les types d'intersections.
- Les caractéristiques routières disponibles.

Les tableaux de bord permettent de filtrer et de comparer les indicateurs afin de faciliter l'exploration des données.

## 11. Résultats et validation

Les principaux résultats obtenus lors de la validation du projet sont les suivants :

| Élément vérifié | Résultat |
|---|---:|
| Enregistrements dans la couche Silver | 12 316 |
| Enregistrements dans la table de faits dbt | 12 316 |
| Enregistrements dans la table de faits Gold | 12 316 |
| Identifiants d'accidents distincts | 12 316 |
| Relations manquantes dans la table de faits | 0 |
| Modèles dbt exécutés avec succès | 6 |
| Tests dbt réussis | 20/20 |
| Contrôles Great Expectations réussis | 5/5 |
| Tâches Airflow exécutées avec succès | 7/7 |

Le pipeline complet a été exécuté avec succès. Les sept tâches Airflow ont atteint l'état `success`.

Les résultats confirment le bon fonctionnement des transformations, de la publication des données dans Gold et des contrôles exécutés sur les données du projet.

Les zones inconnues ou mal renseignées sont conservées dans les limites de la qualité du dataset et doivent être prises en compte lors de l'interprétation des analyses.

## 12. Automatisation et gestion des versions

### 12.1. Git et GitHub

Git est utilisé pour suivre les modifications du projet et GitHub permet de partager le code et la documentation.

Le dépôt est disponible à l'adresse suivante :

https://github.com/doua98/Road_Accident_BI_Project

### 12.2. GitHub Actions

Le projet intègre un workflow d'intégration continue situé dans :

`.github/workflows/ci.yml`

Ce workflow est déclenché lors :

- D'un push sur la branche `main`.
- De l'ouverture d'une Pull Request vers la branche `main`.

Il effectue notamment les opérations suivantes :

1. Récupération du dépôt.
2. Configuration de Python 3.12.
3. Installation des dépendances nécessaires aux vérifications.
4. Vérification de la syntaxe des fichiers Python avec `compileall`.

Cette automatisation permet de détecter certaines erreurs de syntaxe avant l'intégration des modifications dans le projet.

### 12.3. Captures d'écran et preuves de fonctionnement

Les preuves de réalisation sont disponibles dans le répertoire :

```text
assets/screenshots/
```

Il contient notamment :

- Les captures des tableaux de bord Power BI.
- Les captures de l'exécution du DAG Airflow.
- Les structures et résultats des tables PostgreSQL.
- Les résultats des commandes dbt.
- Les résultats des contrôles Great Expectations.
- Les preuves de validation du projet.

## 13. Limites et perspectives d'amélioration

Certaines limites du dataset influencent les analyses possibles :

- Absence de coordonnées GPS précises.
- Absence de date complète fiable pour chaque accident.
- Présence de valeurs inconnues ou mal renseignées.
- Absence de données d'exposition au trafic permettant de calculer un risque réel par zone.

Les améliorations possibles comprennent :

- Intégrer des données géographiques fiables pour une cartographie plus précise.
- Ajouter des données de trafic afin de comparer les taux d'accidents.
- Enrichir le dataset avec des sources externes.
- Améliorer les analyses temporelles avec des dates complètes.
- Ajouter de nouveaux indicateurs et fonctionnalités décisionnelles.
- Enrichir les contrôles automatisés du workflow CI.
- Développer de nouvelles fonctionnalités analytiques dans Power BI.

## 14. Conclusion

Ce projet a permis de mettre en place une solution de Business Intelligence dédiée à l'analyse des accidents de la route.

L'utilisation de Python, PostgreSQL, Apache Airflow, dbt, Great Expectations, Docker, FastAPI, GitHub Actions et Power BI permet de couvrir les principales étapes d'un processus décisionnel : collecte, préparation, transformation, validation, stockage et visualisation des données.

La solution fournit une base analytique structurée et des tableaux de bord interactifs permettant d'explorer les caractéristiques et la gravité des accidents, ainsi que les zones déclarées dans le dataset.

L'automatisation du pipeline et les contrôles de qualité contribuent à assurer la cohérence des traitements et la fiabilité des résultats produits.

Elle constitue ainsi un outil d'aide à l'analyse et à la réflexion sur la prévention routière.