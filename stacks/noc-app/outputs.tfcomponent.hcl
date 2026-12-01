output "instance_id" {
  type  = string
  value = component.noc_vm.instance_id
}

output "private_ip" {
  type  = string
  value = component.noc_vm.private_ip
}
