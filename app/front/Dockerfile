# ============================================================
# Image du front InfoLine — build multi-stage
# ============================================================

# ---- Étape 1 : compilation Angular avec Node.js 22 LTS ----
FROM node:22-alpine AS build
WORKDIR /build
# Copie des fichiers de dépendances seuls pour profiter du cache Docker
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

# ---- Étape 2 : service des fichiers statiques avec Nginx (sans Node.js) ----
# Variante "unprivileged" : Nginx tourne sans root et écoute sur le port 8080
FROM nginxinc/nginx-unprivileged:1.29-alpine
ENV API_UPSTREAM=http://api:8080
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /build/dist/infoline-front/browser /usr/share/nginx/html
EXPOSE 8080
