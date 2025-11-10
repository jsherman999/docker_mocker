# Mock QAS/VAS Package

This package provides a mock implementation of Quest Authentication Services (QAS/VAS) `vastool` command for testing purposes.

## What This Mocks

This mock simulates the `vastool` command that is normally installed at `/opt/quest/bin/vastool` when QAS/VAS is installed on a Linux system. QAS/VAS joins Linux systems to Active Directory domains, and vastool is the command-line utility to query AD information.

## Installation

### Method 1: Install the .deb package (Ubuntu/Debian)

```bash
# Copy the package to your container or system
sudo dpkg -i mock-qas_1.0.0_all.deb

# Verify installation
/opt/quest/bin/vastool info domain
```

### Method 2: Install via Docker volume mount

Add this to your Dockerfile:

```dockerfile
# Copy the .deb package into the container
COPY mock-qas_1.0.0_all.deb /tmp/
RUN dpkg -i /tmp/mock-qas_1.0.0_all.deb && rm /tmp/mock-qas_1.0.0_all.deb
```

Or in your docker-compose.yml, add a volume mount and run command:

```yaml
services:
  host1:
    image: mock-linux-host
    volumes:
      - ./mock-qas_1.0.0_all.deb:/tmp/mock-qas.deb
    command: >
      bash -c "dpkg -i /tmp/mock-qas.deb && /usr/sbin/sshd -D"
```

### Method 3: Manual installation (any Linux)

```bash
# Extract and copy manually
mkdir -p /opt/quest/bin
cp mock-vastool /opt/quest/bin/vastool
chmod +x /opt/quest/bin/vastool
```

## Supported Commands

The mock vastool supports the following commands that your jump server tool uses:

### 1. Check domain membership
```bash
/opt/quest/bin/vastool info domain
# Output: example.com
```

### 2. Check access control lists
```bash
/opt/quest/bin/vastool info acl
# Returns list of allowed/denied users and groups
```

### 3. Search for AD objects (e.g., groups)
```bash
/opt/quest/bin/vastool -u host/ search "(sAMAccountName=mygroup)"
# Returns LDIF-formatted group information with members
```

### 4. Get user attributes
```bash
/opt/quest/bin/vastool -u host/ attrs username employeeID
# Returns: employeeID: EMP12345

/opt/quest/bin/vastool -u host/ attrs jsmith
# Returns multiple attributes like name, mail, employeeID, etc.
```

### 5. Check system status
```bash
/opt/quest/bin/vastool status
# Returns system information, QAS version, domain status
```

### 6. List users/groups
```bash
/opt/quest/bin/vastool list users
/opt/quest/bin/vastool list groups
```

## Output Format

All outputs match the exact format of real vastool commands:

- **info domain**: Single line with domain name
- **info acl**: Multi-line formatted access control list
- **search**: LDIF format (DN, attributes, values)
- **attrs**: Key-value pairs (attribute: value)
- **status**: Formatted status report

## Customizing Mock Data

To customize the fake data returned by the mock:

1. Edit `/opt/quest/bin/vastool` (after installation)
2. Modify the variables at the top:
   - `DOMAIN` - Your fake domain name
   - `DOMAIN_DN` - LDAP distinguished name format
3. Modify the functions:
   - `cmd_attrs()` - Change user attribute data
   - `cmd_search()` - Change group membership data
   - `cmd_info_acl()` - Change access control lists

## Integration with Docker Containers

### Update your Dockerfile:

```dockerfile
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y openssh-server sudo
RUN mkdir /var/run/sshd
RUN useradd -m -s /bin/bash testuser
RUN mkdir -p /home/testuser/.ssh
RUN echo 'testuser ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Install mock QAS
COPY mock-qas_1.0.0_all.deb /tmp/
RUN dpkg -i /tmp/mock-qas_1.0.0_all.deb && rm /tmp/mock-qas_1.0.0_all.deb

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
```

### Test from jump server:

```bash
# SSH into container
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost

# Run vastool commands
/opt/quest/bin/vastool info domain
/opt/quest/bin/vastool -u host/ attrs testuser employeeID
```

## Exit Codes

The mock vastool follows standard Unix exit codes:
- `0` - Success
- `1` - Generic error (unknown command, etc.)

## Limitations

This mock:
- Does NOT perform actual LDAP queries
- Does NOT require Kerberos authentication
- Returns static/generated fake data
- Ignores authentication flags (-u, -w, -k) but accepts them for compatibility
- Supports a subset of vastool commands (the most commonly used ones)

## Troubleshooting

**Command not found:**
```bash
# Check if installed
ls -la /opt/quest/bin/vastool

# Check if executable
chmod +x /opt/quest/bin/vastool
```

**Permission denied:**
```bash
# Run with sudo or as root
sudo /opt/quest/bin/vastool info domain
```

## Rebuilding the Package

To rebuild from source:

```bash
# Package structure
mock-qas-package/
├── DEBIAN/
│   └── control
└── opt/
    └── quest/
        └── bin/
            └── vastool

# Build
dpkg-deb --build mock-qas-package mock-qas_1.0.0_all.deb
```

## License

This is a testing mock and should only be used in development/test environments.
