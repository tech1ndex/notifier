# ---- Builder Stage ----
ARG PYTHON_IMAGE=python:3.12-alpine@sha256:3ed2b2d6f92e4b4fce1ae0ea0e6759f05799626387ec288962e947565ab7d3dc
FROM ${PYTHON_IMAGE} AS builder

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV POETRY_VERSION=2.1.4

RUN pip install poetry==${POETRY_VERSION}
RUN pip install poetry-plugin-export python-inspector

WORKDIR /app

COPY pyproject.toml poetry.lock ./

RUN poetry export -f requirements.txt --output requirements.txt

# ---- Final Stage ----
FROM ${PYTHON_IMAGE}

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/app/src

WORKDIR /app

RUN apk upgrade --no-cache

COPY --from=builder /app/requirements.txt .

RUN pip install --no-cache-dir --require-hashes --only-binary=:all: -r requirements.txt

COPY src/ /app/src/

ENV SENT_GAMES_FILE_PATH=/notifier/sent_games.json
VOLUME ["/notifier"]

CMD ["python", "src/notifier/main.py"]