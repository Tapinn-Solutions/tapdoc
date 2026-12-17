# syntax=docker/dockerfile:1
# Generic FastAPI production image (Python 3.12).
# Copy into the APPLICATION repo as Dockerfile.

FROM python:3.12-slim-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt pyproject.toml* ./
RUN pip install --no-cache-dir -r requirements.txt \
    || pip install --no-cache-dir .

COPY . .
EXPOSE 8000
HEALTHCHECK --interval=15s --timeout=5s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8000/health || exit 1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
