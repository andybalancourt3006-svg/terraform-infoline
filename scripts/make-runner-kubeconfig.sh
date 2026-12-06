#!/usr/bin/env bash
# ============================================================
# Fabrique le fichier kubeconfig du runner GitHub à partir du ServiceAccount "github-deployer".
# À lancer par l'administrateur (andyb). Écrit le fichier dans le dossier du compte ghrunner.
# Usage : ./scripts/make-runner-kubeconfig.sh
# ============================================================
set -euo pipefail
OUT=/home/ghrunner/.kube/config
TOKEN=$(kubectl -n infoline-ci get secret github-deployer-token -o jsonpath='{.data.token}' | base64 -d)
CA=$(kubectl -n infoline-ci get secret github-deployer-token -o jsonpath='{.data.ca\.crt}')
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')

TMP=$(mktemp)
cat > "$TMP" <<KCFG
apiVersion: v1
kind: Config
clusters:
  - name: infoline-k3s
    cluster:
      server: ${SERVER}
      certificate-authority-data: ${CA}
users:
  - name: github-deployer
    user:
      token: ${TOKEN}
contexts:
  - name: github-deployer@infoline-k3s
    context:
      cluster: infoline-k3s
      user: github-deployer
current-context: github-deployer@infoline-k3s
KCFG
sudo mkdir -p /home/ghrunner/.kube
sudo mv "$TMP" "$OUT"
sudo chown -R ghrunner:ghrunner /home/ghrunner/.kube
sudo chmod 600 "$OUT"
echo "Kubeconfig du runner écrit dans $OUT (droits limités aux namespaces InfoLine)."
