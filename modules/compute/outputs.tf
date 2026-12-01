output "autoscaling_group_name" {
  description = "Nom de l'Auto Scaling Group."
  value       = aws_autoscaling_group.this.name
}

output "launch_template_id" {
  description = "Identifiant du Launch Template."
  value       = aws_launch_template.this.id
}

output "ami_id" {
  description = "AMI Amazon Linux 2023 utilisee."
  value       = data.aws_ami.al2023.id
}
