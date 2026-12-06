#!/usr/bin/env bash
# Lance immédiatement une sauvegarde (même job que la sauvegarde nocturne) et affiche son résultat.
# Usage : ./scripts/backup-now.sh test|staging|prod
set -euo pipefail
NS="infoline-${1:?Usage: $0 test|staging|prod}"
JOB="backup-manuel-$(date +%H%M%S)"
kubectl -n "$NS" create job "$JOB" --from=cronjob/postgres-backup
kubectl -n "$NS" wait --for=condition=complete "job/$JOB" --timeout=120s
kubectl -n "$NS" logs "job/$JOB"
