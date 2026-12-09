variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

#local-exec provisioner is used to execute a command on the machine where Terraform is being run.
# It can be used to run scripts, commands, or any other executable on the local machine after a resource is created or updated.
resource "aws_instance" "example_a" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  provisioner "local-exec" {
    #command = "echo The server's IP address is ${self.private_ip}" #useful to store the private IP of the created instance in a file for later use
    command = "echo ${self.public_ip} >> ec2_ips.txt" #useful to store the public IP of the created instance in a file for later use
    #command = "echo EC2 instance created with ID: ${self.id}" #useful to store the ID of the created instance in a file for later use
  }
}






