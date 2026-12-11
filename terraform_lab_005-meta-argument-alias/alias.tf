provider "aws" {
  default = true
  alias  = "ap"
  region = "ap-south-1"
}

provider "aws" {
  alias  = "us"
  region = "us-east-1"
}

resource "aws_instance" "ec2_india" {
  ami           = "ami-0717b6e82876e98bf"
  instance_type = "t3.micro"

  tags = {
    Name = "india-instance"
  }
}


resource "aws_instance" "ec2_us" {

  provider = aws.us
  ami      = "ami-03131b864b200af53"

  instance_type = "t3.micro"

  tags = {
    Name = "us-instance"
  }
}