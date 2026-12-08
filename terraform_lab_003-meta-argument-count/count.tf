# variable "instance_count" {
#   description = "Number of instances to create"
#   type        = number
#   default     = 3
# }


# resource "aws_instance" "ec2" {
#   count         = var.instance_count
#   ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI (HVM), SSD Volume Type
#   instance_type = "t2.micro"
#   tags = {
#     Name = "ec2-${count.index}"
#   }
# }
#}

# if you want to creating multiple identical instances, shall we use the name
resource "aws_instance" "ec2" {
  count         = 2
  ami           = "ami-0717b6e82876e98bf" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type = "t3.micro"

    tags = {
     Name = "ec2server-${count.index}"
    }
  }
