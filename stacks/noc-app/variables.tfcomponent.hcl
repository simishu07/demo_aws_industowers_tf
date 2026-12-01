variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "tower_site_id" {
  type = string
}

variable "identity_token" {
  type      = string
  ephemeral = true
}

variable "role_arn" {
  type = string
}
