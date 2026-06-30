-- Init base meta pour Airflow et Superset
CREATE DATABASE superset;
\connect superset;
GRANT ALL PRIVILEGES ON DATABASE superset TO airflow;
