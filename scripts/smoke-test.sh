#!/usr/bin/env bash
# ============================================================
# Tests de fumée (smoke tests) APRÈS un déploiement.
# Ils sont lancés depuis un petit pod "curl" DANS le namespace : on teste l'application
# exactement comme un utilisateur, en passant par le front (Nginx) puis l'API.
# Usage : ./scripts/smoke-test.sh <test|staging|prod> <version-attendue> [lecture-seule]
#   lecture-seule : en prod, on ne crée pas de ticket de test dans les vraies données.
# Code retour ≠ 0 en cas d'échec  =>  le pipeline s'arrête et ouvre une issue.
# ============================================================
set -euo pipefail
ENV="${1:?Usage: $0 env version [lecture-seule]}"
EXPECTED="${2:?version attendue manquante}"
MODE="${3:-complet}"
NS="infoline-${ENV}"
BASE="http://front.${NS}.svc.cluster.local"

SCRIPT=$(cat <<SH
set -e
echo "1) Version déployée"
V=\$(curl -fsS ${BASE}/api/version); echo "   \$V"
echo "\$V" | grep -q '"version":"${EXPECTED}"' || { echo "ÉCHEC : version attendue ${EXPECTED}"; exit 1; }
echo "2) Page d'accueil"
curl -fsS ${BASE}/ | grep -q "<app-root" || { echo "ÉCHEC : page Angular absente"; exit 1; }
echo "3) Liste des tickets"
curl -fsS ${BASE}/api/tickets >/dev/null
if [ "${MODE}" != "lecture-seule" ]; then
  echo "4) Création d'un ticket de test"
  curl -fsS -X POST -H 'Content-Type: application/json' \
       -d '{"title":"[smoke-test] ${EXPECTED}","description":"Ticket créé automatiquement par le pipeline"}' \
       ${BASE}/api/tickets >/dev/null
  curl -fsS ${BASE}/api/tickets | grep -q "smoke-test" || { echo "ÉCHEC : ticket non retrouvé"; exit 1; }
fi
echo "SMOKE_TESTS_OK env=${ENV} version=${EXPECTED}"
SH
)

kubectl -n "$NS" run "smoke-$(date +%s)" --rm -i --restart=Never --quiet \
  --image=curlimages/curl:8.11.1 --command -- sh -c "$SCRIPT"
