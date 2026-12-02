# Module database

Base PostgreSQL RDS dans les sous-reseaux prives base de donnees, avec standby Multi-AZ.

## Ressources

| Ressource | Role |
|---|---|
| `aws_db_subnet_group` | Groupe de sous-reseaux prives (2 zones) |
| `aws_db_parameter_group` | Parametres : SSL obligatoire (`rds.force_ssl = 1`) |
| `aws_db_instance` | PostgreSQL 16, chiffre, Multi-AZ, non public |

## Choix de conception et securite

- **`publicly_accessible = false`** et sous-reseaux sans route Internet : la base
  n'est pas joignable depuis Internet (section 9).
- **Security Group** : 5432 uniquement depuis le Security Group applicatif (section 8).
- **Aucun mot de passe dans Git** : `manage_master_user_password = true`, le mot de
  passe est genere par AWS et stocke dans Secrets Manager (sections 8 et 23).
- **Chiffrement au repos** (`storage_encrypted`) et en transit (`rds.force_ssl`).
- **`skip_final_snapshot = true`** : choix pedagogique pour pouvoir detruire
  l'environnement sans residu. A desactiver en production.
- **Multi-AZ** : standby synchrone dans l'autre zone. Il double le cout de la classe
  d'instance. Variable `multi_az` pour le desactiver en cas de limite du compte.

## Exemple

```hcl
module "database" {
  source = "../../modules/database"

  project_name      = "cloud5"
  environment       = "dev"
  subnet_ids        = module.network.private_db_subnet_ids
  security_group_id = module.security.db_security_group_id
  db_instance_class = "db.t3.micro"
  multi_az          = true
  tags              = local.common_tags
}
```

## Entrees

| Nom | Type | Defaut | Description |
|---|---|---|---|
| `project_name` | string | - | Prefixe de nommage |
| `environment` | string | - | dev, test ou prod |
| `subnet_ids` | list(string) | - | Sous-reseaux DB (2 minimum) |
| `security_group_id` | string | - | Security Group de la base |
| `db_instance_class` | string | `db.t3.micro` | Classe RDS |
| `engine_version` | string | `16` | Version majeure PostgreSQL |
| `parameter_group_family` | string | `postgres16` | Famille de parametres |
| `allocated_storage` | number | `20` | Stockage en Go |
| `db_name` | string | `appdb` | Base initiale |
| `username` | string | `dbadmin` | Administrateur |
| `multi_az` | bool | `true` | Standby Multi-AZ |
| `backup_retention_period` | number | `1` | Jours de sauvegarde |
| `tags` | map(string) | `{}` | Tags supplementaires |

## Sorties

`db_endpoint`, `db_address`, `db_port`, `db_instance_id`, `master_user_secret_arn`.
