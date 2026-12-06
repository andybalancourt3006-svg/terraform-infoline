#!/usr/bin/env bash
# ============================================================
# AT3 — Crée le Secret "elastic-credentials" dans le namespace observability.
# Trois mots de passe aléatoires, jamais écrits dans Git :
#   elastic-password   : super-utilisateur (administration, connexion à Kibana)
#   kibana-password    : utilisateur interne kibana_system (Kibana -> Elasticsearch)
#   fluentbit-password : utilisateur fluentbit (écriture seule dans infoline-*)
# Usage : ./scripts/create-observability-secrets.sh
# ============================================================
set -euo pipefail
NS=observability
kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
if kubectl -n "$NS" get secret elastic-credentials >/dev/null 2>&1; then
  echo "Le secret elastic-credentials existe déjà : rien à faire."
  exit 0
fi
kubectl -n "$NS" create secret generic elastic-credentials \
  --from-literal=elastic-password="$(openssl rand -hex 20)" \
  --from-literal=kibana-password="$(openssl rand -hex 20)" \
  --from-literal=fluentbit-password="$(openssl rand -hex 20)"
echo "Secret elastic-credentials créé dans $NS."
