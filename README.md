# InfoLine Helpdesk — projet DevOps (titre Administrateur système DevOps, TP-01414)

Portail interne de déclaration et de suivi des incidents informatiques d'une PME fictive, **livré en continu** :
chaque `git push` sur `main` déclenche les tests, construit les images, puis déploie la **même version**
successivement en **test**, **staging** (préproduction) et **prod** (après validation manuelle).

> L'état du projet présenté au premier jury est conservé dans la branche `archive/jury-1-original`.

## Architecture

```
git push ─► GitHub Actions ─► tests API + tests front ─► images GHCR (tag = sha du commit)
                                └─► runner auto-hébergé ─► K3s : infoline-test ─► infoline-staging ─► infoline-prod
Chaque namespace : front (Nginx) ─► api (Spring Boot) ─► postgres (StatefulSet + PVC) + sauvegarde CronJob
```

| Dossier | Contenu |
|---|---|
| `app/api` | API REST Spring Boot 4.1 / Java 21, PostgreSQL, migrations Flyway, tests JUnit + Testcontainers |
| `app/front` | Angular 21 servi par Nginx (non-root), relais `/api` vers le Service `api` |
| `deploy/compose` | Environnement de développement Docker Compose |
| `deploy/k8s/base` | Description commune des 3 environnements (Kustomize) |
| `deploy/k8s/overlays/{test,staging,prod}` | Seules différences : namespace, répliques, URL, version d'image |
| `deploy/k8s/ci` | Droits limités (RBAC) du runner GitHub |
| `scripts/` | Secrets, déploiement, smoke tests, sauvegarde, restauration |
| `.github/workflows/ci-cd.yml` | Pipeline CI/CD |
| `at1-iac/` | Terraform AWS (AT1) |
| `at3-observability/` | Logs centralisés (AT3) : Fluent Bit 5.2 → Elasticsearch 8.19 → Kibana 8.19, déployés par `kubectl apply -k` |

## Démarrage rapide (poste développeur)

```bash
cd deploy/compose && cp .env.example .env   # puis changer les mots de passe
docker compose up -d --build                 # http://localhost:8080
```

## Déploiement manuel sur Kubernetes (K3s)

```bash
./scripts/create-secrets.sh test             # mots de passe générés, jamais dans Git
kubectl apply -k deploy/k8s/overlays/test
./scripts/deploy.sh test sha-1a2b3c4         # déployer / revenir à une version précise
```

## Sauvegarde et restauration

```bash
./scripts/backup-now.sh test                 # sauvegarde immédiate (sinon : chaque nuit à 2 h)
./scripts/restore-db.sh test                 # liste des sauvegardes
./scripts/restore-db.sh test infoline-AAAAMMJJ-HHMMSS.dump
```

## Limites connues (environnement de démonstration)

Cluster mono-nœud (pas de haute disponibilité), environnements séparés logiquement (namespaces) et non physiquement,
stockage `local-path` (disque local), pas de réplication PostgreSQL, pas de HTTPS en local.
