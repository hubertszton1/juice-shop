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

variable "aks_name" {
  description = "Nazwa klastra AKS, używana też jako prefiks DNS."
  type        = string
  default     = "aks-mgr-juiceshop"
}

variable "kubernetes_version" {
  description = "Wersja Kubernetes klastra i puli węzłów."
  type        = string
  default     = "1.36.5"
}

variable "node_vm_size" {
  description = "Rozmiar maszyn w puli węzłów."
  type        = string
  default     = "Standard_D2as_v5"
}

variable "node_count" {
  description = "Liczba węzłów; subskrypcja próbna ma limit 4 vCPU w regionie."
  type        = number
  default     = 2
}

variable "github_subject_prefix" {
  description = "Prefiks subject tokenu OIDC GitHub z identyfikatorami właściciela i repozytorium."
  type        = string
  default     = "repo:hubertszton1@82908948/juice-shop@1479958873"
}
