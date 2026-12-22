output "vpc_id" {
  value = aws_vpc.main_vpc.id
}

output "subnet_public_1_id" {
  value = aws_subnet.subnet_public_1.id
}

output "subnet_public_2_id" {
  value = aws_subnet.subnet_public_2.id
}

output "public_route_table_id" {
  value = aws_route_table.public_route_table.id
}
