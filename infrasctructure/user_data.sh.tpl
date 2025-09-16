#!/bin/bash
sudo yum update -y
sudo amazon-linux-extras install nginx1.12 -y
sudo systemctl start nginx
sudo systemctl enable nginx
# Exemplo: Adicionando variáveis dinâmicas para o banco de dados
echo "DB_USERNAME=${db_username}" >> /etc/environment
echo "DB_PASSWORD=${db_password}" >> cd/etc/environment