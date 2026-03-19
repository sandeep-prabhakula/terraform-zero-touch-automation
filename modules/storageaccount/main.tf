provider "azurerm" {
  features {
    
  }
}
resource "azurerm_storage_account" "exampleStorageAcc" {
  name = var.storageAccName
  resource_group_name = var.rgName
  location = var.location
  account_tier = "Standard"
  account_replication_type = "LRS"
}
resource "azurerm_storage_container" "exampleStorageContainer" {
  name = var.containerName
  storage_account_id = azurerm_storage_account.exampleStorageAcc.id
}
