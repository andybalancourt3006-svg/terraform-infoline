#!/usr/bin/env bash
# ============================================================
# Crée le Secret "infoline-db" (mots de passe PostgreSQL) dans un environnement.
# Les mots de passe sont générés aléatoirement et ne sont JAMAIS écrits dans Git.
# Usage : ./scripts/create-secrets.sh test|staging|prod
# ============================================================
set -euo pipefail
ENV="${1:?Usage: $0 test|staging|prod|cloud}"
NS="infoline-${ENV}"

if [ "$ENV" = cloud ]; then kubectl apply -f "$(dirname "$0")/../deploy/k8s/overlays/cloud/namespace.yaml" >/dev/null; else
  kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f - >/dev/null; fi

if kubectl -n "$NS" get secret infoline-db >/dev/null 2>&1; then
  echo "Le secret infoline-db existe déjà dans $NS : rien à faire (on ne change pas les mots de passe d'une base existante)."
  exit 0
fi

kubectl -n "$NS" create secret generic infoline-db \
  --from-literal=admin-password="$(openssl rand -base64 24)" \
  --from-literal=owner-password="$(openssl rand -base64 24)" \
  --from-literal=app-password="$(openssl rand -base64 24)"
echo "Secret infoline-db créé dans $NS."
