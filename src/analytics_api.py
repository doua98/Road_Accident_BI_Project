import hmac
import os
import subprocess

from fastapi import FastAPI, Header, HTTPException

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)

API_TOKEN = os.environ.get("ANALYTICS_API_TOKEN")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/dbt/run-and-test")
def run_and_test(x_api_token: str = Header(default="")):
    if not API_TOKEN or not hmac.compare_digest(x_api_token, API_TOKEN):
        raise HTTPException(status_code=401, detail="Unauthorized")

    results = []

    for command in ("run", "test"):
        result = subprocess.run(
            [
                "dbt",
                command,
                "--project-dir", "/app/dbt",
                "--profiles-dir", "/root/.dbt",
            ],
            cwd="/app/dbt",
            capture_output=True,
            text=True,
            timeout=3600,
        )

        results.append({
            "command": command,
            "returncode": result.returncode,
            "stdout": result.stdout,
            "stderr": result.stderr,
        })

        if result.returncode != 0:
            raise HTTPException(
                status_code=500,
                detail=results,
            )

    return {"status": "success", "results": results}
