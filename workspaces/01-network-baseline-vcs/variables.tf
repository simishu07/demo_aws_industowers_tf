variable "region" {
  type        = string
  description = "AWS India region."
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the shared baseline VPC."
  default     = "10.42.0.0/16"
}

variable "use_existing_default_vpc" {
  type        = bool
  description = "Set true to look up default VPC instead of provisioning a new VPC."
  default     = false
}
