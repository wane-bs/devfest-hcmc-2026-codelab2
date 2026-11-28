import pytest
from pathlib import Path
from src.anomaly_detector import AnomalyDetector
from src.agent_runner import DataAgentKitRunner

def test_zero_secret_committed():
    root = Path(__file__).resolve().parent.parent
    assert not (root / ".env").exists(), "Security breach: .env must not be committed"
    assert not (root / "credentials.json").exists(), "Security breach: credentials.json must not be committed"

def test_anomaly_detector_logic():
    detector = AnomalyDetector()
    data = [10.0, 12.0, 11.5, 10.8, 11.2, 95.0, 11.0] # 95.0 is an obvious outlier
    anomalies = detector.detect_iqr(data)
    assert 95.0 in anomalies
    assert len(anomalies) == 1

def test_agent_runner_config():
    runner = DataAgentKitRunner(project_id="devfest-hcmc-2026-gdgoc", region="asia-southeast1")
    summary = runner.get_config_summary()
    assert summary["project_id"] == "devfest-hcmc-2026-gdgoc"
    assert summary["region"] == "asia-southeast1"
    assert "BigQuery" in summary["services"]


def test_submission_artifacts_integrity():
    root = Path(__file__).resolve().parent.parent
    required = [
        "docs/metrics_spec.md",
        "sql/01_metrics_check.sql",
        "sql/04_forecast.sql",
        "dbt_project/dbt_project.yml",
        "dbt_project/models/staging/stg_orders.sql",
        "dbt_project/models/staging/stg_promo_events.sql",
        "dbt_project/models/marts/fct_customer_orders.sql",
        "dbt_project/models/marts/schema.yml",
        "dbt_project/models/semantic/semantic_models.yml",
        "dbt_project/models/semantic/metrics.yml",
        "dbt_project/models/semantic/metricflow_time_spine.sql",
        ".github/workflows/dbt_ci.yml",
        "logs/bq_dryrun.txt",
        "logs/dbt_run_results.json",
        "logs/ci_run.log",
        "reports/sales_diagnostic.ipynb",
        "reports/executive_memo.md",
    ]
    for rel in required:
        assert (root / rel).exists(), f"Missing required submission artifact: {rel}"

    for sql_file in ["sql/01_metrics_check.sql", "sql/04_forecast.sql"]:
        content = (root / sql_file).read_text(encoding="utf-8")
        assert "SELECT *" not in content.upper(), f"Disallowed SELECT * in {sql_file}"
