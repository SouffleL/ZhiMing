FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 UV_NO_CACHE=1 PORT=8000 ZHIMING_DATA_DIR=/app/data ZHIMING_TRACE_DIR=/app/data/traces OPENAI_API_KEY=free OPENAI_BASE_URL=https://ai-gateway.kilo.ai/api/v1
WORKDIR /app
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --extra llm --extra web --no-install-project
COPY . .
RUN uv run --no-sync python -m ops.prepare_knowledge --check-only
RUN mkdir -p /app/data/traces && chmod -R a+rwX /app/data
EXPOSE 8000
CMD ["sh", "-c", ".venv/bin/python web.py --host 0.0.0.0 --port ${PORT:-8000} --allow-host '*.onrender.com' --allow-host sfree.loc.cc --allow-host sfree.runs-on.dev --allow-host '*.netlify.app' --allow-host '*.uppcoder.app'"]
