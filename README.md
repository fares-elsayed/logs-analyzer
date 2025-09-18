# log-analyzer

A small, opinionated Bash utility for quickly summarizing authentication activity from an `auth.log` file.
This project is intentionally minimal — a single script plus documentation — to demonstrate practical log inspection skills useful for SOC work.

## Features
- Count failed login attempts.
- Show top offending IPv4 addresses for failed attempts.
- Show the last successful login entries.
- Optional report output (plain text).

## Usage

Make the script executable:
```bash
chmod +x scripts/log-analyzer.sh
Run against the system auth log (default):

./scripts/log-analyzer.sh
Run against a sample or different file:

./scripts/log-analyzer.sh --log samples/auth.log.example
Save the summary into a report file:

./scripts/log-analyzer.sh --report output/report.txt
Combine:

./scripts/log-analyzer.sh --log /path/to/auth.log --report output/report.txt
Output (example)
csharp
==== log-analyzer report ====
Failed login attempts: 13

Top offending IPs (by failed attempts):
    10 192.0.2.50
     2 203.0.113.5
     1 198.51.100.12

Last 10 successful logins (Accepted):
Sep 14 01:40:12 host sshd[1234]: Accepted password for alice from 192.0.2.10 port 54321 ssh2
...
==== end ====
Notes & Security
Do not commit real /var/log/* files to version control. Use samples/auth.log.example for tests.

The script uses simple text parsing; for production/enterprise needs, consider using structured log collection (e.g., syslog → ELK/Graylog).

The script is read-only and will not modify any logs.


```bash
mkdir -p log-analyzer/scripts
cd log-analyzer

# create files (use your editor or here-doc)
cat > scripts/log-analyzer.sh <<'SH'
# (paste the script content exactly as provided above)
SH

cat > README.md <<'RD'
# (paste the README content exactly as provided above)
RD

# make executable
chmod +x scripts/log-analyzer.sh

# quick smoke test (without real log): it will warn and exit gracefully
./scripts/log-analyzer.sh
