"""Generate a draft schedule using the configured MySQL database."""
import os

from dotenv import load_dotenv

from fairload.db import connection
from fairload.optimizer import generate_schedule

load_dotenv()
academic_year = os.getenv("DEFAULT_ACADEMIC_YEAR", "2026-27")
department = os.getenv("DEMO_DEPARTMENT", "Computer Science")


def main():
    with connection() as conn:
        count = generate_schedule(department, academic_year, conn)
    print(f"Drafted {count} assignments for {department} ({academic_year}).")


if __name__ == "__main__":
    main()
