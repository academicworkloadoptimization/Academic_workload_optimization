"""MySQL connection helpers for FairLoad."""
import os
from contextlib import contextmanager
from urllib.parse import unquote, urlparse

import pymysql
from pymysql.cursors import DictCursor


def get_connection(*, autocommit=False):
    database_url = os.getenv("DATABASE_URL")
    if not database_url:
        raise RuntimeError("DATABASE_URL is required; copy .env.example to .env")
    parsed = urlparse(database_url)
    if parsed.scheme not in ("mysql", "mysql+pymysql"):
        raise RuntimeError("DATABASE_URL must use mysql+pymysql")
    if not parsed.hostname or not parsed.path.lstrip("/"):
        raise RuntimeError("DATABASE_URL must include a database host and name")
    return pymysql.connect(
        host=parsed.hostname, port=parsed.port or 3306,
        user=unquote(parsed.username or ""), password=unquote(parsed.password or ""),
        database=parsed.path.lstrip("/"), charset="utf8mb4",
        cursorclass=DictCursor, autocommit=autocommit,
    )


@contextmanager
def connection(*, autocommit=False):
    conn = get_connection(autocommit=autocommit)
    try:
        yield conn
        if not autocommit:
            conn.commit()
    except Exception:
        if not autocommit:
            conn.rollback()
        raise
    finally:
        conn.close()
