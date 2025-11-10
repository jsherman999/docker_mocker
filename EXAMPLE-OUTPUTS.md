# Example Outputs from Mock vastool

This document shows the exact output your jump server tool will receive from each vastool command in the mock environment.

## 1. `/opt/quest/bin/vastool info domain`

**Command:**
```bash
/opt/quest/bin/vastool info domain
```

**Output:**
```
example.com
```

**Exit Code:** 0

---

## 2. `/opt/quest/bin/vastool info acl`

**Command:**
```bash
/opt/quest/bin/vastool info acl
```

**Output:**
```
Access Control List for this computer:

Allowed Users and Groups:
  EXAMPLE\Domain Admins
  EXAMPLE\Linux-Admins
  EXAMPLE\IT-Support
  EXAMPLE\unix_users

Denied Users and Groups:
  (none)

Default Action: Deny
```

**Exit Code:** 0

---

## 3. `/opt/quest/bin/vastool -u host/ search "(sAMAccountName=Linux-Admins)"`

**Command:**
```bash
/opt/quest/bin/vastool -u host/ search "(sAMAccountName=Linux-Admins)"
```

**Output:**
```
dn: CN=Linux-Admins,OU=Groups,DC=example,DC=com
distinguishedName: CN=Linux-Admins,OU=Groups,DC=example,DC=com
sAMAccountName: Linux-Admins
objectClass: top
objectClass: group
cn: Linux-Admins
member: CN=John Smith,OU=Users,DC=example,DC=com
member: CN=Jane Doe,OU=Users,DC=example,DC=com
member: CN=Bob Wilson,OU=Users,DC=example,DC=com
member: CN=Alice Johnson,OU=Users,DC=example,DC=com
memberOf: CN=Domain Users,CN=Users,DC=example,DC=com
whenCreated: 20230115120000.0Z
whenChanged: 20240301153000.0Z
```

**Exit Code:** 0

**Notes:** 
- Output is in LDIF format (LDAP Data Interchange Format)
- Group name from the search filter is reflected in all fields
- Member list is consistent across all groups

---

## 4. `/opt/quest/bin/vastool -u host/ attrs jsmith employeeID`

**Command:**
```bash
/opt/quest/bin/vastool -u host/ attrs jsmith employeeID
```

**Output:**
```
employeeID: EMP04214
```

**Exit Code:** 0

**Notes:**
- The employeeID is randomly generated (EMP followed by 5 digits)
- It will be different each time you run the command
- Format: `attribute: value`

---

## 5. `/opt/quest/bin/vastool -u host/ attrs testuser`

**Command (no specific attributes):**
```bash
/opt/quest/bin/vastool -u host/ attrs testuser
```

**Output (default attributes):**
```
name: testuser
sAMAccountName: testuser
distinguishedName: CN=testuser,OU=Users,DC=example,DC=com
mail: testuser@example.com
employeeID: EMP07993
```

**Exit Code:** 0

**Notes:**
- When no attributes are specified, returns a default set
- All attributes use the username provided

---

## 6. `/opt/quest/bin/vastool -u host/ attrs alice mail employeeID department title`

**Command (multiple specific attributes):**
```bash
/opt/quest/bin/vastool -u host/ attrs alice mail employeeID department title
```

**Output:**
```
mail: alice@example.com
employeeID: EMP22196
department: IT Operations
title: System Administrator
```

**Exit Code:** 0

**Notes:**
- Returns only the requested attributes
- Order matches the order requested
- Any unrecognized attribute names are silently skipped

---

## 7. `/opt/quest/bin/vastool status`

**Command:**
```bash
/opt/quest/bin/vastool status
```

**Output:**
```
Host: <mock-host1, Linux x86_64>
Date: <Sun Nov 09 14:23:45 UTC 2025>
QAS: <5.0.7.12345>
Domain: <example.com>
Result: <No tests failed> (2 seconds)
```

**Exit Code:** 0

**Notes:**
- Hostname comes from the actual system's hostname
- Date reflects current date/time when command is run
- Always reports success

---

## 8. `/opt/quest/bin/vastool info id`

**Command:**
```bash
/opt/quest/bin/vastool info id
```

**Output:**
```
Name: mock-host1
Domain: example.com
Site: Default-First-Site-Name
Forest: example.com
Computer DN: CN=mock-host1,CN=Computers,DC=example,DC=com
```

**Exit Code:** 0

**Notes:**
- Name reflects the actual hostname
- Shows Active Directory site information
- Computer DN shows where the computer object would be in AD

---

## 9. `/opt/quest/bin/vastool list users`

**Command:**
```bash
/opt/quest/bin/vastool list users
```

**Output:**
```
alice
bob
charlie
dave
emma
frank
grace
henry
isabel
jack
```

**Exit Code:** 0

**Notes:**
- One username per line
- Fixed list of mock users
- Can be customized by editing the script

---

## 10. `/opt/quest/bin/vastool list groups`

**Command:**
```bash
/opt/quest/bin/vastool list groups
```

**Output:**
```
Domain Admins
Domain Users
Linux-Admins
IT-Support
unix_users
Developers
Operations
Security
```

**Exit Code:** 0

**Notes:**
- One group name per line
- Fixed list of mock groups
- Includes typical AD security groups

---

## Parsing Tips for Your Tool

### For `info domain`:
```python
domain = stdout.read().decode().strip()
# Result: "example.com"
```

### For `attrs` with single attribute:
```python
output = stdout.read().decode().strip()
# "employeeID: EMP04214"
attr, value = output.split(": ", 1)
# attr = "employeeID", value = "EMP04214"
```

### For `attrs` with multiple attributes:
```python
output = stdout.read().decode().strip()
attrs_dict = {}
for line in output.split('\n'):
    if ': ' in line:
        key, value = line.split(': ', 1)
        attrs_dict[key] = value
# Result: {'mail': 'alice@example.com', 'employeeID': 'EMP22196', ...}
```

### For `search` (LDIF parsing):
```python
import re
output = stdout.read().decode()
members = re.findall(r'member: (.+)', output)
# Result: ['CN=John Smith,OU=Users,DC=example,DC=com', ...]

sam_account = re.search(r'sAMAccountName: (.+)', output).group(1)
# Result: 'Linux-Admins'
```

### For `list` commands:
```python
output = stdout.read().decode().strip()
items = output.split('\n')
# Result: ['alice', 'bob', 'charlie', ...]
```

---

## Error Cases

### Unknown command:
```bash
/opt/quest/bin/vastool unknown-command
```
**Output to stderr:**
```
ERROR: Unknown vastool command: unknown-command
Mock vastool supports: info, search, attrs, status, list
```
**Exit Code:** 1

### Unknown info subcommand:
```bash
/opt/quest/bin/vastool info unknown
```
**Output to stderr:**
```
ERROR: Unknown info command: unknown
```
**Exit Code:** 1

---

## Testing Your Parser

Run these commands to verify your tool can parse the output correctly:

```bash
# Test 1: Parse domain
domain=$(/opt/quest/bin/vastool info domain)
echo "Parsed domain: $domain"

# Test 2: Parse single attribute
employee_id=$(/opt/quest/bin/vastool -u host/ attrs jsmith employeeID | cut -d: -f2 | xargs)
echo "Parsed employeeID: $employee_id"

# Test 3: Parse group members
/opt/quest/bin/vastool -u host/ search "(sAMAccountName=Linux-Admins)" | grep "^member:" | cut -d: -f2
```
