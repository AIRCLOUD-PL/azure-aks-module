# Basic AKS Example

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Resource Group
resource "azurerm_resource_group" "test" {
  name     = var.resource_group_name
  location = var.location
}

# Minimal networking required by the module
resource "azurerm_virtual_network" "test" {
  name                = "${var.resource_group_name}-vnet"
  location            = azurerm_resource_group.test.location
  resource_group_name = azurerm_resource_group.test.name
  address_space       = ["10.1.0.0/16"]
}

resource "azurerm_subnet" "test" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.test.name
  virtual_network_name = azurerm_virtual_network.test.name
  address_prefixes     = ["10.1.1.0/24"]
}

# Use the AKS module
module "aks" {
  source = "../../"

  environment         = var.environment
  location            = azurerm_resource_group.test.location
  location_short      = var.location_short
  resource_group_name = azurerm_resource_group.test.name
  resource_group_id   = azurerm_resource_group.test.id
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  vnet_id        = azurerm_virtual_network.test.id
  vnet_subnet_id = azurerm_subnet.test.id

  enable_private_cluster = var.enable_private_cluster
  sku_tier               = var.sku_tier
}

# Variables
variable "environment" {
  description = "Environment name (dev, test, prod, etc.)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Location for resources"
  type        = string
  default     = "westeurope"
}

variable "location_short" {
  description = "Short name for the location (e.g., 'weu' for West Europe)"
  type        = string
  default     = "weu"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "example-aks-rg"
}

variable "dns_prefix" {
  description = "DNS prefix for the cluster"
  type        = string
  default     = "example-aks"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28.0"
}

variable "enable_private_cluster" {
  description = "Enable private cluster"
  type        = bool
  default     = true
}

variable "sku_tier" {
  description = "SKU tier"
  type        = string
  default     = "Free"
}

# Outputs
output "cluster_name" {
  value = module.aks.aks_cluster_name
}

output "cluster_id" {
  value = module.aks.aks_cluster_id
}
