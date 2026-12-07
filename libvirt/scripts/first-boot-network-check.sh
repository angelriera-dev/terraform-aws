#!/bin/bash
set -euo pipefail

{
  echo "First-boot network check: $(date --iso-8601=seconds)"
  echo "--- interfaces ---"
  ip -brief address
  echo "--- routes ---"
  ip route
} > /var/log/first-boot-network-check.log 2>&1
