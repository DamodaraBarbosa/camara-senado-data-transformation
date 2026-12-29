# dbt image run by the last task of the ingestion DAGs (camara-senado-data-ingestion).
# The target, bucket and workgroup come from the ECS task definition
# (camara-senado-data-infra, environments/<env>/dbt.tf); credentials come from the task role.
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Outside the project, so dbt never writes to a versioned file
COPY profiles.yml.example /etc/dbt/profiles.yml
ENV DBT_PROFILES_DIR=/etc/dbt \
    DBT_USE_COLORS=false \
    PYTHONUNBUFFERED=1

# The versions are resolved at build time: a run never depends on the package hub
COPY dbt_project.yml packages.yml package-lock.yml ./
RUN dbt deps

COPY macros/ macros/
COPY models/ models/
COPY seeds/ seeds/
COPY tests/ tests/

# dbt writes to target/ and logs/
RUN useradd --create-home dbt && chown -R dbt /app
USER dbt

CMD ["dbt", "build"]
