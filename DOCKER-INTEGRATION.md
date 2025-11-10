# Installing Mock QAS in Your Docker Containers

This guide shows you how to add the mock QAS/VAS vastool to your existing Docker setup.

## Quick Integration

### Step 1: Update your Dockerfile

Add these lines to your existing `Dockerfile.ssh-host`:

```dockerfile
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y openssh-server sudo
RUN mkdir /var/run/sshd
RUN useradd -m -s /bin/bash testuser
RUN mkdir -p /home/testuser/.ssh
RUN echo 'testuser ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Add this line to install mock QAS
COPY mock-qas_1.0.0_all.deb /tmp/
RUN dpkg -i /tmp/mock-qas_1.0.0_all.deb && rm /tmp/mock-qas_1.0.0_all.deb

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
```

### Step 2: Rebuild your Docker image

```bash
# Make sure mock-qas_1.0.0_all.deb is in the same directory as your Dockerfile
docker build -f Dockerfile.ssh-host -t mock-linux-host .
```

### Step 3: Restart your containers

```bash
docker-compose down
docker-compose up -d
```

### Step 4: Test from your jump server

```bash
# SSH into one of your mock hosts
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost

# Test vastool commands
/opt/quest/bin/vastool info domain
# Output: example.com

/opt/quest/bin/vastool -u host/ attrs testuser employeeID
# Output: employeeID: EMP12345
```

## Testing Your Jump Server Tool

Your tool should now work seamlessly with these mock hosts. Example commands your tool might run:

```bash
# From your jump server, SSH to mock host and run vastool
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool info domain"

# Query user attributes
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool -u host/ attrs jsmith employeeID"

# Search for groups
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool -u host/ search '(sAMAccountName=Linux-Admins)'"

# Check ACLs
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool info acl"
```

## Alternative: Manual Installation (Without Rebuilding)

If you don't want to rebuild your Docker image, you can install the package after the containers are running:

```bash
# Copy package to running container
docker cp mock-qas_1.0.0_all.deb mock-host1:/tmp/

# SSH into container and install
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost
sudo dpkg -i /tmp/mock-qas_1.0.0_all.deb
```

Repeat for host2 and host3 (ports 2222, 2223).

## Customizing the Mock Data

To customize what data the mock returns (e.g., different domain name, different employee IDs):

### Option 1: Edit the installed script
```bash
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost
sudo nano /opt/quest/bin/vastool
# Edit the variables at the top of the file
```

### Option 2: Create a custom version
1. Edit `mock-vastool-script.sh` (provided in outputs)
2. Rebuild the package:
```bash
mkdir -p mock-qas-custom/DEBIAN
mkdir -p mock-qas-custom/opt/quest/bin
cp mock-vastool-script.sh mock-qas-custom/opt/quest/bin/vastool
chmod +x mock-qas-custom/opt/quest/bin/vastool

# Copy the control file and modify version
cat > mock-qas-custom/DEBIAN/control << 'EOF'
Package: mock-qas
Version: 1.0.1-custom
Section: utils
Priority: optional
Architecture: all
Maintainer: Your Name <you@example.com>
Description: Custom Mock QAS
 Custom version with your specific test data
EOF

dpkg-deb --build mock-qas-custom mock-qas-custom.deb
```

## Verifying Installation

After installation, verify vastool works in each container:

```bash
# Check if vastool exists and is executable
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "ls -la /opt/quest/bin/vastool"

# Run a simple test
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool info domain"
```

## Troubleshooting

**Problem: Command not found**
```bash
# Check if package is installed
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "dpkg -l | grep mock-qas"

# If not installed, copy and install the package
docker cp mock-qas_1.0.0_all.deb mock-host1:/tmp/
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "sudo dpkg -i /tmp/mock-qas_1.0.0_all.deb"
```

**Problem: Permission denied**
```bash
# Make sure the script is executable
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "sudo chmod +x /opt/quest/bin/vastool"
```

**Problem: Need to reinstall in container after restart**

If you're not rebuilding the Docker image, you'll need to reinstall the package each time you recreate the containers. To avoid this, always include the COPY and RUN lines in your Dockerfile.

## Complete Working Example

Here's a complete docker-compose.yml that includes everything:

```yaml
version: '3'
services:
  host1:
    build:
      context: .
      dockerfile: Dockerfile.ssh-host
    container_name: mock-host1
    ports:
      - "2221:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
  
  host2:
    build:
      context: .
      dockerfile: Dockerfile.ssh-host
    container_name: mock-host2
    ports:
      - "2222:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
  
  host3:
    build:
      context: .
      dockerfile: Dockerfile.ssh-host
    container_name: mock-host3
    ports:
      - "2223:22"
    volumes:
      - ./ssh-keys/authorized_keys:/home/testuser/.ssh/authorized_keys:ro
```

And the Dockerfile.ssh-host with mock QAS included:

```dockerfile
FROM ubuntu:22.04

# Install SSH server and sudo
RUN apt-get update && apt-get install -y openssh-server sudo
RUN mkdir /var/run/sshd

# Create test user
RUN useradd -m -s /bin/bash testuser
RUN mkdir -p /home/testuser/.ssh
RUN echo 'testuser ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Install mock QAS/VAS
COPY mock-qas_1.0.0_all.deb /tmp/
RUN dpkg -i /tmp/mock-qas_1.0.0_all.deb && rm /tmp/mock-qas_1.0.0_all.deb

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
```

Now your Docker containers will behave like real QAS-joined Linux hosts!
