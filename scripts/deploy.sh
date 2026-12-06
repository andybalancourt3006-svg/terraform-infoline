#!/usr/bin/env bash
# ============================================================
# Déploie une version précise (tag d'image) dans un environnement, puis attend la fin du rolling update.
# Utilisé par le pipeline ET pour un rollback manuel :
#   ./scripts/deploy.sh <test|staging|prod> <tag>      ex. : ./scripts/deploy.sh prod sha-1a2b3c4
# ============================================================
set -euo pipefail
ENV="${1:?Usage: $0 test|staging|prod tag}"
TAG="${2:?tag manquant (ex. sha-1a2b3c4)}"
NS="infoline-${ENV}"
OWNER="${IMAGE_OWNER:-andybalancourt3006-svg}"
OVERLAY="$(cd "$(dirname "$0")/.." && pwd)/deploy/k8s/overlays/${ENV}"

# Copie temporaire de l'overlay : on ne modifie pas les fichiers suivis par Git
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
cp -r "$OVERLAY/../.." "$WORK/k8s"
cd "$WORK/k8s/overlays/${ENV}"
kustomize edit set image \
  "infoline-api=ghcr.io/${OWNER}/infoline-api:${TAG}" \
  "infoline-front=ghcr.io/${OWNER}/infoline-front:${TAG}"

echo ">> Déploiement de ${TAG} dans ${NS}"
kubectl apply -k .

# Attend que les nouveaux pods soient prêts (readiness probe OK). Échec au bout de 3 min.
kubectl -n "$NS" rollout status deployment/api   --timeout=180s
kubectl -n "$NS" rollout status deployment/front --timeout=180s
kubectl -n "$NS" annotate deployment/api deployment/front \
  kubernetes.io/change-cause="deploy ${TAG} $(date -Iseconds)" --overwrite >/dev/null
echo "DEPLOY_OK env=${ENV} tag=${TAG}"
