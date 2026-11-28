import os
from typing import Dict, Any

class DataAgentKitRunner:
    """Wrapper coordinating Google Cloud Data Agent Kit & BigQuery anomaly exploration."""

    def __init__(self, project_id: str = "devfest-hcmc-2026-gdgoc", region: str = "asia-southeast1"):
        self.project_id = os.getenv("GOOGLE_CLOUD_PROJECT", project_id)
        self.region = os.getenv("GOOGLE_CLOUD_REGION", region)
        self.services = ["BigQuery", "Cloud Storage", "Knowledge Catalog"]

    def get_config_summary(self) -> Dict[str, Any]:
        return {
            "project_id": self.project_id,
            "region": self.region,
            "services": self.services,
            "agent_framework": "Google Cloud Data Agent Kit & Antigravity IDE"
        }
