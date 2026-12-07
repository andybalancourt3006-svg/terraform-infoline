#!/usr/bin/env bash
# ============================================================
# AT3 — Change le mot de passe du super-utilisateur "elastic" (ex. : mot de passe exposé par erreur).
# 1) Elasticsearch accepte le nouveau mot de passe (API, authentifié avec l'ancien)
# 2) le Secret Kubernetes est mis à jour
# 3) elasticsearch-0 est redémarré pour relire le Secret (sonde de santé) — les données restent sur le PVC
# Aucun mot de passe n'est affiché.
# Usage : ./scripts/rotate-elastic-password.sh
# ============================================================
set -euo pipefail
NS=observability
OLD=$(kubectl -n "$NS" get secret elastic-credentials -o jsonpath='{.data.elastic-password}' | base64 -d)
NEW=$(openssl rand -hex 20)

CODE=$(kubectl -n "$NS" exec elasticsearch-0 -- curl -s -o /dev/null -w '%{http_code}' \
  -u "elastic:${OLD}" -X POST "http://localhost:9200/_security/user/elastic/_password" \
  -H 'Content-Type: application/json' -d "{\"password\":\"${NEW}\"}")
[[ "$CODE" == 200 ]] || { echo "ÉCHEC : Elasticsearch a répondu HTTP $CODE, rien n'a été modifié."; exit 1; }

kubectl -n "$NS" patch secret elastic-credentials --type merge \
  -p "{\"data\":{\"elastic-password\":\"$(printf %s "$NEW" | base64 -w0)\"}}" >/dev/null
kubectl -n "$NS" delete pod elasticsearch-0 >/dev/null
kubectl -n "$NS" wait --for=condition=Ready pod/elasticsearch-0 --timeout=180s >/dev/null
echo "ROTATION_OK : nouveau mot de passe actif (lis-le avec la commande kubectl get secret, sans le partager)."
