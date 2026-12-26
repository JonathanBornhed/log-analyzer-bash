#!/bin/bash

# Log Analyzer - Linux authentication log analyzer

echo "================================"
echo "       LOG ANALYZER"
echo "================================"

# Check if a log file was provided
if [ -z "$1" ]; then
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
# Check if the log file is empty
if [ ! -s "$LOG_FILE" ]; then
    echo "Error: Log file is empty!"
    exit 1
fi
: > "$REPORT_FILE"

echo "Analyzing log file: $LOG_FILE" | tee "$REPORT_FILE"
echo ""
echo "Failed login attempts:" | tee -a "$REPORT_FILE"
echo "----------------------" | tee -a "$REPORT_FILE"

grep "Failed password" "$LOG_FILE" | tee -a "$REPORT_FILE"
echo ""
echo "Failed attempts per IP:" | tee -a "$REPORT_FILE"
echo "-----------------------" | tee -a "$REPORT_FILE"

grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c | tee -a "$REPORT_FILE"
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
done < <(grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c)

{
    echo ""
    echo "Summary statistics:"
    echo "-------------------"
    echo "Total log lines processed: $TOTAL_LINES"
    echo "Total failed login attempts: $FAILED_ATTEMPTS"
    echo "Unique source IP addresses: $UNIQUE_IPS"
    echo "Suspicious IP addresses: $SUSPICIOUS_IPS"
} | tee -a "$REPORT_FILE"
