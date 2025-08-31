terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
    # region = "eu-central-1"
}

variable vpc_cidr_block {}
variable subnet_cidr_block {} 
variable avail_zone {}
variable env_prefix {}
variable my_ip {}
variable instance_type {}
variable public_key_location {}
variable private_key_location {}

resource "aws_vpc" "myapp-vpc" {
    cidr_block = var.vpc_cidr_block
    tags = {
        Name: "${var.env_prefix}-vpc"
    }
}

resource "aws_subnet" "myapp-subnet-1" {
    vpc_id     = aws_vpc.myapp-vpc.id
    cidr_block = var.subnet_cidr_block
    availability_zone = var.avail_zone
    tags = {
        Name: "${var.env_prefix}-subnet-1"
    }
}

resource "aws_internet_gateway" "myapp-igw" {
    vpc_id     = aws_vpc.myapp-vpc.id
    tags = {
        Name: "${var.env_prefix}-igw"
    }
}

data "aws_vpc" "vpc-rtb" {               # To look up for a VPC that has [ tag Name = <value of aws_vpc.myapp-vpc.tags.Name> ] which is "${var.env_prefix}-vpc"
    tags = {
        Name: aws_vpc.myapp-vpc.tags.Name
    }
}

/*output "vpc_rtb" {
    value = data.aws_vpc.vpc-rtb.main_route_table_id
}
*/

resource "aws_default_route_table" "main-rtb" {
    default_route_table_id = data.aws_vpc.vpc-rtb.main_route_table_id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.myapp-igw.id
    }
    tags = {
        Name: "${var.env_prefix}-main-rtb"
    }
}

resource "aws_default_security_group" "default-sg" {
    vpc_id = aws_vpc.myapp-vpc.id
    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [var.my_ip]
    }
    ingress {
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        from_port = 0
        to_port = 0
        protocol = -1
        cidr_blocks = ["0.0.0.0/0"]
        prefix_list_ids = []
    }
    tags = {
        Name: "${var.env_prefix}-default-sg"
    }
}

/* or we could use  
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

data "aws_ami" "latest-linux-image" {
    most_recent = true
    owners = ["amazon"]
    filter {
        name = "name"
        # values = ["amzn2-ami-kernel-5.10-hvm-*-x86_64-gp2"]
        values = ["al2023-ami-*-kernel-6.1-x86_64"]
    }
}

output "aws_ami_id" {
    value = data.aws_ami.latest-linux-image.id
}

output "ec2_public_ip" {
    value = aws_instance.myapp-server.public_ip
}

output "vpc_id" {
    value = aws_vpc.myapp-vpc.id
}

resource "aws_key_pair" "ssh-key" {
    key_name = "server-key"
    public_key = file(var.public_key_location)
}

resource "aws_instance" "myapp-server" {

    connection {
        type = "ssh"
        host = self.public_ip
        user = "ec2-user"
        private_key = file(var.private_key_location)
    }

    provisioner "file" {
        source = "entry-script.sh"
        destination = "/home/ec2-user/entry-script-on-ec2.sh"
    }


    provisioner "remote-exec" {
        inline = [
            "chmod +x entry-script-on-ec2.sh",
            "export ENV=dev",
            "mkdir newdir",
            "./entry-script-on-ec2.sh"
            ]
    }

    # provisioner "remote-exec" {
    #     script = "entry-script-on-ec2.sh"
    # }

#   provisioner "remote-exec" {
#        scripts = [
#            "./entry-script.sh",
#            "mkdir new"
#        ]
#    }

    provisioner "local-exec" {
        command = "echo ${self.public_ip} > output.txt"
    }

    ami = data.aws_ami.latest-linux-image.id
    instance_type = var.instance_type
    subnet_id = aws_subnet.myapp-subnet-1.id
    vpc_security_group_ids = [aws_default_security_group.default-sg.id]
    availability_zone = var.avail_zone
    associate_public_ip_address = true
    key_name = aws_key_pair.ssh-key.key_name
    # user_data = file("entry-script.sh")
    tags = {
        Name = "${var.env_prefix}-server"
    }
}







