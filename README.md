# Log Analyzer – Bash

## Description

A Bash script that analyzes Linux authentication log files.

The script:
- Finds failed login attempts.
- Extracts IP addresses.
- Counts failed attempts per IP address.
- Warns when an IP address has more than 5 failed login attempts.
- Saves the analysis to a report file.

## Flowchart

```mermaid
flowchart TD
    A([Start]) --> B{Command-line option?}
    B -->|--help / --version| C[Display information]
    C --> Z([Exit])
    B -->|No option| D{Running on Linux?}
    D -->|No| E[Display error]
    E --> Z
    D -->|Yes| F{Required commands available?}
    F -->|No| E
    F -->|Yes| G{Log file exists?}
    G -->|No| E
    G -->|Yes| H{Log file readable and non-empty?}
    H -->|No| E
    H -->|Yes| I[Analyze failed login attempts]
    I --> J[Group attempts by source IP]
    J --> K[Check threshold]
    K --> L[Generate report]
    L --> Z
```

## Requirements

- Linux (tested on Kali Linux)
- Bash
- grep
- awk
- sort
- uniq
- tee

## Installation

Clone the repository:

git clone https://github.com/JonathanBornhed/log-analyzer-bash.git
cd log-analyzer-bash

Make the script executable:

chmod +x log_analyzer.sh

## Usage

Run the script with a log file as argument:

./log_analyzer.sh test/auth_test.log

The report is saved to:

reports/analysis_report.txt

## Options

The script supports the following command-line options:

| Option | Description |
|---|---|
| `--help`, `-h` | Displays help information and usage instructions. |
| `--version`, `-v` | Displays the current script version. |

Examples:

Show help:

```bash
./log_analyzer.sh --help
```
Show version:

```bash
./log_analyzer.sh --version
```

## Summary statistics

The terminal output and `reports/analysis_report.txt` end with four totals.
The line count includes every line in the input file. The other totals use
the same `Failed password` entries as the per-IP analysis. Each source IP
counts once, and only addresses with more than 5 failed attempts count as
suspicious.

The sample log `test/auth_test.log` produces this summary.

```text
Summary statistics:
-------------------
Total log lines processed: 8
Total failed login attempts: 8
Unique source IP addresses: 2
Suspicious IP addresses: 1
```

## Testing

The script has been tested with:

- The help and version command-line options.
- Environment checks for Linux and required commands.
- A normal log file containing failed login attempts.
- An empty log file.
- A missing log file.
- A test where an IP address exceeds the threshold of 5 failed attempts.

Example test commands:

./log_analyzer.sh test/auth_test.log
./log_analyzer.sh test/empty.log
./log_analyzer.sh test/missing.log

## Detection threshold

The script generates a warning when an IP address has more than 5 failed login attempts.

The threshold is currently set to 5 and can be changed in the script.

## Screenshots

### Synthetic test log

![Log Analyzer using the synthetic test log](images/test-log.png)

### Real SSH log

![Log Analyzer using a real SSH log](images/real-ssh-log.png)
