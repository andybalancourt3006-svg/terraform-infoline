#!/bin/sh
# Lancé par le Job es-setup. Chaque appel est un PUT/POST idempotent sur l'API REST d'Elasticsearch.
set -eu
ES="http://elasticsearch:9200"
call() {   # call MÉTHODE CHEMIN JSON
  code=$(curl -s -o /tmp/out -w '%{http_code}' -u "elastic:${ELASTIC_PASSWORD}" \
         -X "$1" "${ES}$2" -H 'Content-Type: application/json' -d "$3")
  echo "$1 $2 -> HTTP $code"
  case "$code" in 2*) ;; *) cat /tmp/out; echo; exit 1 ;; esac
}

echo "Attente d'Elasticsearch..."
until curl -s -u "elastic:${ELASTIC_PASSWORD}" "${ES}/_cluster/health" | grep -q '"status":"\(green\|yellow\)"'; do sleep 5; done

call POST /_security/user/kibana_system/_password "{\"password\":\"${KIBANA_PASSWORD}\"}"

call PUT /_security/role/infoline_logs_writer '{
  "cluster": ["monitor"],
  "indices": [{ "names": ["infoline-*"], "privileges": ["create_index", "create_doc", "auto_configure"] }]
}'
call PUT /_security/user/fluentbit "{\"password\":\"${FLUENTBIT_PASSWORD}\",\"roles\":[\"infoline_logs_writer\"]}"

call PUT /_ilm/policy/infoline-logs-7j '{
  "policy": { "phases": {
    "hot":    { "actions": {} },
    "delete": { "min_age": "7d", "actions": { "delete": {} } }
  } }
}'
# Modèle appliqué à chaque nouvel index journalier infoline-AAAA.MM.JJ
# (0 réplique : un seul nœud, sinon l'index resterait "yellow")
call PUT /_index_template/infoline-logs '{
  "index_patterns": ["infoline-*"],
  "template": { "settings": {
    "number_of_shards": 1, "number_of_replicas": 0,
    "index.lifecycle.name": "infoline-logs-7j"
  } }
}'
echo "ES_SETUP_OK"
