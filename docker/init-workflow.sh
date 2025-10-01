#!/bin/sh
set -e

WORKFLOW_DIR="/docker-entrypoint-initn8n.d/workflows"

if [ -d "$WORKFLOW_DIR" ]; then
  if ls -A "$WORKFLOW_DIR" >/dev/null 2>&1; then
    echo "[init] Importing workflows from $WORKFLOW_DIR"
    n8n import:workflow --input="$WORKFLOW_DIR" --separate
  else
    echo "[init] No workflow files found in $WORKFLOW_DIR"
  fi
else
  echo "[init] Workflow directory not found: $WORKFLOW_DIR"
fi
