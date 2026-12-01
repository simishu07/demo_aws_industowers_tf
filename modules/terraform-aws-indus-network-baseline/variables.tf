variable "region" {
  type        = string
  description = "AWS India region for the shared network baseline."
  default     = "ap-south-1"

  validation {
    condition     = contains(["ap-south-1", "ap-south-2"], var.region)
    error_message = "IndusTowers data residency requires an approved India region (ap-south-1 or ap-south-2)."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the IndusTowers shared baseline VPC."
  default     = "10.42.0.0/16"
}

variable "environment" {
  type        = string
  description = "Environment identifier (shared, dev, prod)."
  default     = "shared"
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center code."
  default     = "CC-CORE-NET-01"
}

variable "owner_email" {
  type        = string
  description = "Network owner contact email."
  default     = "platform-coe@industowers-demo.example"
}

variable "use_existing_default_vpc" {
  type        = bool
  description = "When true, resolves the AWS account default VPC instead of creating a new VPC (fast, zero-EIP demo mode)."
  default     = false
}
