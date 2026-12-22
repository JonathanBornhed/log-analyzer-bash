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

grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c | while read -r COUNT IP; do
    if [ "$COUNT" -gt "$THRESHOLD" ]; then
        echo "WARNING: $IP has $COUNT failed login attempts!" | tee -a "$REPORT_FILE"
    fi
done
