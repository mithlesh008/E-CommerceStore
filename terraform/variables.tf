variable "aws_region" {
  description = "AWS region for the exam deployment."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used for AWS resource names and tags."
  type        = string
  default     = "ecommerce-exam"
}

variable "instance_type" {
  description = "EC2 instance type. This example uses t3.medium for the app plus MongoDB containers."
  type        = string
  default     = "t3.medium"
}

variable "dockerhub_username" {
  description = "Docker Hub namespace containing the five public application images."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]*$", var.dockerhub_username))
    error_message = "Enter your lowercase Docker Hub namespace."
  }
}

variable "image_tag" {
  description = "Tag used for each Docker Hub image."
  type        = string
  default     = "exam-v1"

  validation {
    condition     = can(regex("^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$", var.image_tag))
    error_message = "Enter a valid Docker image tag."
  }
}

variable "key_name" {
  description = "Optional existing EC2 key-pair name. Leave null to disable SSH access."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_cidr" {
  description = "Optional administrator IPv4 CIDR for SSH, e.g. 203.0.113.10/32. Empty disables SSH ingress."
  type        = string
  default     = ""

  validation {
    condition     = var.ssh_cidr == "" || can(regex("^[0-9.]+/32$", var.ssh_cidr) && cidrnetmask(var.ssh_cidr) == "255.255.255.255")
    error_message = "Use a single administrator IPv4 address with /32, or leave SSH disabled."
  }
}
