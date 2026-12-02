variable "location" {
  description = "Region Azure dla wszystkich zasobów projektu."
  type        = string
  default     = "swedencentral"
}

variable "resource_group_name" {
  description = "Nazwa grupy zasobów projektu."
  type        = string
  default     = "rg-mgr-juiceshop"
}

variable "acr_name" {
  description = "Rejestr wariantu DevSecOps; nazwa globalnie unikalna, 5-50 liter i cyfr."
  type        = string
  default     = "acrmgrjuiceshop"

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "Nazwa rejestru może zawierać tylko litery i cyfry (5-50 znaków)."
  }
}

variable "acr_baseline_name" {
  description = "Rejestr wariantu bazowego; nazwa globalnie unikalna, 5-50 liter i cyfr."
  type        = string
  default     = "acrmgrjuiceshopbase"

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_baseline_name))
    error_message = "Nazwa rejestru może zawierać tylko litery i cyfry (5-50 znaków)."
  }
}
