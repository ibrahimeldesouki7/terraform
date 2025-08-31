<<<<<<< HEAD
=======
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
>>>>>>> 557cfa2 (initial commit)
provider "aws" {
}

variable avail_zone {}

<<<<<<< HEAD
variable "cidr_blocks" {
    description = "cidr blocks for vpc and subnets"
    type = list(object({
        cidr_block = string
        name = string
    }))
}

resource "aws_vpc" "development-vpc" {
    cidr_block = var.cidr_blocks[0].cidr_block
    tags = {
        Name: var.cidr_blocks[0].name
    }
}

resource "aws_subnet" "dev-subnet-1" {
    vpc_id     = aws_vpc.development-vpc.id
    cidr_block = var.cidr_blocks[1].cidr_block
    availability_zone = var.avail_zone
    tags = {
        Name: var.cidr_blocks[1].name
    }
}

  # or we could use  
  # cidr_block        = cidrsubnet(data.aws_vpc.existing-vpc.cidr_block, 4, 1)
  # cidrsubnet: This is a (Terraform function) used to calculate a subnet address within a larger CIDR block.
  # 4: This argument specifies the number of bits to be used for the subnet mask. A value of 4 translates to a /28 subnet mask, leaving 14 addressable hosts within the subnet (2^14 - 2)
  # 1: This argument defines the offset within the VPC's CIDR block for creating the subnet. A value of 1 indicates the first available subnet address within the larger CIDR block.

output "dev-vpc-id" {
    value = aws_vpc.development-vpc.id
}

output "dev-subnet-id" {
    value = aws_subnet.dev-subnet-1.id
}

=======
# variable "environment" {
#   description = "deployment environment"
# }

variable "cidr_blocks" {
  description = "cidr blocks for vpc and subnets"
  # type = list(string)
  type = list(object({
    cidr_block = string
    name = string
  }))
}

# variable "vpc_cidr_block" {
#   description = "vpc cidr block"
# }

# variable "subnet_cidr_block" {
#   description = "subnet cidr block"
#   default = "10.0.10.0/24"
# }

# Create a VPC
resource "aws_vpc" "development-vpc" {
  # cidr_block = var.vpc_cidr_block
  cidr_block = var.cidr_blocks[0].cidr_block
  
  tags = {
    # Name = "var.environment"
    Name = var.cidr_blocks[0].name
  }
}

resource "aws_subnet" "dev-subnet-1" {
  vpc_id     = aws_vpc.development-vpc.id
  # cidr_block = var.subnet_cidr_block
  cidr_block =  var.cidr_blocks[1].cidr_block
  availability_zone = var.avail_zone

  tags = {
    # Name = "subnet-1-dev"
    Name = var.cidr_blocks[1].name
  }
}

output "dev-vpc-id" {
  value = aws_vpc.development-vpc.id
}

output "dev-subnet-id" {
  value = aws_subnet.dev-subnet-1.id
}
>>>>>>> 557cfa2 (initial commit)
