provider "aws" {
    region = "eu-west-3"
}

resource "aws_vpc" "myapp-vpc" {
    cidr_block = var.vpc_cidr_block
    tags = {
        Name: "${var.env_prefix}-vpc"
    }
}

module "myapp-subnet" {
    source = "./modules/subnet"
    subnet_cidr_block = var.subnet_cidr_block
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    vpc_id = aws_vpc.myapp-vpc.id
    default_route_table_id = aws_vpc.myapp-vpc.default_route_table_id
}

module "myapp-server" {
    source = "./modules/webserver"
    vpc_id = aws_vpc.myapp-vpc.id
    my_ip = var.my_ip
    env_prefix = var.env_prefix
    image_name = var.image_name
    public_key_location = var.public_key_location
    instance_type = var.instance_type
    avail_zone = var.avail_zone
    subnet_id = module.myapp-subnet.subnet.id
}

data "aws_vpc" "vpc-rtb" {
    tags = {
        Name: aws_vpc.myapp-vpc.tags.Name
    }
}

/*output "vpc_rtb" {
    value = data.aws_vpc.vpc-rtb.main_route_table_id
}

or we could use  
cidr_block        = cidrsubnet(data.aws_vpc.existing-vpc.cidr_block, 4, 1)
cidrsubnet: This is a (Terraform function) used to calculate a subnet address within a larger CIDR block.
4: This argument specifies the number of bits to be used for the subnet mask. A value of 4 translates to a /28 subnet mask, leaving 14 addressable hosts within the subnet (2^14 - 2)
1: This argument defines the offset within the VPC's CIDR block for creating the subnet. A value of 1 indicates the first available subnet address within the larger CIDR block.

output "dev-vpc-id" {
    value = aws_vpc.myapp-vpc.id
}

output "dev-subnet-id" {
    value = aws_subnet.myapp-subnet-1.id
}
*/
