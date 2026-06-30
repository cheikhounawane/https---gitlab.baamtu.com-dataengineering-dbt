"""
============================================================
DAG : ecommerce_dbt_pipeline
Orchestration complète du pipeline dbt en production
Schedule : tous les jours à 6h00 UTC

Étapes :
1. Vérification fraîcheur des sources
2. dbt seed (si lundi = rechargement des référentiels)
3. dbt snapshot (SCD2 clients)
4. dbt run staging (vues de nettoyage)
5. dbt run marts finance (incrémental critique)
6. dbt run marts marketing + operations
7. dbt test (tous les tests)
8. dbt docs generate
9. Notification Slack de succès/échec
============================================================
"""

from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator, BranchPythonOperator
from airflow.operators.empty import EmptyOperator
from airflow.utils.trigger_rule import TriggerRule
import logging

# ============================================================
# CONFIGURATION
# ============================================================
DBT_PROJECT_DIR = "/opt/dbt"
DBT_PROFILES_DIR = "/opt/dbt/profiles"
DBT_TARGET = "prod"
DBT_BASE_CMD = (
    f"dbt --no-use-colors "
    f"--project-dir {DBT_PROJECT_DIR} "
    f"--profiles-dir {DBT_PROFILES_DIR} "
    f"--target {DBT_TARGET}"
)

DEFAULT_ARGS = {
    "owner": "data-team",
    "depends_on_past": False,
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "execution_timeout": timedelta(hours=2),
}


# ============================================================
# HELPERS
# ============================================================
def is_monday(**context):
    """Branch : lundi → reload seeds, autres jours → skip"""
    if context["execution_date"].weekday() == 0:
        return "dbt_seed"
    return "skip_seed"


def notify_success(**context):
    """Notification de succès (Slack, email, etc.)"""
    dag_run = context.get("dag_run")
    logging.info(f"✅ Pipeline terminé avec succès — run_id: {dag_run.run_id}")
    # Ajouter ici : requests.post(SLACK_WEBHOOK, json={"text": "..."})


def notify_failure(context):
    """Notification d'échec"""
    task_instance = context.get("task_instance")
    logging.error(
        f"❌ Pipeline ÉCHEC — "
        f"task: {task_instance.task_id} — "
        f"dag: {task_instance.dag_id}"
    )
    # Ajouter ici : requests.post(SLACK_WEBHOOK, json={"text": "..."})


# ============================================================
# DAG DEFINITION
# ============================================================
with DAG(
    dag_id="ecommerce_dbt_pipeline",
    description="Pipeline dbt complet — E-commerce Data Platform",
    default_args=DEFAULT_ARGS,
    schedule_interval="0 6 * * *",        # Chaque jour à 6h UTC
    start_date=datetime(2024, 1, 1),
    catchup=False,
    max_active_runs=1,                     # Pas de runs parallèles
    tags=["dbt", "ecommerce", "production"],
    on_failure_callback=notify_failure,
    doc_md=__doc__,
) as dag:

    # ---- START ------------------------------------------------
    start = EmptyOperator(task_id="start")

    # ---- 1. SOURCE FRESHNESS ---------------------------------
    source_freshness = BashOperator(
        task_id="dbt_source_freshness",
        bash_command=f"{DBT_BASE_CMD} source freshness",
        doc_md="Vérifie la fraîcheur des tables sources (avertissement si > 12h, erreur si > 48h)",
    )

    # ---- 2. SEED (conditionnel — lundi seulement) -----------
    branch_seed = BranchPythonOperator(
        task_id="branch_seed",
        python_callable=is_monday,
    )

    dbt_seed = BashOperator(
        task_id="dbt_seed",
        bash_command=f"{DBT_BASE_CMD} seed --full-refresh",
        doc_md="Recharge les tables de référence (country_codes, etc.) — lundi uniquement",
    )

    skip_seed = EmptyOperator(task_id="skip_seed")

    # ---- 3. SNAPSHOT -----------------------------------------
    dbt_snapshot = BashOperator(
        task_id="dbt_snapshot",
        bash_command=f"{DBT_BASE_CMD} snapshot",
        trigger_rule=TriggerRule.NONE_FAILED_MIN_ONE_SUCCESS,
        doc_md="Snapshots SCD2 — capture les changements client (segment, ville, pays)",
    )

    # ---- 4. STAGING ------------------------------------------
    dbt_run_staging = BashOperator(
        task_id="dbt_run_staging",
        bash_command=f"{DBT_BASE_CMD} run --select staging",
        doc_md="Crée/refresh les vues de staging (nettoyage sources)",
    )

    # ---- 5. MARTS FINANCE (critique) -------------------------
    dbt_run_finance = BashOperator(
        task_id="dbt_run_finance",
        bash_command=(
            f"{DBT_BASE_CMD} run "
            f"--select tag:finance "
            f"--vars '{{\"start_date\": \"2023-01-01\"}}'"
        ),
        doc_md="fct_orders (incrémental) + fct_daily_revenue — KPIs financiers",
    )

    # ---- 6. MARTS MARKETING ----------------------------------
    dbt_run_marketing = BashOperator(
        task_id="dbt_run_marketing",
        bash_command=f"{DBT_BASE_CMD} run --select tag:marketing",
        doc_md="dim_customers + fct_customer_cohorts — KPIs marketing",
    )

    # ---- 7. MARTS OPERATIONS ---------------------------------
    dbt_run_operations = BashOperator(
        task_id="dbt_run_operations",
        bash_command=f"{DBT_BASE_CMD} run --select tag:operations",
        doc_md="fct_product_performance + fct_funnel — KPIs opérationnels",
    )

    # ---- 8. TESTS --------------------------------------------
    dbt_test_critical = BashOperator(
        task_id="dbt_test_critical",
        bash_command=f"{DBT_BASE_CMD} test --select tag:critical",
        doc_md="Tests sur les modèles critiques (fct_orders) — bloquant",
    )

    dbt_test_all = BashOperator(
        task_id="dbt_test_all",
        bash_command=(
            f"{DBT_BASE_CMD} test "
            f"--select tag:marts "
            f"--store-failures"
        ),
        doc_md="Tous les tests des marts — store_failures activé pour debug",
    )

    # ---- 9. DOCS GENERATE ------------------------------------
    dbt_docs = BashOperator(
        task_id="dbt_docs_generate",
        bash_command=f"{DBT_BASE_CMD} docs generate",
        doc_md="Génère la documentation dbt (manifest.json + catalog.json)",
    )

    # ---- 10. SUCCESS NOTIFICATION ----------------------------
    notify = PythonOperator(
        task_id="notify_success",
        python_callable=notify_success,
        trigger_rule=TriggerRule.ALL_SUCCESS,
    )

    # ---- END -------------------------------------------------
    end = EmptyOperator(
        task_id="end",
        trigger_rule=TriggerRule.NONE_FAILED_MIN_ONE_SUCCESS,
    )

    # ============================================================
    # DÉPENDANCES — Graphe d'exécution
    # ============================================================
    start >> source_freshness >> branch_seed
    branch_seed >> [dbt_seed, skip_seed]
    [dbt_seed, skip_seed] >> dbt_snapshot
    dbt_snapshot >> dbt_run_staging
    dbt_run_staging >> dbt_run_finance
    dbt_run_finance >> dbt_test_critical           # Test critique bloquant
    dbt_test_critical >> [dbt_run_marketing, dbt_run_operations]
    [dbt_run_marketing, dbt_run_operations] >> dbt_test_all
    dbt_test_all >> dbt_docs
    dbt_docs >> notify >> end
