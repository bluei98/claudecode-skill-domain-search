#!/bin/bash
#
# Domain Availability Checker
# Usage: ./check-domain.sh "name1,name2,name3" "com,co.kr,kr,co.jp,jp"
#
# Output format: name|tld|full_domain|status
# Status: AVAILABLE, REGISTERED, LIKELY_AVAILABLE, UNKNOWN
#

# ★ FIX: set -u only. No -e (grep exit 1 kills script), no pipefail.
set -u

# Arguments
NAMES_CSV="${1:-}"
TLDS_CSV="${2:-com,co.kr,kr,co.jp,jp}"

if [[ -z "$NAMES_CSV" ]]; then
    echo "Usage: $0 \"name1,name2,...\" [\"tld1,tld2,...\"]"
    echo "Example: $0 \"mybrand,coolsite\" \"com,co.kr,kr\""
    exit 1
fi

# Parse CSV to arrays
IFS=',' read -ra NAMES <<< "$NAMES_CSV"
IFS=',' read -ra TLDS <<< "$TLDS_CSV"

# Rate limiting
QUERY_DELAY=1
BATCH_SIZE=5
BATCH_DELAY=2
QUERY_COUNT=0

# Retry config
MAX_RETRIES=1
TIMEOUT=10

# ============================================================
# Core check function
# ============================================================
check_domain() {
    local domain="$1"
    local tld="$2"
    local attempt=0
    local res=""
    local ec=0

    while [[ $attempt -le $MAX_RETRIES ]]; do
        ec=0
        res=$(timeout "$TIMEOUT" whois "$domain" 2>&1) || ec=$?

        # whois server unreachable
        if [[ $ec -ne 0 ]] || echo "$res" | grep -qi "getaddrinfo.*not known\|connection refused\|connect: Network is unreachable" 2>/dev/null; then
            ((attempt++)) || true
            if [[ $attempt -le $MAX_RETRIES ]]; then
                sleep 2
                ec=0
                continue
            fi
        else
            break
        fi
    done

    # Still failing after retries
    if [[ $ec -ne 0 ]]; then
        echo "UNKNOWN"
        return 0
    fi
    if echo "$res" | grep -qi "connection refused\|Network is unreachable" 2>/dev/null; then
        echo "UNKNOWN"
        return 0
    fi

    # ★ TLD-specific matching (AVAILABLE patterns FIRST!)
    # ★ Korean gotcha: "등록되어 있지 않습니다" contains "등록" substring
    #   → MUST check "등록되어 있지 않습니다" BEFORE "등록일"
    case "$tld" in
        co.kr|kr)
            if echo "$res" | grep -q "등록되어 있지 않습니다" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -q "was not found" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "등록일\|Registered Date" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;

        jp|co.jp)
            # "No match!!" — exactly 2 exclamation marks
            if echo "$res" | grep -q "No match!!" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "\[Domain Name\]" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;

        com|net|org|info|biz)
            if echo "$res" | grep -qi "No match for" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "^[[:space:]]*Domain Name:" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;

        app|dev)
            # Google TLDs — whois.nic.google may be unreachable
            if echo "$res" | grep -qi "getaddrinfo.*not known" 2>/dev/null; then
                # DNS fallback
                local dns_res=""
                dns_res=$(timeout 5 host "$domain" 2>&1) || true
                if echo "$dns_res" | grep -q "has address\|has IPv6" 2>/dev/null; then
                    echo "REGISTERED"
                else
                    echo "LIKELY_AVAILABLE"
                fi
            elif echo "$res" | grep -qi "Domain Name:" 2>/dev/null; then
                echo "REGISTERED"
            elif echo "$res" | grep -qi "NOT FOUND\|No match\|Domain not found" 2>/dev/null; then
                echo "AVAILABLE"
            else
                echo "UNKNOWN"
            fi
            ;;

        io)
            if echo "$res" | grep -qi "NOT FOUND\|is available\|No match" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "Domain Name:\|Creation Date:" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;

        ai)
            if echo "$res" | grep -qi "NOT FOUND\|No match\|No Data Found" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "Domain Name:\|Creation Date:" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;

        *)
            # Generic fallback
            if echo "$res" | grep -qi "No match\|NOT FOUND\|No entries found\|No Data Found\|Domain not found\|AVAILABLE\|is free\|Status: free" 2>/dev/null; then
                echo "AVAILABLE"
            elif echo "$res" | grep -qi "^[[:space:]]*Domain Name:\|Creation Date:\|Registered Date\|created:" 2>/dev/null; then
                echo "REGISTERED"
            else
                echo "UNKNOWN"
            fi
            ;;
    esac

    return 0
}

# ============================================================
# Main execution
# ============================================================

# Check whois availability
if ! command -v whois &> /dev/null; then
    echo "ERROR: whois command not found. Install with: apt install whois (Linux) or brew install whois (macOS)"
    exit 1
fi

# Header
echo "# Domain Availability Check"
echo "# Names: ${NAMES_CSV}"
echo "# TLDs: ${TLDS_CSV}"
echo "# Timestamp: $(date -Iseconds)"
echo "#"
echo "# Format: name|tld|full_domain|status"
echo "---"

for name in "${NAMES[@]}"; do
    # Trim whitespace
    name=$(echo "$name" | xargs)

    for tld in "${TLDS[@]}"; do
        tld=$(echo "$tld" | xargs)
        domain="${name}.${tld}"

        # Rate limiting
        ((QUERY_COUNT++)) || true
        if [[ $((QUERY_COUNT % BATCH_SIZE)) -eq 0 ]]; then
            sleep "$BATCH_DELAY"
        fi

        # Check
        result=$(check_domain "$domain" "$tld")
        echo "${name}|${tld}|${domain}|${result}"

        # Delay between queries
        sleep "$QUERY_DELAY"
    done
done

echo "---"
echo "# Done. Total queries: $QUERY_COUNT"
