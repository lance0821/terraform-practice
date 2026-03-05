variable "enable_migration_stack" {
	type        = bool
	description = "Enable or disable migration SG/rule resources safely."
	default     = true
}

variable "project_name" {
	type        = string
	description = "Project slug used for naming and tagging."
	default     = "terraform-practice"
}

variable "environment" {
	type        = string
	description = "Environment label used for naming and tagging."
	default     = "dev"
}

variable "owner" {
	type        = string
	description = "Ownership tag value."
	default     = "platform"
}

variable "team" {
	type        = string
	description = "Team tag value."
	default     = "devops"
}

variable "migration_wave" {
	type        = string
	description = "Migration wave tag value."
	default     = "wave-1"
}

variable "extra_tags" {
	type        = map(string)
	description = "Optional additional tags merged into SG tags."
	default     = {}
}
