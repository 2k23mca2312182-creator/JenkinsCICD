terraform {
  required_version = ">= 1.3.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Remote backend TEMPORARILY DISABLED (lab mode)
  # backend "azurerm" {
  #   resource_group_name  = "tfstate-rg-shagun"
  #   storage_account_name = "tfstatestorage1234shagun"
  #   container_name       = "terraform-state"
  #   key                  = "terraform-jenkins-lab.tfstate"
  # }
}

# -------------------------------
# Azure Provider
# -------------------------------
provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
  client_id       = var.client_id
  client_secret   = var.client_secret
  tenant_id       = var.tenant_id
}

# -------------------------------
# Resource Group (EXISTING → data)
# -------------------------------
data "azurerm_resource_group" "rg" {
  name = "JenkinsTerraformRG"
}

# -------------------------------
# Virtual Network (EXISTING → data)
# -------------------------------
data "azurerm_virtual_network" "vnet" {
  name                = "JenkinsVNet"
  resource_group_name = data.azurerm_resource_group.rg.name
}

# -------------------------------
# Subnet (EXISTING → data)
# -------------------------------
data "azurerm_subnet" "subnet" {
  name                 = "JenkinsSubnet"
  resource_group_name  = data.azurerm_resource_group.rg.name
  virtual_network_name = data.azurerm_virtual_network.vnet.name
}

# -------------------------------
# Network Security Group (NEW)
# -------------------------------
resource "azurerm_network_security_group" "nsg" {
  name                = "JenkinsNSG"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
}

# -------------------------------
# NSG Rule - Allow SSH (22)
# -------------------------------
resource "azurerm_network_security_rule" "ssh" {
  name                        = "Allow-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# -------------------------------
# Associate NSG with EXISTING Subnet
# -------------------------------
resource "azurerm_subnet_network_security_group_association" "subnet_nsg" {
  subnet_id                 = data.azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

