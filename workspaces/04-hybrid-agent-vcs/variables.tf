variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "dc_location" {
  type        = string
  description = "Represented private DC / OCI / RHOCP target."
  default     = "Gurugram-DC-Zone1"
}
