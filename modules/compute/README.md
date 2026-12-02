# Module compute

Launch Template et Auto Scaling Group qui lancent des serveurs nginx dans les
sous-reseaux prives applicatifs, enregistres dans le Target Group de l'ALB.

## Ressources

| Ressource | Role |
|---|---|
| `aws_launch_template` | AMI Amazon Linux 2023, `user_data` nginx, IMDSv2, disque chiffre |
| `aws_autoscaling_group` | 2 a 4 instances sur 2 zones, health check ELB |
| `aws_autoscaling_policy` | Mise a l'echelle automatique sur la charge CPU moyenne (50 %) |

## Choix de conception

- **IMDSv2 obligatoire** et disque racine chiffre (section 8).
- **Health check de type ELB** : une instance Unhealthy pour l'ALB est remplacee
  automatiquement, ce qui assure la continuite apres une panne (section 9, test de panne).
- **`LabInstanceProfile`** : AWS Academy interdit la creation de roles IAM.
- **Tags** : les `default_tags` du provider ne s'appliquent pas aux instances
  lancees par l'ASG, donc `var.tags` est propage explicitement.
- La page affiche nom d'hote, identifiant d'instance et zone (section 21).

## Exemple

```hcl
module "compute" {
  source = "../../modules/compute"

  project_name      = "cloud5"
  environment       = "dev"
  subnet_ids        = module.network.private_app_subnet_ids
  security_group_id = module.security.app_security_group_id
  target_group_arn  = module.load_balancer.target_group_arn
  instance_type     = "t3.micro"
  min_size          = 2
  max_size          = 4
  desired_capacity  = 2
  tags              = local.common_tags
}
```

## Entrees

| Nom | Type | Defaut | Description |
|---|---|---|---|
| `project_name` | string | - | Prefixe de nommage |
| `environment` | string | - | dev, test ou prod |
| `subnet_ids` | list(string) | - | Sous-reseaux prives app (2 minimum) |
| `security_group_id` | string | - | Security Group applicatif |
| `target_group_arn` | string | - | Target Group de l'ALB |
| `instance_type` | string | `t3.micro` | Type d'instance |
| `min_size` | number | `2` | Instances minimum |
| `max_size` | number | `4` | Instances maximum |
| `desired_capacity` | number | `2` | Instances au demarrage |
| `cpu_target_value` | number | `50` | CPU moyen cible (%) |
| `instance_profile_name` | string | `LabInstanceProfile` | Profil IAM des EC2 |
| `tags` | map(string) | `{}` | Tags propages aux instances |

## Sorties

`autoscaling_group_name`, `launch_template_id`, `ami_id`.
