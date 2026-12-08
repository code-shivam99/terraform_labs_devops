variable "instances"{
    type = map(string)
    default = {
        dev = "t3.micro"
        prod = "t3.medium"
        qa = "t3.small"
    }
}

resource "aws_instance" "ec2" {
    for_each = var.instances
    ami = "ami-0717b6e82876e98bf"
    instance_type = each.value

    tags = {
        Name = "ec2server-${each.key}"
        Env = each.key
    }
}