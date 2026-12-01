variable "app_code" {
  type        = string
  description = "Application identifier."
  default     = "airtel-noc"
}

variable "environment" {
  type        = string
  description = "Lifecycle environment (dev, test, prod)."
  default     = "prod"
}

variable "size" {
  type        = string
  description = "Compute size (S, M, L)."
  default     = "S"
}

variable "region" {
  type        = string
  description = "Target AWS region."
  default     = "ap-south-1"
}

variable "tenant" {
  type        = string
  description = "Telco customer tenant."
  default     = "airtel"
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center."
  default     = "CC-AIRTEL-NOC-01"
}

variable "owner_email" {
  type        = string
  description = "Technical owner email."
  default     = "noc-ops@industowers-demo.example"
}

variable "data_classification" {
  type        = string
  description = "Data classification."
  default     = "confidential"
}

variable "tower_site_id" {
  type        = string
  description = "IndusTowers site/circle code."
  default     = "DEL-IN-8821"
}

variable "allow_public_ip" {
  type        = bool
  description = "Set true only to trigger Sentinel P4 policy failure."
  default     = false
}

variable "extra_ssh_cidrs" {
  type        = list(string)
  description = "Set [\"0.0.0.0/0\"] only to trigger Sentinel P4 open-SSH failure."
  default     = []
}

variable "use_shared_network_outputs" {
  type        = bool
  description = "Act 7 toggle: when true, pulls vpc_id and subnet_id from indus-network-baseline via tfe_outputs."
  default     = false
}
