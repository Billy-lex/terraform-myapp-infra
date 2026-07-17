#! /bin/bash
sudo yum update -y && sudo yum install -y docker
sudo systemctl enable docker --now
sudo usermod -aG docker ec2-user
docker run -d -p 8080:80 --name myapp-container nginx