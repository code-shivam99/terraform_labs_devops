# provider "aws" {
#   region = "ap-south-1"
# }

# #1.Generate SSH key pair locally
# resource "tls_private_key" "mykey" {
#   algorithm = "RSA"
#   rsa_bits  = 4096
# }

# #2.Upload public key to aws
# resource "aws_key_pair" "my_key" {
#   key_name   = "mykey"
#   public_key = tls_private_key.mykey.public_key_openssh
# }

# #3.Create security group(SSH + MySQL)
# resource "aws_security_group" "mysql_sg" {
#   name        = "mysql-sg"
#   description = "Allow SSH and MySQL "

#   ingress {
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#   ingress {
#     from_port   = 3306
#     to_port     = 3306
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }

# #4.create EC2 instance
# resource "aws_instance" "mysql_server" {
#   ami                    = "ami-0717b6e82876e98bf"
#   instance_type          = "t3.micro"
#   key_name               = aws_key_pair.my_key.key_name
#   vpc_security_group_ids = [aws_security_group.mysql_sg.id]

#   tags = {
#     Name = "Terraform-MySQL-Server"
#   }

#   provisioner "remote-exec" {
#     inline = [
#       "sudo apt-get update -y",
#       "sudo apt-get install -y wget lsb-release gnupg",
#       # addmysql APT repository
#       "wget https://dev.mysql.com/get/mysql-apt-config_0.8.22-1_all.deb",
#       "sudo DEBIAN_FRONTEND=noninteractive dpkg -i mysql-apt-config_0.8.22-1_all.deb",
#       "sudo apt-get update -y",

#       # install mysql server
#       "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-server",

#       #enable + start  service
#       "sudo systemctl enable mysql",
#       "sudo systemctl start mysql",

#       #create user
#       "sudo mysql -e \"CREATE USER 'admin'@'%' IDENTIFIED BY 'password123';\"",
#       "sudo mysql -e \"GRANT ALL PRIVILEGES ON *.* TO 'admin'@'%' WITH GRANT OPTION;\"",
#       "sudo mysql -e \"FLUSH PRIVILEGES;\"",
#     ]

#     connection {
#       type        = "ssh"
#       user        = "ubuntu"
#       private_key = tls_private_key.mykey.private_key_pem #generated key
#       host        = self.public_ip
#     }
#   }
# }

# #5. Output
# output "mysql_server_ip" {
#   value = aws_instance.mysql_server.public_ip
# }

# # save private key locally (so you can SSH later)
# resource "local_file" "private_key_pem" {
#   content         = tls_private_key.mykey.private_key_pem
#   filename        = "${path.module}/mykey.pem"
#   file_permission = "0600"
# }

provider "aws" {
  region = "ap-south-1"
}

# Automatically fetch latest Ubuntu 22.04 AMI in ap-south-1
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Official Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 1. Generate SSH key pair locally
resource "tls_private_key" "mykey" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 2. Upload public key to AWS
resource "aws_key_pair" "my_key" {
  key_name   = "mykey"
  public_key = tls_private_key.mykey.public_key_openssh
}

# 3. Create security group (SSH + MySQL)
resource "aws_security_group" "mysql_sg" {
  name        = "mysql-sg"
  description = "Allow SSH and MySQL"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Create EC2 instance
resource "aws_instance" "mysql_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.my_key.key_name
  vpc_security_group_ids = [aws_security_group.mysql_sg.id]

  tags = {
    Name = "Terraform-MySQL-Server"
  }

  provisioner "remote-exec" {
    inline = [
      # Wait for cloud-init to finish so apt lock error doesn't occur
      "cloud-init status --wait",

      # Update & install MySQL Server directly
      "sudo apt-get update -y",
      "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-server",

      # Enable + start service
      "sudo systemctl enable mysql",
      "sudo systemctl start mysql",

      # Create admin user
      "sudo mysql -e \"CREATE USER IF NOT EXISTS 'admin'@'%' IDENTIFIED BY 'password123';\"",
      "sudo mysql -e \"GRANT ALL PRIVILEGES ON *.* TO 'admin'@'%' WITH GRANT OPTION;\"",
      "sudo mysql -e \"FLUSH PRIVILEGES;\""
    ]

    connection {
      type        = "ssh"
      user        = "ubuntu"
      private_key = tls_private_key.mykey.private_key_pem
      host        = self.public_ip
    }
  }
}

# 5. Output
output "mysql_server_ip" {
  value = aws_instance.mysql_server.public_ip
}

# Save private key locally (so you can SSH later)
resource "local_file" "private_key_pem" {
  content         = tls_private_key.mykey.private_key_pem
  filename        = "${path.module}/mykey.pem"
  file_permission = "0600"
}
