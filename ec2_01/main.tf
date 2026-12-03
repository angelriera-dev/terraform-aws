// Pair key
resource "aws_key_pair" "my_key" {
  key_name   = "id_ed25519"
  public_key = file("~/.ssh/id_ed25519.pub")
}


// VPS group
resource "aws_security_group" "web" {
  name   = "VPC_group"
  ingress {
    from_port   = 22
    to_port     = 22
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

// Ami instance 
resource "aws_instance" "first_vps" {
  ami                    = "ami-00000000000000053"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.my_key.key_name
  vpc_security_group_ids = [aws_security_group.web.id]
  tags = {
    Name = "vps"
  }
}

// OUTPUTS
output "public_ip" {
  value = aws_instance.first_vps.public_ip
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.first_vps.public_ip}"
}
