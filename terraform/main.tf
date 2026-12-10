resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}



resource "azurerm_resource_group" "main" {
  name     = "rg-${var.environment}-devops"
  location = var.location

  tags = {
    environment = var.environment
    project     = "devops-academia"
  }
}


resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-${var.environment}-devops"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "aks${var.environment}devops"

  default_node_pool {
    name       = "default"
    node_count = 2
    vm_size    = "Standard_E2bds_v5"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    environment = var.environment
    project     = "devops-academia"
  }
}



resource "azurerm_container_registry" "acr" {
  name                = "acrdevops${var.environment}${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  sku           = "Basic"
  admin_enabled = true

  tags = {
    environment = var.environment
    project     = "devops-academia"
  }
}

resource "azurerm_role_assignment" "aks_acr" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id

  depends_on = [
    azurerm_kubernetes_cluster.aks,
    azurerm_container_registry.acr
  ]
}
