variable "aws_region" {
  description = "Région AWS de déploiement."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Nom de l'environnement."
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Préfixe de nommage des ressources."
  type        = string
  default     = "cloud5"
}

variable "owner" {
  description = "Propriétaire des ressources (tag Owner)."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloc réseau principal."
  type        = string
  default     = "10.20.0.0/16"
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
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4
}

variable "db_instance_class" {
  description = "Classe d'instance RDS."
  type        = string
  default     = "db.t3.micro"
}
