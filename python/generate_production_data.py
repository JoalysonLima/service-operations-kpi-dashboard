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

            reference_data[name] = df

            logger.info(
                "Loaded %s: %d records.",
                name,
                len(df)
            )

    return reference_data

# Main execution
def main() -> None:
    """Load and inspect production reference data."""

    engine = create_database_engine()

    try:
        logger.info("Starting reference data extraction.")

        reference_data = load_reference_data(engine)

        print(reference_data["products"].head())
        print(reference_data["calendar"].head())

        logger.info("Reference data loaded successfully.")

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()