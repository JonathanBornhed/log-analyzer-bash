# Vision – Log Analyzer – Bash

This document describes the long-term direction of `log-analyzer-bash`.
It is a guide for decisions, not a list of promised features. Day-to-day
working rules are in `AGENTS.md`.

## Long-term goals

- Keep the project a small, readable Bash script that is easy to inspect,
  run, and learn from on a Linux machine.
- Keep doing the current job well: find `Failed password` lines, count them
  per IP address, warn when an IP has more than 5 failed attempts, and save
  the results to `reports/analysis_report.txt`.
- Keep testing clear and repeatable with the synthetic SSH log files in
  `test/` (such as `test/auth_test.log` and `test/empty.log`), without
  adding real log data to the repository.
- Keep the code ShellCheck-clean and follow Bash best practices, so the
  script stays easy to understand and review.
- Keep security checks enabled in CI: ShellCheck, Semgrep, and Gitleaks,
  with least-privilege permissions and SHA-pinned GitHub Actions.
- Remain a realistic educational example of safe Bash scripting and basic
  log review, rather than a production security tool.

**Possible future direction (not implemented or promised):** exploring
support for real SSH logs and their format variations could be considered
later, as a separate, well-scoped change backed by synthetic test cases.
It is not part of the current functionality.

## Intended users

- People learning Bash scripting, Linux log analysis, and basic
  brute-force detection concepts.
- Contributors practicing safe, small changes, testing, and secure CI
  workflows on a simple project.
- Anyone who wants to try the existing script on a synthetic SSH-style log
  file to see how it works.

The tool assumes the user can already read the log file. It does not
require root privileges, a running service, or a network connection.

## What the tool should never do

- **Never change the system it inspects:** no IP blocking, firewall
  changes, account lockouts, software installation, or log
  deletion/rotation.
- **Never modify log files:** logs are read-only input.
- **Never send data anywhere:** no network calls, uploads, telemetry, or
  external API requests. Analysis and reports stay local.
- **Never execute log content:** no `eval` and no commands built from log
  lines. Untrusted log text is handled strictly as data.
- **Never collect or store secrets:** no passwords, keys, tokens, or other
  credentials in scripts, tests, reports, or CI configuration, and no real
  log files committed to the repository.
- **Never require root privileges** to perform its analysis.
- **Never claim to be a production monitoring or intrusion-detection
  system:** the warnings are simple pattern-matching heuristics on
  SSH-style log lines, not proof of an attack.
- **Never weaken existing security controls:** secret scanning, static
  analysis, least-privilege token permissions, and SHA-pinned GitHub
  Actions stay enabled.
- **Never grow into a heavyweight platform:** no daemon, database, web
  server, or large dependency chain that would make the tool hard to
  audit or out of scale for an educational Bash project.
