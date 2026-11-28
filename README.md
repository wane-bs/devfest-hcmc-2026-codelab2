# DevFest on Campus HCMC 2026 — Codelab 2: Investigate Data Anomalies

Workspace & Solution Submission cho **Codelab 2**: *Investigate Data Anomalies with the Data Agent Kit and Antigravity IDE* (GDGoC FPT University HCMC).

---

## 1. Cấu trúc Dự án (Submission Architecture)

```
02-data-anomalies-dak/
├── .github/workflows/
│   └── ci.yml               # CI Pipeline: Linting, Security Gate (Zero-Secret), Pytest
├── notebooks/
│   └── codelab_2_investigate_anomalies.ipynb  # Interactive Notebook thực hành
├── src/
│   ├── __init__.py
│   ├── anomaly_detector.py  # Thuật toán phát hiện bất thường (IQR, Robust Z-Score)
│   └── agent_runner.py      # Điều phối Data Agent Kit & BigQuery config
├── tests/
│   └── test_pipeline.py     # Bộ Unit Test tự động cho CI/CD chấm điểm
├── pyproject.toml           # Quản lý dependencies & build metadata
├── uv.lock                  # Khóa phiên bản chuẩn hóa
├── .env.example             # Template cấu hình GCP Project/Region
└── .gitignore               # Bảo mật Zero-Secret
```

---

## 2. Cấu hình Data Agent Kit (Google Cloud)

- **GCP Project**: `devfest-hcmc-2026-gdgoc`
- **Region**: `asia-southeast1` (Singapore)
- **Active DAK Services**:
  - `BigQuery` (Truy vấn & Anomaly detection)
  - `Cloud Storage` (Bucket & object storage)
  - `Knowledge Catalog` (Governance & data asset discovery)
- **Billing Event Credit**: Đã kích hoạt `01B644-22ABBA-AA9C1D`

---

## 3. Chạy Kiểm Thử Cục Bộ & Chấm Điểm (CI/CD)

```bash
# Kích hoạt venv
source ~/.venvs/gdg-fpt/bin/activate

# Chạy test suite
pytest tests/ -v
```
