FROM node:22-bookworm-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    NEXT_TELEMETRY_DISABLED=1 \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv nginx supervisor gettext-base \
    && python3 -m venv /opt/venv \
    && rm -rf /var/lib/apt/lists/*

# Install the API dependencies in the image used by the Render web service.
COPY backend/requirements.txt /tmp/backend-requirements.txt
RUN pip install --no-cache-dir -r /tmp/backend-requirements.txt

# Build the Next.js frontend with a same-origin API URL. Nginx proxies this
# path to FastAPI, so browser requests and session cookies stay same-origin.
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
ARG NEXT_PUBLIC_API_URL=/api/v1
ENV NEXT_PUBLIC_API_URL=${NEXT_PUBLIC_API_URL}
RUN npm run build
# The standalone server expects these directories next to server.js.
RUN cp -r public .next/standalone/public \
    && cp -r .next/static .next/standalone/.next/static

WORKDIR /app/backend
COPY backend/ ./

COPY deploy/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY deploy/supervisord.conf /etc/supervisor/conf.d/aurora.conf
COPY deploy/start.sh /usr/local/bin/aurora-start
RUN chmod +x /usr/local/bin/aurora-start \
    && rm -f /etc/nginx/sites-enabled/default

ENV PORT=10000
EXPOSE 10000
CMD ["/usr/local/bin/aurora-start"]
