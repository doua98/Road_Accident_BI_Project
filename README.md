# Road Accidents Business Intelligence Project

## 1. Présentation du projet

**Titre :** Conception et réalisation d’une solution de Business Intelligence pour l’analyse des accidents de la route, l’identification des zones accidentogènes et l’aide à la prévention.

Ce projet consiste à concevoir et réaliser une solution de Business Intelligence permettant d'exploiter les données relatives aux accidents de la route. Il vise à transformer les données brutes en informations pertinentes afin de faciliter l'analyse des accidents, l'étude de leur gravité et l'identification des facteurs associés, dans le but de contribuer à la prévention routière.

La solution repose sur une architecture de données organisée en trois couches : **Bronze, Silver et Gold**, ainsi que sur un pipeline ETL orchestré avec Apache Airflow. Les données sont transformées et stockées dans PostgreSQL, puis exploitées à travers des tableaux de bord interactifs développés avec Power BI.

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

Fichier principal : `RTA Dataset.csv`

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

Le dataset ne fournit pas de coordonnées géographiques GPS précises ni de date complète fiable pour chaque accident. Les analyses géographiques reposent donc sur les informations de localisation déclarées dans les données. Les résultats représentent des fréquences observées et ne permettent pas, à eux seuls, de mesurer le risque réel d'accident ou d'établir des relations de causalité.

## 4. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Python | Extraction, nettoyage et préparation des données |
| PostgreSQL | Stockage des données et entrepôt décisionnel |
| Apache Airflow | Orchestration du pipeline ETL |
| dbt | Transformation et modélisation des données |
| Great Expectations | Validation de la qualité des données |
| Docker | Conteneurisation et gestion des services |
| Power BI | Création des tableaux de bord interactifs |
| Git / GitHub | Gestion des versions et partage du projet |
| Jupyter Notebook | analyse exploratoire des données (EDA).

## 5. Architecture du projet

La solution adopte une architecture Medallion composée de trois couches : Bronze, Silver et Gold.

### 5.1. Architecture globale

Le schéma suivant présente l'architecture globale de la solution, depuis les données sources jusqu'à leur exploitation dans Power BI.

![Architecture globale du projet](assets/diagrams/Architecture.png)

### 5.2. Couche Bronze

Cette couche permet de conserver les données brutes importées depuis le fichier CSV original, avant leur transformation.

### 5.3. Couche Silver

Cette couche contient les données nettoyées et préparées. Les traitements comprennent notamment la standardisation, le nettoyage et la préparation des données pour les transformations analytiques.

Python, dbt et les contrôles de qualité contribuent à cette étape.

### 5.4. Couche Gold

Cette couche représente l'entrepôt de données décisionnel dans PostgreSQL.

Elle contient une table de faits et quatre tables de dimensions :

- `fact_accidents` : informations analytiques relatives aux accidents.
- `dim_location` : informations sur les zones.
- `dim_road` : caractéristiques des routes et des intersections.
- `dim_time_conditions` : informations temporelles et conditions associées.
- `dim_vehicle` : caractéristiques des véhicules.

### 5.5. Schéma en étoile

Le modèle décisionnel de la couche Gold repose sur un schéma en étoile. La table de faits `fact_accidents` est associée aux quatre dimensions permettant d'analyser les accidents selon leur localisation, les caractéristiques routières, les conditions temporelles et les véhicules.

![Schéma en étoile](assets/diagrams/Shema_etoile.png)

### 5.6. Orchestration et visualisation

Apache Airflow orchestre les différentes étapes du pipeline ETL.

Power BI se connecte à la couche Gold de PostgreSQL afin d'exploiter les données et de présenter les indicateurs sous forme de tableaux de bord interactifs.

## 6. Fonctionnement du pipeline ETL

Le pipeline est orchestré avec Apache Airflow et comprend les principales étapes suivantes :

1. **Extraction :** récupération des données sources.
2. **Nettoyage :** préparation et standardisation des données.
3. **Chargement Silver :** chargement des données préparées.
4. **Transformation Gold :** reconstruction des tables analytiques avec dbt.
5. **Validation :** vérification de la cohérence des données produites.

Le DAG Airflow permet de suivre l'exécution des tâches et de vérifier leur état.

## 7. Structure du projet

```text
Road_Accidents_BI_Project/
│
├── airflow/                       # DAGs et configuration Airflow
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
├── dbt/                           # Projet dbt et modèles analytiques
├── docs/                          # Documentation et rapport du projet
├── powerbi/                       # Rapports et tableaux de bord Power BI
├── sql/                           # Scripts SQL
├── src/                           # Scripts Python ETL et qualité
│   └── quality/
│       └── validate_data.py
├──notebooks/
│     └── Road_Accidents_Analysis.ipynb  # Analyse exploratoire des données (EDA)
│
├── .env                           # Variables d'environnement (non publié)
├── .gitignore                     # Fichiers exclus de Git
├── docker-compose.yml             # Configuration des services Docker
├── requirements.txt               # Dépendances Python
└── README.md                      # Documentation principale
```

## 8. Installation et configuration

### 8.1. Prérequis

Installer les outils suivants :

- Git
- Docker Desktop avec Docker Compose
- Power BI Desktop
- Un éditeur de code, par exemple Visual Studio Code

Python, PostgreSQL, Airflow et dbt sont utilisés dans l'environnement du projet. Les services et dépendances nécessaires sont gérés selon la configuration Docker du dépôt.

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
```

Les noms et valeurs doivent correspondre à ceux attendus par le fichier `docker-compose.yml`.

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

Depuis l'interface, consulter le DAG du projet et suivre l'exécution des différentes tâches.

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

### 9.4. Vérifier les données dans PostgreSQL

Les tables de la couche Gold peuvent être consultées dans PostgreSQL afin de vérifier leur structure, leur contenu et leurs relations.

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
| Enregistrements dans la table de faits | 12 316 |
| Identifiants d'accidents distincts | 12 316 |
| Relations manquantes dans la table de faits | 0 |
| Modèles dbt exécutés avec succès | 6 |
| Tests dbt réussis | 20 |
| Contrôles Great Expectations réussis | 5/5 |

Les résultats confirment le bon fonctionnement des transformations et des contrôles exécutés sur les données du projet.

Les zones inconnues ou mal renseignées sont conservées dans les limites de la qualité du dataset et doivent être prises en compte lors de l'interprétation des analyses.

## 12. Captures d'écran et preuves de fonctionnement

Les preuves de réalisation sont disponibles dans le répertoire :

```text
assets/screenshots/
```

Il contient :

- Les captures des tableaux de bord Power BI.
- Les captures de l'exécution du DAG Airflow.
- Les structures et résultats des tables PostgreSQL.
- Les résultats des commandes dbt.
- Les résultats des contrôles Great Expectations.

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

## 14. Conclusion

Ce projet a permis de mettre en place une solution de Business Intelligence dédiée à l'analyse des accidents de la route.

L'utilisation de Python, PostgreSQL, Apache Airflow, dbt, Great Expectations, Docker et Power BI permet de couvrir les principales étapes d'un processus décisionnel : collecte, préparation, transformation, validation, stockage et visualisation des données.

La solution fournit une base analytique structurée et des tableaux de bord interactifs permettant d'explorer les caractéristiques et la gravité des accidents, ainsi que les zones déclarées dans le dataset.

Elle constitue ainsi un outil d'aide à l'analyse et à la réflexion sur la prévention routière.