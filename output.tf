output "vm_public_ip" {
  value       = azurerm_public_ip.vm.ip_address
  description = "Use this IP to SSH into the VM"
}

output "vm_private_ip" {
  value       = azurerm_network_interface.vm.private_ip_address
  description = "VM private IP inside snet-public"
}

output "vnet_name" {
  value = azurerm_virtual_network.main.name
}

output "resource_group_name" {
  value = azurerm_resource_group.rg-2.name
}
