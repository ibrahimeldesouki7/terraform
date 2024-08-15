/*output "aws_ami_id" {
    value = data.aws_ami.latest-linux-image.id
}
*/
output "ec2_public_ip" {
    value = module.myapp-server.instance.public_ip
}

output "vpc_id" {
    value = aws_vpc.myapp-vpc.id
}