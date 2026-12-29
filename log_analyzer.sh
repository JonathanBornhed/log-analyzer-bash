#!/bin/bash
VERSION="1.0.0"
# Handle command-line options
case "$1" in
    --help|-h)
        echo "Usage: $0 <logfile>"
        echo "Options:"
        echo "  --help, -h       Show this help message"
        echo "  --version, -v    Show script version"
        exit 0
        ;;
    --version|-v)
        echo "Log Analyzer version $VERSION"
        exit 0
        ;;
esac
# Check operating system
if [ "$(uname -s)" != "Linux" ]; then
    echo "Error: This script requires Linux."
    exit 1
fi
# Check required commands
for cmd in grep awk sort uniq tee; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Required command '$cmd' is not installed."
        exit 1
    fi
done
# Log Analyzer - Linux authentication log analyzer

echo "================================"
echo "       LOG ANALYZER"
echo "================================"

# Check if a log file was provided
if [ -z "$1" ]; then
    echo "Usage: $0 <logfile>"
    exit 1
fi
# Reject unexpected extra arguments
if [ "$#" -ne 1 ]; then
    echo "Error: Too many arguments."
    echo "Usage: $0 <logfile>"
    exit 1
fi

LOG_FILE="$1"
REPORT_FILE="reports/analysis_report.txt"


# Create reports directory if it does not exist
mkdir -p reports



# Check if the file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file not found!"
    exit 1
fi
# Check if the log file is readable
if [ ! -r "$LOG_FILE" ]; then
    echo "Error: Log file is not readable!"
    exit 1
fi
# Check if the log file is empty
if [ ! -s "$LOG_FILE" ]; then
    echo "Error: Log file is empty!"
    exit 1
fi
: > "$REPORT_FILE"

# Extract valid source IPs from "Failed password" lines.
# Reads the log file given as $1 and prints one IP per matching line.
# Only the token after "from" is used; lines without a valid IP are skipped.
extract_failed_ips() {
    awk '
        function valid_ipv4(ip,    parts, n, i, p) {
            n = split(ip, parts, ".")
            if (n != 4) return 0
            for (i = 1; i <= 4; i++) {
                p = parts[i]
                if (p !~ /^[0-9][0-9]?[0-9]?$/) return 0
                if (p != "0" && substr(p, 1, 1) == "0") return 0
                if (p + 0 < 0 || p + 0 > 255) return 0
            }
            return 1
        }

        function valid_ipv6(ip,    tmp, comp_count, has_comp, n, parts, i, has_v4, groups) {
            if (ip == "") return 0

            # Allowed chars only; must contain ":"; reject triple-colon.
            if (ip !~ /^[0-9A-Fa-f:.]+$/) return 0
            if (ip !~ /:/) return 0
            if (ip ~ /:::/) return 0

            # Reject malformed colon placement (single leading/trailing colon).
            # Valid leading/trailing compression ("::..."/"...::") is still allowed.
            if (substr(ip, 1, 1) == ":" && substr(ip, 2, 1) != ":") return 0
            if (substr(ip, length(ip), 1) == ":" && substr(ip, length(ip) - 1, 1) != ":") return 0

            # General compression-marker validation: at most one "::".
            tmp = ip
            comp_count = gsub(/::/, "::", tmp)
            if (comp_count > 1) return 0
            has_comp = (comp_count == 1)

            # Split into colon-separated tokens.
            n = split(ip, parts, ":")

            # Optional embedded IPv4 tail (counts as 2 hextets).
            has_v4 = 0
            if (n > 0 && parts[n] ~ /\./) {
                if (!valid_ipv4(parts[n])) return 0
                has_v4 = 1
                n = n - 1
            }

            # Validate hextet tokens and count non-empty groups.
            groups = 0
            for (i = 1; i <= n; i++) {
                if (parts[i] == "") continue
                if (parts[i] !~ /^[0-9A-Fa-f]{1,4}$/) return 0
                groups++
            }
            if (has_v4) groups = groups + 2

            if (has_comp) {
                # Compression must represent at least one omitted group.
                if (groups > 7) return 0
                return 1
            }

            # No compression: must be exactly 8 hextets (or 6 hextets + IPv4 tail).
            if (groups != 8) return 0
            for (i = 1; i <= n; i++) {
                if (parts[i] == "") return 0
            }
            return 1
        }

        /Failed password/ {
            ip = ""
            for (i = 1; i <= NF; i++) {
                if ($i == "from" && (i + 1) <= NF) {
                    ip = $(i + 1)
                    break
                }
            }
            if (ip != "" && (valid_ipv4(ip) || valid_ipv6(ip))) {
                print ip
            }
        }
    ' < "$1"
}

echo "Analyzing log file: $LOG_FILE" | tee "$REPORT_FILE"
echo ""
echo "Failed login attempts:" | tee -a "$REPORT_FILE"
echo "----------------------" | tee -a "$REPORT_FILE"

grep "Failed password" "$LOG_FILE" | tee -a "$REPORT_FILE"
echo ""
echo "Failed attempts per IP:" | tee -a "$REPORT_FILE"
echo "-----------------------" | tee -a "$REPORT_FILE"

extract_failed_ips "$LOG_FILE" | sort | uniq -c | tee -a "$REPORT_FILE"
echo ""
echo "Suspicious IP addresses:" | tee -a "$REPORT_FILE"
echo "------------------------" | tee -a "$REPORT_FILE"

THRESHOLD=5
TOTAL_LINES=$(awk 'END { print NR }' < "$LOG_FILE")
FAILED_ATTEMPTS=0
UNIQUE_IPS=0
SUSPICIOUS_IPS=0

# Keep the loop in the current shell so its counters are available afterward.
while read -r COUNT IP; do
    FAILED_ATTEMPTS=$((FAILED_ATTEMPTS + COUNT))
    UNIQUE_IPS=$((UNIQUE_IPS + 1))
    if [ "$COUNT" -gt "$THRESHOLD" ]; then
        SUSPICIOUS_IPS=$((SUSPICIOUS_IPS + 1))
        echo "WARNING: $IP has $COUNT failed login attempts!" | tee -a "$REPORT_FILE"
    fi
done < <(extract_failed_ips "$LOG_FILE" | sort | uniq -c)

{
    echo ""
    echo "Summary statistics:"
    echo "-------------------"
    echo "Total log lines processed: $TOTAL_LINES"
    echo "Total failed login attempts: $FAILED_ATTEMPTS"
    echo "Unique source IP addresses: $UNIQUE_IPS"
    echo "Suspicious IP addresses: $SUSPICIOUS_IPS"
} | tee -a "$REPORT_FILE"
