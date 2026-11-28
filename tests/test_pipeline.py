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
