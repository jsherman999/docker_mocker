#!/bin/bash
#
# Test script for mock-qas vastool
# Run this to verify all vastool commands work correctly
#

VASTOOL="/opt/quest/bin/vastool"
PASSED=0
FAILED=0

echo "======================================"
echo "Mock QAS/VAS vastool Test Suite"
echo "======================================"
echo ""

# Color codes for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

test_command() {
    local test_name="$1"
    local command="$2"
    local expected_pattern="$3"
    
    echo -n "Testing: $test_name ... "
    
    output=$($command 2>&1)
    exit_code=$?
    
    if [[ $exit_code -eq 0 ]] && [[ $output =~ $expected_pattern ]]; then
        echo -e "${GREEN}PASS${NC}"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL${NC}"
        echo "  Command: $command"
        echo "  Exit code: $exit_code"
        echo "  Output: $output"
        echo "  Expected pattern: $expected_pattern"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# Test 1: info domain
test_command "info domain" \
    "$VASTOOL info domain" \
    "example.com"

# Test 2: info acl
test_command "info acl" \
    "$VASTOOL info acl" \
    "Access Control List"

# Test 3: info id
test_command "info id" \
    "$VASTOOL info id" \
    "Domain:"

# Test 4: status
test_command "status" \
    "$VASTOOL status" \
    "QAS:"

# Test 5: search with group filter
test_command "search (sAMAccountName)" \
    "$VASTOOL -u host/ search '(sAMAccountName=TestGroup)'" \
    "dn: CN=TestGroup"

# Test 6: attrs with single attribute
test_command "attrs with employeeID" \
    "$VASTOOL -u host/ attrs testuser employeeID" \
    "employeeID: EMP"

# Test 7: attrs with multiple attributes
test_command "attrs with multiple attributes" \
    "$VASTOOL -u host/ attrs jsmith mail employeeID title" \
    "mail:"

# Test 8: attrs without specifying attributes (default set)
test_command "attrs with default attributes" \
    "$VASTOOL -u host/ attrs alice" \
    "sAMAccountName:"

# Test 9: list users
test_command "list users" \
    "$VASTOOL list users" \
    "alice"

# Test 10: list groups
test_command "list groups" \
    "$VASTOOL list groups" \
    "Domain Admins"

# Test 11: -u flag is accepted (authentication simulation)
test_command "accepts -u flag" \
    "$VASTOOL -u administrator info domain" \
    "example.com"

# Test 12: Multiple -u host/ commands work
test_command "multiple -u host/ calls" \
    "$VASTOOL -u host/ attrs user1 mail && $VASTOOL -u host/ attrs user2 mail" \
    "mail:"

echo ""
echo "======================================"
echo "Test Results"
echo "======================================"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo ""

if [[ $FAILED -eq 0 ]]; then
    echo -e "${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}Some tests failed.${NC}"
    exit 1
fi
