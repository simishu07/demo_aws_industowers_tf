variable "region" {
  type        = string
  description = "Approved India AWS region."
  default     = "ap-south-1"
}

variable "app_code" {
  type        = string
  description = "Workload identifier."
  default     = "vi-energy"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "size" {
  type    = string
  default = "S"
}

variable "tenant" {
  type    = string
  default = "vi"
}

variable "cost_center" {
  type    = string
  default = "CC-VI-ENERGY-DEV"
}

variable "owner_email" {
  type    = string
  default = "energy-analytics@industowers-demo.example"
}

variable "data_classification" {
  type    = string
  default = "internal"
}

variable "tower_site_id" {
  type    = string
  default = "BOM-IN-4410"
}
