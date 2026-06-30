# 🏪 Ecommerce Data Platform
 
Stack data locale production-grade : **PostgreSQL → dbt Core → Apache Airflow → Apache Superset + pgAdmin**
 
---
 
## Architecture
 
```
raw_data (PostgreSQL)
    │
    ▼
[dbt] Staging      → Vues de nettoyage (1-1 avec sources)
[dbt] Intermediate → CTEs éphémères (logique métier)
[dbt] Marts        → Tables KPI finales
    │
    ├── finance/        → fct_orders, fct_daily_revenue
    ├── marketing/      → dim_customers, fct_customer_cohorts
    └── operations/     → fct_product_performance, fct_funnel
    │
    ▼
Apache Superset     → Dashboards        (localhost:8088)
pgAdmin             → Exploration SQL   (localhost:5050)
Apache Airflow      → Orchestration     (localhost:8080)
```
 
---
 
## Structure du projet
 
```
ecommerce_platform/
├── docker/
│   ├── docker-compose.yml          # Tous les services Docker
│   └── Dockerfile.airflow          # Image Airflow custom (dbt pré-installé)
│
├── scripts/
│   ├── init_db.sql                 # Schémas + tables sources
│   ├── seed_data.sql               # ~4800 commandes réalistes sur 2 ans
│   ├── init_meta.sql               # Base Airflow/Superset
│   ├── pgadmin_servers.json        # Connexions pgAdmin pré-configurées
│   └── superset_init.sh            # Init Superset
│
├── dbt/
│   ├── dbt_project.yml             # Config principale du projet dbt
│   ├── packages.yml                # dbt-utils, dbt-expectations, audit_helper
│   ├── profiles/
│   │   └── profiles.yml            # Connexions dev / ci / prod
│   │
│   ├── seeds/
│   │   └── country_codes.csv       # Référentiel pays (ISO)
│   │
│   ├── models/
│   │   ├── staging/                # Couche 1 — nettoyage et normalisation
│   │   │   ├── _sources.yml        # Déclaration des sources raw_data
│   │   │   ├── _stg_models.yml     # Tests et documentation staging
│   │   │   ├── stg_customers.sql
│   │   │   ├── stg_orders.sql
│   │   │   ├── stg_order_items.sql
│   │   │   ├── stg_products.sql
│   │   │   ├── stg_payments.sql
│   │   │   └── stg_sessions.sql
│   │   │
│   │   ├── intermediate/           # Couche 2 — logique métier (ephemeral)
│   │   │   ├── _intermediate_models.yml
│   │   │   ├── int_orders_enriched.sql
│   │   │   └── int_customer_metrics.sql
│   │   │
│   │   └── marts/                  # Couche 3 — KPIs finaux (tables)
│   │       ├── _marts_models.yml   # Tests, docs et exposures
│   │       ├── finance/
│   │       │   ├── fct_orders.sql              ← incrémental (merge)
│   │       │   └── fct_daily_revenue.sql       ← KPI principal
│   │       ├── marketing/
│   │       │   ├── dim_customers.sql           ← dimension RFM
│   │       │   └── fct_customer_cohorts.sql    ← analyse cohortes
│   │       └── operations/
│   │           ├── fct_product_performance.sql ← perf produits
│   │           └── fct_funnel.sql              ← entonnoir conversion
│   │
│   ├── macros/
│   │   └── utils.sql               # surrogate_key, dateadd, pivot, generate_schema_name
│   │
│   ├── snapshots/
│   │   └── customers_snapshot.sql  # SCD Type 2 sur les clients
│   │
│   └── tests/
│       ├── assert_no_negative_revenue.sql
│       └── assert_retention_rate_reasonable.sql
│
├── airflow/
│   ├── dags/
│   │   └── ecommerce_dbt_pipeline.py   # DAG orchestration (10 étapes)
│   ├── logs/                           # Logs Airflow (gitignored)
│   └── plugins/                        # Plugins custom (vide)
│
├── .github/
│   └── workflows/
│       └── dbt_ci.yml              # CI/CD GitHub Actions (slim CI + deploy prod)
│
├── .gitignore
└── README.md
```
 
---
 
## Démarrage rapide
 
### Prérequis
 
- Docker Desktop installé et démarré
- Git
- 6 Go de RAM disponible (Airflow + Superset sont gourmands)
### 1. Cloner le projet
 
```bash
git clone <ton-repo>
cd ecommerce_platform
```
 
### 2. Builder et démarrer tous les services
 
> ⚠️ Tous les `docker compose` se lancent depuis le dossier `docker/`
 
```bash
cd docker
 
# Builder l'image Airflow custom (dbt pré-installé) — ~3-5 min la première fois
docker compose build airflow-scheduler
 
# Lancer tous les services en arrière-plan
docker compose up -d
 
# Suivre les logs de démarrage
docker compose logs -f
```
 
### 3. Vérifier que tout tourne
 
```bash
docker compose ps
```
 
Tous les services doivent être `Up (healthy)` :
 
| Service | URL | Credentials |
|---------|-----|-------------|
| Airflow Webserver | http://localhost:8080 | admin / admin |
| Apache Superset | http://localhost:8088 | admin / admin |
| pgAdmin 4 | http://localhost:5050 | admin@ecommerce.local / admin |
| PostgreSQL Data | localhost:**5433** | dbt_user / dbt_password |
| PostgreSQL Meta | localhost:**5434** | airflow / airflow |
 
> **pgAdmin** : les deux serveurs PostgreSQL sont pré-configurés automatiquement.
> Va dans **Object Explorer → Ecommerce Platform** pour explorer `raw_data`, `dbt_marts`, `dbt_staging`, etc.
 
### 4. Lancer dbt en local (dev)
 
```bash
# Depuis la racine du projet (pas depuis docker/)
cd ../dbt
 
# Installer dbt localement
pip install dbt-core==1.7.9 dbt-postgres==1.7.9
 
# Installer les packages dbt (dbt-utils, dbt-expectations...)
dbt deps --profiles-dir ./profiles
 
# Configurer les variables d'environnement
export POSTGRES_HOST=localhost
export POSTGRES_PORT=5433
export POSTGRES_USER=dbt_user
export POSTGRES_PASSWORD=dbt_password
export POSTGRES_DB=ecommerce
 
# Vérifier la connexion
dbt debug --profiles-dir ./profiles --target dev
 
# Charger les seeds (référentiels CSV)
dbt seed --profiles-dir ./profiles --target dev
 
# Exécuter tous les modèles
dbt run --profiles-dir ./profiles --target dev
 
# Lancer les tests
dbt test --profiles-dir ./profiles --target dev
 
# Générer et ouvrir la documentation interactive
dbt docs generate --profiles-dir ./profiles --target dev
dbt docs serve --profiles-dir ./profiles
# → http://localhost:8081
```
 
### 5. Configurer Superset
 
1. Aller sur http://localhost:8088 → `admin` / `admin`
2. **Settings → Database Connections → + Database**
3. Choisir **PostgreSQL**
4. Connection string :
   ```
   postgresql://dbt_user:dbt_password@postgres-data:5432/ecommerce
   ```
5. Tester la connexion → **Save**
**Datasets à créer** (Data → Datasets → + Dataset) :
 
| Dataset | Schéma | Dashboard cible |
|---------|--------|-----------------|
| `fct_daily_revenue` | `dbt_marts` | Finance |
| `fct_orders` | `dbt_marts` | Finance |
| `dim_customers` | `dbt_marts` | Marketing |
| `fct_customer_cohorts` | `dbt_marts` | Marketing |
| `fct_product_performance` | `dbt_marts` | Opérations |
| `fct_funnel` | `dbt_marts` | Opérations |
 
### 6. Activer le DAG Airflow
 
1. Aller sur http://localhost:8080 → `admin` / `admin`
2. Activer le DAG **`ecommerce_dbt_pipeline`**
3. Cliquer **▶ Trigger DAG** pour un run manuel immédiat
Le pipeline s'exécute chaque jour à 6h UTC et enchaîne :
`source freshness → seed → snapshot → staging → finance → marketing → operations → tests → docs`
 
---
 
## KPIs disponibles dans les marts
 
### Finance — `dbt_marts.fct_daily_revenue`
| Métrique | Description |
|----------|-------------|
| `gross_revenue` | Revenu brut des commandes complétées |
| `net_revenue` | Revenu net après remises |
| `gross_margin` | Marge brute estimée |
| `margin_pct` | Taux de marge % |
| `avg_order_value` | Panier moyen |
| `completion_rate_pct` | Taux de commandes complétées |
| `cancellation_rate_pct` | Taux d'annulation |
| `nb_orders` | Nombre de commandes |
| `nb_customers` | Clients uniques |
 
### Marketing — `dbt_marts.dim_customers`
| Métrique | Description |
|----------|-------------|
| `rfm_segment` | Champion / Loyal / Active / At Risk / Churned / New |
| `ltv` | Lifetime Value total (EUR) |
| `total_orders` | Nombre total de commandes |
| `avg_order_value` | Panier moyen client |
| `days_since_last_order` | Récence en jours |
| `is_repeat_customer` | A commandé plus d'une fois |
| `primary_channel` | Canal d'achat principal |
 
### Marketing — `dbt_marts.fct_customer_cohorts`
| Métrique | Description |
|----------|-------------|
| `cohort_month` | Mois d'acquisition de la cohorte |
| `period_number` | Mois depuis l'acquisition (0 = mois d'achat) |
| `retention_rate_pct` | Taux de rétention de la cohorte |
| `cohort_revenue` | Revenu généré par la cohorte |
| `revenue_per_cohort_customer` | Revenu moyen par client de la cohorte |
 
### Opérations — `dbt_marts.fct_product_performance`
| Métrique | Description |
|----------|-------------|
| `units_sold` | Unités vendues |
| `net_revenue` | Revenu net du produit |
| `total_margin` | Marge totale EUR |
| `total_margin_pct` | Taux de marge % |
| `return_rate_pct` | Taux de retour / annulation |
 
### Opérations — `dbt_marts.fct_funnel`
| Métrique | Description |
|----------|-------------|
| `total_sessions` | Sessions web |
| `session_conversion_pct` | Taux de conversion session → commande |
| `bounce_rate_pct` | Taux de rebond |
| `revenue_per_session` | Revenu généré par session |
 
---
 
## Commandes utiles
 
```bash
# ---- Docker -----------------------------------------------
cd docker/
 
docker compose ps                          # État des services
docker compose logs -f airflow-scheduler   # Logs Airflow scheduler
docker compose logs -f superset            # Logs Superset
docker compose restart airflow-webserver   # Redémarrer un service
docker compose down                        # Arrêter tout
docker compose down -v                     # Arrêter + supprimer les volumes
 
# Rebuild de l'image Airflow (après modif du Dockerfile)
docker compose build --no-cache airflow-scheduler
docker compose up -d
 
# ---- dbt (depuis dbt/) ------------------------------------
cd ../dbt/
 
dbt run --profiles-dir ./profiles --target dev          # Run complet
dbt run --select state:modified+                        # Modèles modifiés seulement
dbt run --select fct_orders --full-refresh              # Rebuild complet d'un incrémental
dbt run --select tag:finance                            # Par tag
dbt test --profiles-dir ./profiles --target dev         # Tous les tests
dbt test --select tag:critical                          # Tests critiques seulement
dbt snapshot --profiles-dir ./profiles --target dev     # Snapshots SCD2
dbt source freshness --profiles-dir ./profiles          # Fraîcheur des sources
dbt compile --select fct_daily_revenue                  # SQL compilé sans exécuter
dbt docs generate && dbt docs serve                     # Documentation interactive
```
 
---
 
## CI/CD (GitHub Actions)
 
Le fichier `.github/workflows/dbt_ci.yml` configure :
 
- **Sur chaque Pull Request** : lint SQL (sqlfluff) + slim CI (seuls les modèles modifiés et leurs descendants)
- **Sur merge sur `main`** : deploy complet en production
**Secrets GitHub à configurer (Settings → Secrets → Actions) :**
```
PROD_DB_HOST
PROD_DB_USER
PROD_DB_PASSWORD
PROD_DB_NAME
SLACK_WEBHOOK   # optionnel — notifications
```
 
---
 
## Troubleshooting
 
**Airflow `command not found`**
L'image custom doit être buildée avant le démarrage :
```bash
cd docker/
docker compose build airflow-scheduler
docker compose up -d
```
 
**PostgreSQL unhealthy au premier démarrage**
C'est normal — le script `seed_data.sql` génère ~13 000 lignes et prend 30-60 secondes. Attendre puis relancer :
```bash
docker compose up -d --no-recreate
```
 
**Superset — erreur de connexion à PostgreSQL**
Dans Superset, utiliser le nom de service Docker (`postgres-data`) et non `localhost` :
```
postgresql://dbt_user:dbt_password@postgres-data:5432/ecommerce
```
 
**Schéma dbt_marts vide après dbt run**
Vérifier que le `--target` est bien `dev` et que les schémas ont été créés :
```bash
dbt debug --profiles-dir ./profiles --target dev
```
 
---
 
## Aller plus loin
 
- Implémenter le **dbt Semantic Layer** avec MetricFlow pour des métriques centralisées
- Ajouter **Elementary** ou **re_data** pour l'observabilité data (anomaly detection)
- Migrer vers **Astronomer Cosmos** pour une intégration Airflow + dbt native avec DAG par modèle
- Ajouter **Great Expectations** pour des tests de qualité avancés
- Configurer **Grafana** pour monitorer les métriques de pipeline (durée des runs, taux d'échec)