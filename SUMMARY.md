# Mock QAS/VAS Package - Summary

## What Was Created

This package mocks the Quest Authentication Services (QAS/VAS) `vastool` command for testing environments. It allows you to test tools that interact with QAS-joined Linux servers without needing actual Active Directory integration.

## Files Provided

1. **mock-qas_1.0.0_all.deb** - Debian package for easy installation
2. **mock-vastool-script.sh** - Standalone bash script (same as what's in the package)
3. **README-mock-qas.md** - Complete documentation
4. **DOCKER-INTEGRATION.md** - Step-by-step Docker integration guide
5. **test-mock-vastool.sh** - Test suite to verify functionality

## Quick Start

### For Docker (Recommended)

1. Place `mock-qas_1.0.0_all.deb` in the same directory as your Dockerfile

2. Add to your Dockerfile.ssh-host:
```dockerfile
COPY mock-qas_1.0.0_all.deb /tmp/
RUN dpkg -i /tmp/mock-qas_1.0.0_all.deb && rm /tmp/mock-qas_1.0.0_all.deb
```

3. Rebuild and restart:
```bash
docker build -f Dockerfile.ssh-host -t mock-linux-host .
docker-compose down && docker-compose up -d
```

4. Test:
```bash
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost "/opt/quest/bin/vastool info domain"
```

## Supported Commands

Your jump server tool can now run these vastool commands on the mock hosts:

| Command | Example | Output |
|---------|---------|--------|
| info domain | `/opt/quest/bin/vastool info domain` | `example.com` |
| info acl | `/opt/quest/bin/vastool info acl` | Access control list |
| info id | `/opt/quest/bin/vastool info id` | Computer object info |
| search | `/opt/quest/bin/vastool -u host/ search "(sAMAccountName=group)"` | LDIF group data |
| attrs | `/opt/quest/bin/vastool -u host/ attrs user employeeID` | `employeeID: EMP12345` |
| status | `/opt/quest/bin/vastool status` | System status report |
| list users | `/opt/quest/bin/vastool list users` | User list |
| list groups | `/opt/quest/bin/vastool list groups` | Group list |

## Data Returned

The mock returns realistic fake data:

- **Domain**: example.com (customizable)
- **User attributes**: name, email, employeeID (random), uidNumber, etc.
- **Groups**: Domain Admins, Linux-Admins, IT-Support, unix_users, etc.
- **Group members**: John Smith, Jane Doe, Bob Wilson, Alice Johnson
- **ACLs**: Predefined allow/deny lists

## Output Format

All outputs exactly match real vastool format:

- **LDIF format** for search results (dn:, cn:, member:, etc.)
- **Key: Value** format for attributes
- **Plain text** for info commands
- **Formatted reports** for status

## Testing Your Jump Server Tool

Once installed in your Docker containers, your tool should work without modification:

```python
# Your tool's existing code will work
import paramiko

ssh = paramiko.SSHClient()
ssh.connect('localhost', port=2221, username='testuser', key_filename='ssh-keys/jump_key')

# This will now return mock data
stdin, stdout, stderr = ssh.exec_command('/opt/quest/bin/vastool info domain')
domain = stdout.read().decode().strip()  # Returns: example.com

# Get user attributes
stdin, stdout, stderr = ssh.exec_command('/opt/quest/bin/vastool -u host/ attrs jsmith employeeID')
employee_id = stdout.read().decode().strip()  # Returns: employeeID: EMP12345

# Search for groups
stdin, stdout, stderr = ssh.exec_command('/opt/quest/bin/vastool -u host/ search "(sAMAccountName=Linux-Admins)"')
group_data = stdout.read().decode()  # Returns: LDIF formatted group data
```

## Customization

To customize the mock data (e.g., different domain, different users):

1. Edit the variables in `mock-vastool-script.sh`:
   - `DOMAIN="YOURCOMPANY.COM"`
   - `DOMAIN_DN="DC=yourcompany,DC=com"`

2. Modify the user data in `cmd_attrs()` function

3. Rebuild the package:
```bash
mkdir -p custom-qas/DEBIAN custom-qas/opt/quest/bin
cp mock-vastool-script.sh custom-qas/opt/quest/bin/vastool
chmod +x custom-qas/opt/quest/bin/vastool

# Create control file (update version number)
cat > custom-qas/DEBIAN/control << 'EOF'
Package: mock-qas
Version: 1.0.1
Section: utils
Priority: optional
Architecture: all
Maintainer: You <you@example.com>
Description: Custom Mock QAS
EOF

dpkg-deb --build custom-qas custom-qas.deb
```

## Verification

Run the test suite to verify everything works:

```bash
# Copy test script to container
docker cp test-mock-vastool.sh mock-host1:/tmp/

# SSH in and run tests
ssh -i ssh-keys/jump_key -p 2221 testuser@localhost
chmod +x /tmp/test-mock-vastool.sh
/tmp/test-mock-vastool.sh
```

Expected output: "All tests passed!"

## Architecture

```
┌─────────────────────┐
│   Jump Server       │
│   (Your Tool)       │
└──────────┬──────────┘
           │ SSH
           │
    ┌──────┴───────────────────────────┐
    │                                  │
    ▼                                  ▼
┌─────────────────┐           ┌─────────────────┐
│ Docker Container│           │ Docker Container│
│   mock-host1    │           │   mock-host2    │
│   :2221         │           │   :2222         │
│                 │           │                 │
│ /opt/quest/bin/ │           │ /opt/quest/bin/ │
│   └─ vastool    │           │   └─ vastool    │
│     (mock)      │           │     (mock)      │
└─────────────────┘           └─────────────────┘
```

## How It Works

1. Your jump server tool SSHs into mock containers (just like real servers)
2. It runs vastool commands (e.g., `/opt/quest/bin/vastool info domain`)
3. The mock script returns realistic fake data in the exact format real vastool uses
4. Your tool processes the data normally - it can't tell it's fake!

## Limitations

- No actual LDAP queries to Active Directory
- No Kerberos authentication (flags like `-u`, `-w`, `-k` are accepted but ignored)
- Returns static/generated data (employeeID is random each time)
- Subset of vastool commands (most common ones)

These limitations are intentional for a test environment - they make the mock simple and fast.

## Production Note

⚠️ **This is for testing only.** Do not use in production environments. For production, use real QAS/VAS from One Identity.

## Support

For issues or questions:
1. Check README-mock-qas.md for detailed documentation
2. Check DOCKER-INTEGRATION.md for Docker setup help
3. Run test-mock-vastool.sh to diagnose problems
4. Verify `/opt/quest/bin/vastool` exists and is executable

## License

This is a testing mock. Use freely in development/test environments.
