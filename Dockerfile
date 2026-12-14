# syntax=docker/dockerfile:1
# Node API (backend-node) serving the built React frontend on port 5001.
# Needs MySQL (DB_* vars) and JWT_SECRET at runtime; see docker-compose.yml.
# Behind a TLS-intercepting proxy or antivirus: docker build --secret id=ca,src=/path/to/ca.crt .
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
COPY backend-node/package.json backend-node/
COPY frontend/package.json frontend/
RUN --mount=type=secret,id=ca,required=false \
    NODE_EXTRA_CA_CERTS=$([ -f /run/secrets/ca ] && echo /run/secrets/ca) npm ci --include=dev --no-audit --no-fund
COPY frontend frontend
COPY backend-node backend-node
RUN npm run build --workspace=frontend

FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production PORT=5001
COPY package.json package-lock.json ./
COPY backend-node/package.json backend-node/
COPY frontend/package.json frontend/
RUN --mount=type=secret,id=ca,required=false \
    NODE_EXTRA_CA_CERTS=$([ -f /run/secrets/ca ] && echo /run/secrets/ca) \
    npm ci --omit=dev --workspace=backend-node --no-audit --no-fund && npm cache clean --force
COPY --from=build /app/backend-node backend-node
USER node
EXPOSE 5001
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://127.0.0.1:5001/api/health || exit 1
CMD ["node", "backend-node/index.js"]
