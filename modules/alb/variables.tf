variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group"
  type        = string
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
}

variable "enable_deletion_protection" {
  description = "Block deletion of the ALB, including by terraform destroy"
  type        = bool
}
