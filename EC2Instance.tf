provider "aws"{
  region = "ap-south-1"
}
 
resource "tls_private_key" "my_key"{
  algorithm = "RSA"
  rsa_bits = 4096
}
 
resource "aws_key_pair" "my_key"{
  key_name = "my-key"
  public_key = tls_private_key.my_key.public_key_openssh
}
 
resource "local_sensitive_file" "private_key"{
  content = tls_private_key.my_key.private_key_pem
  filename = "my-key.pem"
  file_permission = "0400"
}
 
resource "aws_security_group" "ssh_sg"{
  name = "allow-ssh"
 
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["152.57.80.193/32"]
}
 
  egress{
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
 
resource "aws_instance" "my_ec2"{
  ami = "ami-0cd977c8141478382"
  instance_type = "t3.micro"
  key_name = aws_key_pair.my_key.key_name
  vpc_security_group_ids = [aws_security_group.ssh_sg.id]
  tags = {
    Name = "MyEC2"
  }
}
 
 
 
output "public_ip"{
  value = aws_instance.my_ec2.public_ip
}