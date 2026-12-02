# Module storage

Bucket S3 prive pour les ressources, journaux et sauvegardes de l'application.

## Ressources

| Ressource | Role |
|---|---|
| `aws_s3_bucket` | Bucket nomme `<projet>-<env>-storage-<compte>` |
| `aws_s3_bucket_public_access_block` | Bloque tout acces public |
| `aws_s3_bucket_versioning` | Versioning actif |
| `aws_s3_bucket_server_side_encryption_configuration` | Chiffrement AES-256 au repos |
| `aws_s3_bucket_lifecycle_configuration` | Expiration des anciennes versions (30 j), des logs (90 j) et des envois incomplets (7 j) |
| `aws_s3_bucket_policy` | Refuse les acces HTTP non chiffres |

## Choix de conception

- Aucun acces public : aucune exigence ne le justifie (section 8).
- Chiffrement SSE-S3 (AES-256) : cle geree par AWS, aucune gestion de cle supplementaire.
- `force_destroy` active seulement en dev pour permettre `terraform destroy`.
- L'acces des instances passe par `LabInstanceProfile` (AWS Academy).

## Exemple

```hcl
module "storage" {
  source = "../../modules/storage"

  project_name  = "cloud5"
  environment   = "dev"
  force_destroy = true
  tags          = local.common_tags
}
```

## Entrees

| Nom | Type | Defaut | Description |
|---|---|---|---|
| `project_name` | string | - | Prefixe de nommage |
| `environment` | string | - | dev, test ou prod |
| `force_destroy` | bool | `false` | Supprime le bucket meme non vide |
| `noncurrent_version_expiration_days` | number | `30` | Retention des anciennes versions |
| `logs_expiration_days` | number | `90` | Retention du prefixe `logs/` |
| `tags` | map(string) | `{}` | Tags supplementaires |

## Sorties

`bucket_name`, `bucket_arn`.
