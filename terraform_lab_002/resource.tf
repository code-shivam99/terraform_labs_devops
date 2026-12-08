data "aws_ami" "amazone-linux-3" {
  most_recent = true


  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  owners = ["137112412989"] #amazone

}




data "aws_ami" "amazone-linux-3" {
  most_recent = true


  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  owners = ["137112412989"] #amazone

}


resource "aws_instance" "myfirstvm" {
  ami           = data.aws_ami.amazone-linux-3.id
  instance_type = var.instance_type
  count         = var.instance_count
}

resource "aws_s3_bucket" "myfirstbucket" {
  bucket = var.bucket_name

}


resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
}
