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

variable "aws_region" {
  description = "Region du bucket (necessaire a la creation par la CLI AWS)."
  type        = string
  default     = "us-east-1"
}

variable "force_destroy" {
  description = "Permet de supprimer le bucket meme s'il contient des objets (pratique en dev, a desactiver en prod)."
  type        = bool
  default     = false
}

variable "noncurrent_version_expiration_days" {
  description = "Duree de conservation des anciennes versions d'objets (jours)."
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_expiration_days >= 1
    error_message = "noncurrent_version_expiration_days doit etre superieur ou egal a 1."
  }
}

variable "logs_expiration_days" {
  description = "Duree de conservation des objets du prefixe logs/ (jours)."
  type        = number
  default     = 90

  validation {
    condition     = var.logs_expiration_days >= 1
    error_message = "logs_expiration_days doit etre superieur ou egal a 1."
  }
}

variable "tags" {
  description = "Tags supplementaires."
  type        = map(string)
  default     = {}
}
