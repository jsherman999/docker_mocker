# cat > Dockerfile.ssh-host << 'EOF'
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y openssh-server sudo
RUN mkdir /var/run/sshd
RUN useradd -m -s /bin/bash testuser
RUN mkdir -p /home/testuser/.ssh
RUN echo 'testuser ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers
EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
EOF

 
#  sudo docker build -f Dockerfile.ssh-host -t mock-linux-host .

#  cat > docker-compose.yml << 'EOF'
version: '3'
services:
  host1:
    image: mock-linux-host
    container_name: mock-host1
    ports:
      - "2221:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
  
  host2:
    image: mock-linux-host
    container_name: mock-host2
    ports:
      - "2222:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
  
  host3:
    image: mock-linux-host
    container_name: mock-host3
    ports:
      - "2223:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
EOF

#  mkdir -p ssh-keys
#  ssh-keygen -t ed25519 -f ssh-keys/jump_key -N ""
#  cp ssh-keys/jump_key.pub ssh-keys/authorized_keys

#  sudo docker-compose up -d
#  sudo docker-compose up -d

