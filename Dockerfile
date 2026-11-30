FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Render builds from the repository root. Keep the API image self-contained so
# the service does not depend on Render's root directory being changed to
# `backend`.
COPY backend/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY backend/ ./

ENV PORT=8000
EXPOSE 8000

# Render supplies PORT at runtime; the fallback keeps local `docker run`
# behavior identical to the existing backend image.
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
