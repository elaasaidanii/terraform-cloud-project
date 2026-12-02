variable "project_name" {
  description = "Prefixe de nommage du projet (ex: cloud5)."
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement (dev, test ou prod)."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "subnet_ids" {
  description = "Sous-reseaux prives base de donnees (un par zone)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "RDS exige au moins 2 sous-reseaux dans 2 zones differentes."
  }
}

variable "security_group_id" {
  description = "Security Group de la base (PostgreSQL 5432 uniquement depuis le Security Group applicatif)."
  type        = string
}

variable "db_instance_class" {
  description = "Classe d'instance RDS."
  type        = string
  default     = "db.t3.micro"
}

variable "engine_version" {
  description = "Version majeure de PostgreSQL."
  type        = string
  default     = "16"
}

variable "parameter_group_family" {
  description = "Famille du groupe de parametres (doit correspondre a engine_version)."
  type        = string
  default     = "postgres16"
}

variable "allocated_storage" {
  description = "Taille du stockage en Go."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage doit etre superieur ou egal a 20 Go (minimum gp3)."
  }
}

variable "db_name" {
  description = "Nom de la base creee au demarrage."
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Nom de l'utilisateur administrateur. Le mot de passe est genere et stocke par AWS Secrets Manager."
  type        = string
  default     = "dbadmin"
}

variable "multi_az" {
  description = "Active le standby Multi-AZ (cout double)."
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Duree de conservation des sauvegardes automatiques (jours)."
  type        = number
  default     = 1
}

variable "tags" {
  description = "Tags supplementaires."
  type        = map(string)
  default     = {}
}
