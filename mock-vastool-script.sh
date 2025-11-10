#!/bin/bash
#
# Mock vastool - Simulates Quest/VAS vastool command for testing
# This script mimics the behavior of /opt/quest/bin/vastool
#

# Fake domain information
DOMAIN="EXAMPLE.COM"
DOMAIN_DN="DC=example,DC=com"
DOMAIN_LOWER="example.com"
FOREST_ROOT="example.com"

# Parse command line arguments
parse_args() {
    USER_FLAG=""
    DEBUG_LEVEL=0
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -u)
                USER_FLAG="$2"
                shift 2
                ;;
            -d*)
                if [[ $1 == "-d" ]]; then
                    DEBUG_LEVEL="$2"
                    shift 2
                else
                    DEBUG_LEVEL="${1#-d}"
                    shift
                fi
                ;;
            *)
                COMMAND="$1"
                shift
                break
                ;;
        esac
    done
    
    # Remaining args are command-specific
    ARGS=("$@")
}

# Mock: vastool info domain
cmd_info_domain() {
    echo "$DOMAIN_LOWER"
    return 0
}

# Mock: vastool info acl
cmd_info_acl() {
    cat << 'EOF'
Access Control List for this computer:

Allowed Users and Groups:
  EXAMPLE\Domain Admins
  EXAMPLE\Linux-Admins
  EXAMPLE\IT-Support
  EXAMPLE\unix_users

Denied Users and Groups:
  (none)

Default Action: Deny
EOF
    return 0
}

# Mock: vastool info id
cmd_info_id() {
    cat << EOF
Name: $(hostname -s)
Domain: $DOMAIN_LOWER
Site: Default-First-Site-Name
Forest: $FOREST_ROOT
Computer DN: CN=$(hostname -s),CN=Computers,$DOMAIN_DN
EOF
    return 0
}

# Mock: vastool search
cmd_search() {
    local search_filter="${ARGS[0]}"
    
    # Extract group name from search filter if present
    # Handles formats like: (sAMAccountName=groupname) or (sAMAccountName={group})
    local pattern='sAMAccountName=([^)]+)'
    if [[ $search_filter =~ $pattern ]]; then
        local group_name="${BASH_REMATCH[1]}"
        # Remove curly braces if present
        group_name="${group_name//\{/}"
        group_name="${group_name//\}/}"
        
        # Return mock group member data
        cat << EOF
dn: CN=$group_name,OU=Groups,$DOMAIN_DN
distinguishedName: CN=$group_name,OU=Groups,$DOMAIN_DN
sAMAccountName: $group_name
objectClass: top
objectClass: group
cn: $group_name
member: CN=John Smith,OU=Users,$DOMAIN_DN
member: CN=Jane Doe,OU=Users,$DOMAIN_DN
member: CN=Bob Wilson,OU=Users,$DOMAIN_DN
member: CN=Alice Johnson,OU=Users,$DOMAIN_DN
memberOf: CN=Domain Users,CN=Users,$DOMAIN_DN
whenCreated: 20230115120000.0Z
whenChanged: 20240301153000.0Z
EOF
        return 0
    fi
    
    # Generic search results
    cat << EOF
dn: CN=mock-object,$DOMAIN_DN
objectClass: top
cn: mock-object
EOF
    return 0
}

# Mock: vastool attrs {username} {attributes...}
cmd_attrs() {
    local username="${ARGS[0]}"
    local requested_attrs=("${ARGS[@]:1}")  # Get all args after the first one
    
    # If no specific attributes requested, return common ones
    if [[ ${#requested_attrs[@]} -eq 0 ]]; then
        requested_attrs=("name" "sAMAccountName" "distinguishedName" "mail" "employeeID")
    fi
    
    # Mock user data
    declare -A user_data=(
        ["name"]="$username"
        ["sAMAccountName"]="$username"
        ["distinguishedName"]="CN=$username,OU=Users,$DOMAIN_DN"
        ["mail"]="${username}@${DOMAIN_LOWER}"
        ["employeeID"]="EMP$(printf '%05d' $((RANDOM % 99999)))"
        ["uidNumber"]="$((10000 + RANDOM % 50000))"
        ["gidNumber"]="$((10000 + RANDOM % 10000))"
        ["gecos"]="$username User"
        ["unixHomeDirectory"]="/home/$username"
        ["loginShell"]="/bin/bash"
        ["displayName"]="$username User"
        ["givenName"]="$username"
        ["sn"]="User"
        ["telephoneNumber"]="+1-555-$(printf '%04d' $((RANDOM % 10000)))"
        ["title"]="System Administrator"
        ["department"]="IT Operations"
        ["company"]="Example Corp"
        ["manager"]="CN=Manager User,OU=Users,$DOMAIN_DN"
    )
    
    # Output requested attributes
    for attr in "${requested_attrs[@]}"; do
        if [[ -n "${user_data[$attr]}" ]]; then
            echo "$attr: ${user_data[$attr]}"
        fi
    done
    
    return 0
}

# Mock: vastool status
cmd_status() {
    cat << EOF
Host: <$(hostname -s), Linux x86_64>
Date: <$(date)>
QAS: <5.0.7.12345>
Domain: <$DOMAIN_LOWER>
Result: <No tests failed> (2 seconds)
EOF
    return 0
}

# Mock: vastool list users
cmd_list_users() {
    cat << EOF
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
EOF
    return 0
}

# Mock: vastool list groups
cmd_list_groups() {
    cat << EOF
Domain Admins
Domain Users
Linux-Admins
IT-Support
unix_users
Developers
Operations
Security
EOF
    return 0
}

# Main command router
main() {
    parse_args "$@"
    
    case "$COMMAND" in
        info)
            case "${ARGS[0]}" in
                domain)
                    cmd_info_domain
                    ;;
                acl)
                    cmd_info_acl
                    ;;
                id)
                    cmd_info_id
                    ;;
                *)
                    echo "ERROR: Unknown info command: ${ARGS[0]}" >&2
                    return 1
                    ;;
            esac
            ;;
        search)
            cmd_search
            ;;
        attrs)
            # Remove first element (username is in ARGS[0])
            cmd_attrs
            ;;
        status)
            cmd_status
            ;;
        list)
            case "${ARGS[0]}" in
                users)
                    cmd_list_users
                    ;;
                groups)
                    cmd_list_groups
                    ;;
                *)
                    echo "ERROR: Unknown list command: ${ARGS[0]}" >&2
                    return 1
                    ;;
            esac
            ;;
        *)
            echo "ERROR: Unknown vastool command: $COMMAND" >&2
            echo "Mock vastool supports: info, search, attrs, status, list" >&2
            return 1
            ;;
    esac
}

main "$@"
