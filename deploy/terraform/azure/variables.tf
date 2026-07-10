variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "vnet_cidr" {
  description = "VNet CIDR block"
  type        = string
  default     = "10.20.0.0/16"
}
