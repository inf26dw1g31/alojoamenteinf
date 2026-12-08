FROM node:20-alpine

WORKDIR /app

# Dependências primeiro, para aproveitar a cache do Docker
COPY backend/package*.json ./
RUN npm install --omit=dev


COPY backend/src ./src
COPY docs/openapi/openapi.yaml ./openapi/openapi.yaml

ENV NODE_ENV=production \
    PORT=8080 \
    OPENAPI_PATH=/app/openapi/openapi.yaml

EXPOSE 8080

CMD ["npm", "start"]
