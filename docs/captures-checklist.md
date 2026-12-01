# Checklist des captures d'ecran

Les captures servent a trois endroits : le **depot GitHub** (docs/screenshots/),
le **rapport** (10 a 15 pages) et la **presentation** de soutenance (PDF section 24 et 26).

## Regles

- Format PNG, nom `NN-description.png`, rangees dans `docs/screenshots/`.
- Prendre la capture **avant** `terraform destroy` : apres, les ressources n'existent plus.
- Masquer ou flouter : ID de compte AWS, cles, tokens, mots de passe.
- Garder l'heure et la region (us-east-1) visibles quand c'est possible.
- Cocher la case des qu'une capture est faite.

## Suivi

Legende usage : **R** = depot GitHub, **P** = rapport, **S** = soutenance.

| Fait | Niveau | Capture | Fichier | Usage |
|---|---|---|---|---|
| [ ] | 1 Backend | Bucket S3 de l'etat : onglet Properties (versioning active, chiffrement active) | `01-backend-bucket-properties.png` | R P S |
| [ ] | 1 Backend | Objet `dev/terraform.tfstate` present dans le bucket | `01-backend-state-object.png` | R P S |
| [ ] | 2 Network | Terminal : `terraform fmt -check`, `validate` (Success) et `plan` sans erreur | `02-network-plan.png` | R P |
| [ ] | 2 Network | Terminal : `terraform apply` termine + outputs | `02-network-apply.png` | R P |
| [ ] | 2 Network | Console VPC : VPC 10.20.0.0/16 avec son nom | `02-network-vpc.png` | R P S |
| [ ] | 2 Network | Console VPC : liste des 6 sous-reseaux (CIDR + zone) | `02-network-subnets.png` | R P S |
| [ ] | 2 Network | Console VPC : **Resource map** du VPC (vue d'ensemble) | `02-network-resource-map.png` | R P S |
| [ ] | 2 Network | Tables de routage : public -> IGW, app -> NAT, DB sans route Internet | `02-network-route-tables.png` | P |
| [ ] | 2 Network | NAT Gateway et Internet Gateway (statut Available / Attached) | `02-network-nat-igw.png` | P |
| [ ] | 3 Security | Les 3 Security Groups et leurs regles entrantes | `03-security-groups.png` | R P S |
| [ ] | 4 Load balancer | ALB (2 zones) et listener | `04-alb.png` | R P S |
| [ ] | 4 Load balancer | Target Group avec health check | `04-target-group.png` | P |
| [ ] | 5 Compute | Launch Template | `05-launch-template.png` | P |
| [ ] | 5 Compute | ASG : min 2 / max 4, instances reparties sur 2 zones | `05-asg.png` | R P S |
| [ ] | 5 Compute | Target Group avec 2 cibles **Healthy** | `05-target-group-healthy.png` | R P S |
| [ ] | 5 Compute | Page web de l'ALB (nom d'hote visible) | `05-web-page.png` | R P S |
| [ ] | 5 Compute | Deux actualisations montrant deux hotes differents | `05-load-balancing.png` | P S |
| [ ] | 6 Database | RDS : Multi-AZ, sous-reseaux prives, Publicly accessible = No | `06-rds.png` | R P S |
| [ ] | 6 Database | Test depuis Internet : connexion a la base refusee | `06-db-denied.png` | P |
| [ ] | 7 Storage | Bucket S3 : versioning, chiffrement, Block public access | `07-s3-storage.png` | P |
| [ ] | 8 Pipeline | Workflow GitHub Actions : fmt, init, validate, plan reussis | `08-pipeline-success.png` | R P S |
| [ ] | 8 Pipeline | Plan publie en artefact ou en commentaire de la Pull Request | `08-pipeline-plan.png` | R P |
| [ ] | 8 Pipeline | Approbation manuelle (environment test ou prod) | `08-pipeline-approval.png` | P S |
| [ ] | Tests | Arret d'une instance EC2 : le site reste disponible | `09-test-failure.png` | R P S |
| [ ] | Tests | Auto Scaling : capacite modifiee, nombre d'instances adapte | `09-test-autoscaling.png` | P |
| [ ] | Tests | Resultats `fmt`, `validate`, `plan` finaux | `09-test-terraform.png` | P |
| [ ] | Tests | `terraform destroy` termine (Destroy complete) | `09-destroy.png` | R P S |
| [ ] | Git | Historique des commits et une Pull Request | `10-git-history.png` | P |
| [ ] | Couts | Estimation des couts (tableau ou capture du calculateur) | `10-cost-estimate.png` | P S |

## Pour la soutenance

Preparer une courte video ou des captures de secours de la demonstration
(deploiement, page web, panne, destruction) au cas ou le Learner Lab serait indisponible.
