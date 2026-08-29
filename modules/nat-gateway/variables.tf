variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "public_subnet_id" {
  description = "ID of the public subnet where the NAT Gateway will be created"
  type        = string
}

variable "private_route_table_ids" {
  description = "IDs of the private route tables that will use the NAT Gateway"
  type        = list(string)
}