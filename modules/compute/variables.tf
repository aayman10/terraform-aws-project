variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "ami_id" {
  description = "AMI ID used by the application servers"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs of the private subnets"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security group ID for application servers"
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the ALB target group"
  type        = string
}

variable "desired_capacity" {
  description = "Desired number of application instances"
  type        = number
}

variable "min_size" {
  description = "Minimum number of application instances"
  type        = number
}

variable "max_size" {
  description = "Maximum number of application instances"
  type        = number
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
}
