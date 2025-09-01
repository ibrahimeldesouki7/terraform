#!/bin/bash

# mkdir -p /home/ec2-user/.ssh
# chmod 700 /home/ec2-user/.ssh
# ssh_key="ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDYXWOnB/iCUcF5gXEryqWRIz/rqUtLOt98+lMiR8LFDWQnBojcL+YYICvDNsqPvk4ydb585cmKNQiRz73+nhQsyKGAF524Wcea+STXxDb0bZqC/wFhFeq0mS3nIfhzClbaxZEB10CEKX9Ul1Q3cCQLufYa/0xGv80watJdmcKFmh9iiTjbg/gb/FsxGR6PMWFoDhOMPY6u7c3csZqPUkxOrMv3bOEnmutUUjBs1445gwP205ApgyQ4xpo8RyVvCceHtE4cqXo0wgJcsCFqZkxo+KRhy0deudjV0lwB6QMN+l/IGBDztsJ/jymdEhlk+BGPO9ln9RF02XAYG/JVK4vEucX08vjFmyK2dz2vKjaPXlEbJFpUTa2NLDUFRtj60gKqpC2jmC98YBRMzMBzZ+1uQgb3kQsjD2ROn7lGTgArcv4X9HqxMKa1C+ng8q17RvWOfvMVx+61G1TlHliqEindB8yV8gFAq1uGZ3vUZZuDfgP1oKlT+fn4/XKfOktjor0= totti@totti-vm"
# # Append the SSH key to authorized_keys on the remote server
# echo "$ssh_key" >> /home/ec2-user/.ssh/authorized_keys
# chmod 600 /home/ec2-user/.ssh/authorized_keys
# chown ec2-user:ec2-user /home/ec2-user/.ssh/authorized_keys


# install docker
sudo yum update -y && sudo yum install -y docker
sudo systemctl start docker 
sudo usermod -aG docker ec2-user
docker run -p 8080:80 nginx

# # install docker-compose 
# sudo curl -L "https://github.com/docker/compose/releases/download/1.27.4/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
# sudo chmod +x /usr/local/bin/docker-compose
