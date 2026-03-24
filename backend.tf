terraform {
  backend "azurerm" {
    resource_group_name = "rg-1"
    storage_account_name = "devtask"
    container_name = "tfstate1"
    key = "remotestate1.tfstate"   
    use_azuread_auth = false
  }
}