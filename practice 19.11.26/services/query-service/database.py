import logging
from typing import Optional
import asyncpg
from config import settings

logger = logging.getLogger("rajesh-cements.query.db")

_pool: Optional[asyncpg.Pool] = None


async def init_db_pool() -> asyncpg.Pool:
    global _pool
    if _pool is None:
        logger.info(f"Initializing query service connection pool to {settings.DB_HOST}:{settings.DB_PORT}/{settings.DB_NAME}...")
        _pool = await asyncpg.create_pool(
            dsn=settings.database_dsn,
            min_size=settings.DB_POOL_MIN_SIZE,
            max_size=settings.DB_POOL_MAX_SIZE,
            command_timeout=10.0,
        )
        logger.info("Database connection pool initialized successfully.")
    return _pool


async def close_db_pool() -> None:
    global _pool
    if _pool is not None:
        logger.info("Closing query service connection pool...")
        await _pool.close()
        _pool = None
        logger.info("Database connection pool closed.")


def get_db_pool() -> asyncpg.Pool:
    if _pool is None:
        raise RuntimeError("Database connection pool is not initialized.")
    return _pool
