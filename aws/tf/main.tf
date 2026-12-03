


resource "aws_instance" "web" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"
  tags = { Name = "web" }
}


resource "aws_key_pair" "mi_clave" {
  key_name   = "mi-primera-clave"
  public_key = file("~/.ssh/id_ed25519.pub")
}

resource "aws_security_group" "web" {
  name   = "alpine-docker-sg"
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

resource "aws_instance" "alpine" {
  ami                    = "ami-00000000000000053"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.mi_clave.key_name
  vpc_security_group_ids = [aws_security_group.web.id]
  tags = {
    Name = "alpine-docker"
  }
}

output "public_ip" {
  value = aws_instance.alpine.public_ip
}

output "ssh_command" {
  value = "ssh -i ../id_ed25519 ec2-user@${aws_instance.alpine.public_ip}"
}
