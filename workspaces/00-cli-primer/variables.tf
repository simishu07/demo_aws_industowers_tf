variable "region" {
  type        = string
  description = "AWS region for the Act 0 primer."
  default     = "ap-south-1"
}

variable "tower_site_id" {
  type        = string
  description = "Sample IndusTowers site ID."
  default     = "DEL-IN-8821"
}

variable "owner_email" {
  type        = string
  description = "Owner email tag."
  default     = "platform-coe@industowers-demo.example"
}
