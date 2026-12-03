"""Small helpers for the A/B test notebook: run SQL files and compute test statistics."""
from pathlib import Path

import duckdb
import numpy as np
from scipy import stats

ROOT = Path(__file__).resolve().parents[1]
SQL_DIR = ROOT / "sql"


def connect(db_path: str = ":memory:") -> duckdb.DuckDBPyConnection:
    return duckdb.connect(db_path)


def run_sql(con, filename: str):
    """Execute a .sql file from the sql/ folder and return the result as a pandas DataFrame."""
    query = (SQL_DIR / filename).read_text()
    rel = con.sql(query)
    if rel is None:  # DDL statements (CREATE TABLE) return nothing
        return None
    df = rel.df()
    # DuckDB returns SUM() of integers as HUGEINT, which pandas reads as float.
    # Turn whole-number count columns back into integers for clean display.
    for col in df.columns:
        if df[col].dtype.kind == "f" and not col.endswith("_pct") \
                and not col.startswith("avg") and (df[col].dropna() % 1 == 0).all():
            df[col] = df[col].astype("int64")
    return df


def two_proportion_ztest(x_t, n_t, x_c, n_c):
    """Two-sided two-proportion z-test using the pooled standard error (the H0 assumption).

    Returns z, p_value. t = treatment (ad), c = control (psa).
    """
    p_t, p_c = x_t / n_t, x_c / n_c
    p_pool = (x_t + x_c) / (n_t + n_c)
    se_pool = np.sqrt(p_pool * (1 - p_pool) * (1 / n_t + 1 / n_c))
    z = (p_t - p_c) / se_pool
    p_value = 2 * stats.norm.sf(abs(z))
    return z, p_value


def diff_ci(x_t, n_t, x_c, n_c, alpha=0.05):
    """Confidence interval for the absolute difference p_t - p_c (unpooled / Wald SE)."""
    p_t, p_c = x_t / n_t, x_c / n_c
    se = np.sqrt(p_t * (1 - p_t) / n_t + p_c * (1 - p_c) / n_c)
    z = stats.norm.ppf(1 - alpha / 2)
    d = p_t - p_c
    return d, d - z * se, d + z * se



def mde_absolute(baseline, n_t, n_c, alpha=0.05, power=0.80):
    """Smallest absolute difference detectable with the given sizes (normal approximation)."""
    z = stats.norm.ppf(1 - alpha / 2) + stats.norm.ppf(power)
    return z * np.sqrt(baseline * (1 - baseline) * (1 / n_t + 1 / n_c))


def power_for_lift(baseline, rel_lift, n_t, n_c, alpha=0.05):
    """Approximate power of a two-sided test to detect a given relative lift."""
    p_t = baseline * (1 + rel_lift)
    se = np.sqrt(baseline * (1 - baseline) / n_c + p_t * (1 - p_t) / n_t)
    z_crit = stats.norm.ppf(1 - alpha / 2)
    return stats.norm.cdf(abs(p_t - baseline) / se - z_crit)
