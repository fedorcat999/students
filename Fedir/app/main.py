import os
from fastapi import FastAPI

app = FastAPI(title="DevOps Practice App")


@app.get("/")
def read_root():
    return {
        "status": "ok",
        "service": os.getenv("APP_NAME", "devops-demo"),
        "env": os.getenv("APP_ENV", "local"),
    }


@app.get("/health")
def health():
    return {"status": "healthy"}
