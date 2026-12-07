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

# Les lectures (GET) sont retentées 5 fois, 3 s d'écart : juste après un rolling update, le réseau
# du cluster peut mettre quelques secondes à se stabiliser. Un vrai défaut échoue quand même.
# La création (POST) n'est pas retentée, pour ne pas créer de doublons.
SCRIPT=$(cat <<SH
set -e
GET="curl -fsS --max-time 10 --retry 5 --retry-delay 3 --retry-all-errors"
echo "1) Version déployée"
# Juste après le rolling update, un ancien pod en cours d'arrêt (preStop 10 s) peut encore répondre
# quelques secondes avec l'ANCIENNE version (incident run #11). On réinterroge donc pendant 60 s maximum
# jusqu'à obtenir la nouvelle version ; au-delà, c'est un vrai échec.
OK=0
for i in \$(seq 1 20); do
  V=\$(\$GET ${BASE}/api/version); echo "   essai \$i : \$V"
  if echo "\$V" | grep -q '"version":"${EXPECTED}"'; then OK=1; break; fi
  sleep 3
done
[ "\$OK" = 1 ] || { echo "ÉCHEC : version attendue ${EXPECTED}"; exit 1; }
echo "2) Page d'accueil"
\$GET ${BASE}/ | grep -q "<app-root" || { echo "ÉCHEC : page Angular absente"; exit 1; }
echo "3) Liste des tickets"
\$GET ${BASE}/api/tickets >/dev/null
if [ "${MODE}" != "lecture-seule" ]; then
  echo "4) Création d'un ticket de test"
  curl -fsS --max-time 10 -X POST -H 'Content-Type: application/json' \
       -d '{"title":"[smoke-test] ${EXPECTED}","description":"Ticket créé automatiquement par le pipeline"}' \
       ${BASE}/api/tickets >/dev/null
  \$GET ${BASE}/api/tickets | grep -q "smoke-test" || { echo "ÉCHEC : ticket non retrouvé"; exit 1; }
fi
echo "SMOKE_TESTS_OK env=${ENV} version=${EXPECTED}"
SH
)

kubectl -n "$NS" run "smoke-$(date +%s)" --rm -i --restart=Never --quiet \
  --image=curlimages/curl:8.11.1 --command -- sh -c "$SCRIPT"
