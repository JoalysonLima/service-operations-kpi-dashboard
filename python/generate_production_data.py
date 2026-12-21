"""
Project: Northbridge Foods | Manufacturing Analytics

Generate synthetic production data for industrial
performance and profitability analysis.

Period: 2021-2025
Database: PostgreSQL
"""

import os
import logging
from pathlib import Path

import numpy as np
import pandas as pd

from dotenv import load_dotenv
from sqlalchemy import create_engine, URL, text
from sqlalchemy.engine import Engine

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RANDOM_SEED = 42

load_dotenv(PROJECT_ROOT / ".env")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)

logger = logging.getLogger(__name__)


# Database connection
def create_database_engine() -> Engine:
    """Create a PostgreSQL database engine."""

    database_url = URL.create(
        drivername="postgresql+psycopg",
        username=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        host=os.environ["DB_HOST"],
        port=int(os.environ["DB_PORT"]),
        database=os.environ["DB_NAME"]
    )

    engine = create_engine(
        database_url,
        pool_pre_ping=True
    )

    return engine


# Load reference data
def load_reference_data(engine: Engine) -> dict[str, pd.DataFrame]:
    """Load reference tables from PostgreSQL."""

    queries = {
        "products": """
            SELECT *
            FROM product
            WHERE is_active = TRUE
            ORDER BY sku
        """,

        "production_lines": """
            SELECT *
            FROM production_line
            WHERE is_active = TRUE
            ORDER BY line_code
        """,

        "sales_channels": """
            SELECT *
            FROM sales_channel
            WHERE is_active = TRUE
            ORDER BY channel_id
        """,

        "trading_years": """
            SELECT *
            FROM trading_year
            ORDER BY trading_year
        """,

        "calendar": """
            SELECT *
            FROM calendar
            ORDER BY calendar_date
        """
    }

    reference_data = {}

    with engine.connect() as connection:
        for name, query in queries.items():

            df = pd.read_sql(
                text(query),
                connection
            )

            if df.empty:
                raise ValueError(
                f"Reference table '{name}' returned no records."
            )

            reference_data[name] = df

            logger.info(
                "Loaded %s: %d records.",
                name,
                len(df)
            )

    return reference_data


# Generate production schedule
def generate_production_schedule(
    reference_data: dict[str, pd.DataFrame]
) -> pd.DataFrame:
    """Generate daily production batches."""

    logger.info("Generating production schedule.")

    # 1. Load reference DataFrames
    calendar = reference_data["calendar"].copy()

    lines = reference_data["production_lines"][
        ["line_id", "line_code", "units_per_minute"]
    ]

    channels = reference_data["sales_channels"][
        ["channel_id", "channel_name", "unit_discount"]
    ]

    trading_years = reference_data["trading_years"]

    # 2. Convert dates
    calendar["calendar_date"] = pd.to_datetime(
        calendar["calendar_date"]
    )

    # 3. Generate production schedule
    schedule = (
        calendar
        .merge(lines, how="cross")
        .merge(channels, how="cross")
    )

    # 4. Add economic parameters
    schedule = schedule.merge(
        trading_years,
        on="trading_year",
        how="left",
        validate="many_to_one"
    )

    # 5. Rename columns
    schedule = schedule.rename(
        columns={"calendar_date": "production_date"}
    )

    schedule["scheduled_minutes"] = 240

    # 6. Validate expected number of batches
    expected_batches = len(calendar) * len(lines) * len(channels)

    if len(schedule) != expected_batches:
        raise ValueError(
            f"Expected {expected_batches} batches, "
            f"but generated {len(schedule)}."
        )

    # 7. Validate batch uniqueness
    batch_keys = ["production_date", "line_id", "channel_id"]

    if schedule.duplicated(subset=batch_keys).any():
        raise ValueError("Duplicate production batches detected.")

    # 8. Validate economic parameters
    if schedule["demand_index"].isna().any():
        raise ValueError("Missing annual demand parameters.")

    logger.info("Production schedule validation passed.")
    logger.info("Generated %d batches.", len(schedule))

    return schedule


# Allocate products across production lines
def allocate_products(
    schedule: pd.DataFrame,
    reference_data: dict[str, pd.DataFrame]
) -> pd.DataFrame:
    """Allocate products using a weekly rotation schedule."""

    logger.info("Starting weekly product allocation.")

    schedule = schedule.copy()

    products = (
        reference_data["products"]
        .sort_values("sku")
        .reset_index(drop=True)
        .copy()
    )

    total_products = len(products)

    if total_products == 0:
        raise ValueError("No active products available.")

    # Assign a sequential position to each product
    products["product_position"] = np.arange(total_products)

    # Assign a sequential position to each production line
    line_position = (
        schedule["line_code"]
        .rank(method="dense")
        .astype(int) - 1
    )

    # Calculate elapsed weeks since the simulation start
    start_date = pd.Timestamp("2021-01-01")

    week_offset = (
        schedule["production_date"] - start_date
    ).dt.days // 7

    # Apply cyclic weekly rotation
    schedule["product_position"] = (
        line_position + week_offset
    ) % total_products

    # Merge product attributes
    schedule = schedule.merge(
        products[
            [
                "product_position",
                "product_id",
                "sku",
                "product_name",
                "base_price",
                "base_cost"
            ]
        ],
        on="product_position",
        how="left",
        validate="many_to_one"
    )

    # Remove temporary calculation column
    schedule = schedule.drop(columns=["product_position"])

    # Validate product allocation
    if schedule["product_id"].isna().any():
        raise ValueError("Missing product assignments.")

    logger.info(
        "Product allocation completed for %d batches.",
        len(schedule)
    )

    return schedule

# Main execution
def main() -> None:
    """Execute the synthetic production data pipeline."""

    engine = create_database_engine()

    try:
        logger.info("Starting production data pipeline.")

        reference_data = load_reference_data(engine)

        schedule = generate_production_schedule(reference_data)

        schedule = allocate_products(schedule, reference_data)

        logger.info("Pipeline completed successfully.")

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()