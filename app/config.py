import mysql.connector
import os
import json
from pathlib import Path


def connect(database="LibraryDB"):
    config_path = Path(__file__).with_name("config.json")
    with config_path.open(encoding="utf-8") as config_file:
        config = json.load(config_file)

    password = os.getenv("DB_PASSWORD", config["password"])
    if not password:
        raise RuntimeError("DB_PASSWORD environment variable is not set")

    return mysql.connector.connect(
        host=os.getenv("DB_HOST", config["host"]),
        port=int(os.getenv("DB_PORT", config["port"])),
        user=os.getenv("DB_USER", config["user"]),
        password=password,
        database=database,
    )
