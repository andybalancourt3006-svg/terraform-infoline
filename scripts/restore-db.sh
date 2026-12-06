#!/usr/bin/env bash
# ============================================================
# Restaure la base d'un environnement à partir d'une sauvegarde.
# Usage : ./scripts/restore-db.sh <test|staging|prod> [fichier.dump]
#   Sans fichier : liste les sauvegardes disponibles.
# La restauration remplace le contenu actuel des tables par celui de la sauvegarde.
# ============================================================
set -euo pipefail
ENV="${1:?Usage: $0 test|staging|prod [fichier.dump]}"
NS="infoline-${ENV}"
FILE="${2:-}"
POD="postgres-restore"

# Pod temporaire qui monte le disque des sauvegardes
kubectl -n "$NS" delete pod "$POD" --ignore-not-found >/dev/null
kubectl -n "$NS" run "$POD" --image=postgres:17-alpine --restart=Never --labels=app=postgres-restore \
  --overrides='{"spec":{"containers":[{"name":"r","image":"postgres:17-alpine","command":["sleep","600"],
    "env":[{"name":"PGPASSWORD","valueFrom":{"secretKeyRef":{"name":"infoline-db","key":"owner-password"}}}],
    "volumeMounts":[{"name":"b","mountPath":"/backups"}]}],
    "volumes":[{"name":"b","persistentVolumeClaim":{"claimName":"postgres-backups"}}]}}' >/dev/null
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=60s >/dev/null

if [[ -z "$FILE" ]]; then
  echo "Sauvegardes disponibles dans $NS :"
  kubectl -n "$NS" exec "$POD" -- ls -lh /backups
  kubectl -n "$NS" delete pod "$POD" --wait=false >/dev/null
  exit 0
fi

START=$(date +%s)
echo "Restauration de $FILE dans $NS..."
kubectl -n "$NS" exec "$POD" -- pg_restore -h postgres -U infoline_owner -d infoline \
  --clean --if-exists --no-owner --single-transaction "/backups/$FILE"
echo "RESTORE_OK en $(( $(date +%s) - START )) s"
kubectl -n "$NS" delete pod "$POD" --wait=false >/dev/null
