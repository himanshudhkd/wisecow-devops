# Problem Statement 2: Linux Automation Using Bash

This directory contains two Bash automation scripts developed as part of Problem Statement 2. Both scripts are maintained in the same repository as the Wisecow Kubernetes deployment project.

## Objectives Implemented

### 1. System Health Monitoring Script

**File:** `scripts/system_health_monitor.sh`

Monitors important Linux system resources:

- CPU utilization
- Memory utilization
- Disk utilization
- Running process count
- Threshold-based alerts
- Timestamped monitoring reports

**Default alert thresholds:**

| Resource | Threshold |
|---|---:|
| CPU | 80% |
| Memory | 80% |
| Disk | 80% |
| Processes | 300 |

**Run:**

```bash
chmod +x scripts/system_health_monitor.sh
./scripts/system_health_monitor.sh
```

**Log:** `logs/system_health.log`

### 2. Application Health Checker

**File:** `scripts/app_health_checker.sh`

Checks application availability using HTTP requests.

Features:

- Checks application reachability.
- Captures HTTP response codes.
- Measures response time.
- Identifies application UP or DOWN status.
- Generates alerts when the application is unavailable.
- Saves timestamped reports.

**Run:**

```bash
chmod +x scripts/app_health_checker.sh
./scripts/app_health_checker.sh http://your-application-url
```

**Log:** `logs/application_health.log`

## Testing and Results

| Test | Expected result | Result |
|---|---|---|
| System resource monitoring | Health report generated | PASS |
| Wisecow EKS LoadBalancer | HTTP 301, UP | PASS |
| Unavailable localhost:9999 | HTTP 000, DOWN | PASS |

The application health checker treats HTTP status codes from 200 to 399 as healthy.

## Technologies Used

- Ubuntu Linux
- Bash Shell Scripting
- curl
- awk
- ps
- free
- df
- Linux `/proc/stat`

## Repository Structure

```text
problem-statement-2/
├── scripts/
│   ├── system_health_monitor.sh
│   └── app_health_checker.sh
├── logs/
│   └── .gitkeep
├── .gitignore
└── README.md
```

## Key Learning Outcomes

- Linux system monitoring
- Bash scripting and automation
- Resource utilization analysis
- HTTP status and response-time monitoring
- Error handling and alert generation
- Logging and troubleshooting
