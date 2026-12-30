#!/bin/bash
set -e

# Navigate to the directory where this script lives
cd "$(dirname "$0")"
cd actions-runner

# Check if the .runner file exists
if [ ! -f ".runner" ]; then
    echo "Runner not registered. Configuring now..."
    
    # Validate required environment variables
    if [ -z "$GITHUB_URL" ] || [ -z "$RUNNER_TOKEN" ]; then
        echo "Error: GITHUB_URL and RUNNER_TOKEN must be set to register."
        exit 1
    fi

    ./config.sh \
        --url "$GITHUB_URL" \
        --token "$RUNNER_TOKEN" \
        --name "${RUNNER_NAME:-$(hostname)}" \
        --labels "${RUNNER_LABELS:-self-hosted}" \
        --unattended \
        --replace
else
    echo "Runner already registered. Skipping configuration."
fi

echo "Starting GitHub Actions runner..."
exec ./run.sh
