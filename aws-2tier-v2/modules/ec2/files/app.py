import json
import os
import urllib.request

import boto3
import pymysql
from flask import Flask

app = Flask(__name__)
_creds = None
_table_ready = False


def imds(path):
    """Read instance metadata using IMDSv2."""
    req = urllib.request.Request(
        "http://169.254.169.254/latest/api/token",
        method="PUT",
        headers={"X-aws-ec2-metadata-token-ttl-seconds": "60"},
    )
    token = urllib.request.urlopen(req, timeout=2).read().decode()
    req = urllib.request.Request(
        "http://169.254.169.254/latest/meta-data/" + path,
        headers={"X-aws-ec2-metadata-token": token},
    )
    return urllib.request.urlopen(req, timeout=2).read().decode()


def get_credentials():
    global _creds
    if _creds is None:
        client = boto3.client("secretsmanager")
        secret = client.get_secret_value(SecretId=os.environ["DB_SECRET_ARN"])
        _creds = json.loads(secret["SecretString"])
    return _creds


def get_connection():
    creds = get_credentials()
    return pymysql.connect(
        host=os.environ["DB_HOST"],
        user=creds["username"],
        password=creds["password"],
        database=os.environ["DB_NAME"],
        connect_timeout=5,
    )


def ensure_table(conn):
    global _table_ready
    if _table_ready:
        return
    with conn.cursor() as cur:
        cur.execute(
            "CREATE TABLE IF NOT EXISTS visits ("
            "id INT AUTO_INCREMENT PRIMARY KEY, "
            "instance_id VARCHAR(64), "
            "az VARCHAR(32), "
            "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)"
        )
    conn.commit()
    _table_ready = True


@app.route("/health")
def health():
    # Lightweight check used by the ALB target group
    return "OK", 200


@app.route("/")
def index():
    instance_id = imds("instance-id")
    az = imds("placement/availability-zone")
    try:
        conn = get_connection()
        ensure_table(conn)
        with conn.cursor() as cur:
            cur.execute("INSERT INTO visits (instance_id, az) VALUES (%s, %s)", (instance_id, az))
            conn.commit()
            cur.execute("SELECT COUNT(*) FROM visits")
            total = cur.fetchone()[0]
        conn.close()
        db_status = "Connected to RDS MySQL"
    except Exception as exc:  # noqa: BLE001
        total, db_status = "n/a", "DB error: " + str(exc)

    return f"""<!doctype html>
<html><head><title>2-Tier AWS App</title>
<style>
 body {{ font-family: Arial, sans-serif; max-width: 640px; margin: 60px auto; }}
 .card {{ border: 1px solid #ddd; border-radius: 8px; padding: 24px; }}
 code {{ background: #f3f3f3; padding: 2px 6px; border-radius: 4px; }}
</style></head>
<body><div class="card">
<h1>2-Tier Web App on AWS</h1>
<p>Served by instance <code>{instance_id}</code> in <code>{az}</code></p>
<p>Database: <b>{db_status}</b></p>
<p>Total page visits stored in RDS: <b>{total}</b></p>
<p><i>Refresh the page - the instance/AZ changes as the ALB balances traffic.</i></p>
</div></body></html>"""


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
