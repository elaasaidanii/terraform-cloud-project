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
  description = "Sous-reseaux prives applicatifs (un par zone) ou l'ASG lance les instances."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Il faut au moins 2 sous-reseaux (2 zones) pour la haute disponibilite."
  }
}

variable "security_group_id" {
  description = "Security Group applicatif (HTTP uniquement depuis le Security Group de l'ALB)."
  type        = string
}

variable "target_group_arn" {
  description = "ARN du Target Group de l'ALB auquel l'ASG enregistre ses instances."
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "min_size doit etre superieur ou egal a 1."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size doit etre superieur ou egal a min_size."
  }
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaite au demarrage (entre min_size et max_size)."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "desired_capacity doit etre compris entre min_size et max_size."
  }
}

variable "cpu_target_value" {
  description = "Charge CPU moyenne cible (%) de la politique de mise a l'echelle automatique."
  type        = number
  default     = 50
}

variable "instance_profile_name" {
  description = "Instance profile IAM des EC2. AWS Academy : LabInstanceProfile (creation de roles impossible)."
  type        = string
  default     = "LabInstanceProfile"
}

variable "tags" {
  description = "Tags communs propages aux instances et volumes (les default_tags du provider ne s'appliquent pas aux ressources lancees par l'ASG)."
  type        = map(string)
  default     = {}
}

variable "encrypt_root_volume" {
  description = "Chiffre le disque racine. A desactiver dans AWS Academy si le lancement echoue (Client.InternalError)."
  type        = bool
  default     = true
}
