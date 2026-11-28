from typing import List
import numpy as np

class AnomalyDetector:
    """Detects statistical anomalies and outliers in dataset metrics."""

    @staticmethod
    def detect_iqr(values: List[float], multiplier: float = 1.5) -> List[float]:
        arr = np.array(values, dtype=float)
        if len(arr) < 4:
            return []
        q25, q75 = np.percentile(arr, [25, 75])
        iqr = q75 - q25
        lower_bound = q25 - (multiplier * iqr)
        upper_bound = q75 + (multiplier * iqr)
        outliers = arr[(arr < lower_bound) | (arr > upper_bound)]
        return outliers.tolist()

    @staticmethod
    def robust_z_score(values: List[float], threshold: float = 3.0) -> List[float]:
        arr = np.array(values, dtype=float)
        median = np.median(arr)
        mad = np.median(np.abs(arr - median))
        if mad == 0:
            return []
        modified_z = 0.6745 * (arr - median) / mad
        outliers = arr[np.abs(modified_z) > threshold]
        return outliers.tolist()
