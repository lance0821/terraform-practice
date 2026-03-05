variable "domain" {
  type        = string
  description = "Domain name for this SG module instance (e.g., edge, app, data)."
}

variable "csv_path" {
  type        = string
  description = "Path to the CSV file containing SG rules for this domain."
}

variable "targets_map" {
  type        = map(string)
  description = "Map of named target -> CIDR values used to resolve cidr_block values from CSV."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where the security group will be created."
}

variable "project_name" {
  type        = string
  description = "Project slug used in SG naming."
}

variable "environment" {
  type        = string
  description = "Environment name used in SG naming and tags."
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags merged into SG tags."
  default     = {}
}

variable "migration_wave" {
  type        = string
  description = "Migration wave tag value."
}
