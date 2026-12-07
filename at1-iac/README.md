# AT1 — Infrastructure as Code (Terraform, AWS)

Cible **cloud** du projet InfoLine. Le même code applicatif et les mêmes manifestes Kustomize
(`deploy/k8s/overlays/prod`) tournent aujourd'hui sur K3s (local) et pourraient tourner sur ce cluster EKS.

| Dossier | Rôle | Ordre |
|---|---|---|
| `s3-backend/` | bucket S3 de l'état Terraform (versionné, chiffré, privé) | 1 |
| `eks/` | VPC (2 AZ, NAT unique) + EKS 1.37 + 2 nœuds t3.medium + pilote EBS (Pod Identity) | 2 |
| `lambda/` | fonction Lambda de démonstration (AT1 d'origine) | indépendant |

## Vérifié en continu (sans AWS)
Le pipeline exécute `terraform fmt -check`, `init -backend=false` et `validate` sur les 3 dossiers
à chaque push (job « Terraform (fmt + validate) »). Aucune ressource n'est créée.

## Créer réellement l'infrastructure (NON FAIT — coûts)
Estimation **eu-west-1**, à la demande, prix publics consultés le 07/12/2026 :

| Ressource | Prix | Par heure |
|---|---|---|
| Plan de contrôle EKS (support standard) | 0,10 $/h | 0,100 $ |
| 2 × t3.medium | 0,0456 $/h | 0,091 $ |
| NAT Gateway (+ 0,04-0,05 $/Go traité) | ≈ 0,048 $/h* | 0,048 $ |
| IPv4 publique de la NAT | 0,005 $/h | 0,005 $ |
| 2 volumes EBS gp3 20 Go | ≈ 0,088 $/Go-mois | ≈ 0,005 $ |
| **Total** | | **≈ 0,25 $/h ≈ 6 $/jour ≈ 180 $/mois** |

\* tarif Irlande à confirmer dans l'AWS Pricing Calculator.
Une démonstration de 3 h coûterait ≈ 0,75 $, **à condition de lancer `terraform destroy` juste après**.

```bash
# 1) backend (une seule fois)
cd at1-iac/s3-backend && cp terraform.tfvars.example terraform.tfvars   # adapter bucket_name
terraform init && terraform plan          # puis apply SEULEMENT après accord sur le coût
# 2) cluster
cd ../eks && cp backend.hcl.example backend.hcl                          # même bucket
terraform init -backend-config=backend.hcl && terraform plan
# après apply :
$(terraform output -raw configure_kubectl)
kubectl apply -f k8s/storageclass-gp3.yaml
# 3) détruire
terraform destroy
```

## Limites assumées
- NAT unique et nœuds sur 2 AZ : pas de haute disponibilité complète.
- Point d'accès API du cluster public (protégé par IAM) : à restreindre par IP en production.
- Les images restent sur GHCR (public) : pas d'ECR.
