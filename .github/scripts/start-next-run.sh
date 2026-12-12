#!/usr/bin/env bash
# Starts the next bridge run, so uploads continue without a gap.
# The next run waits until this one has finished (see "concurrency" in bridge.yml).
set -u
minutes="${RUN_MINUTES:-340}"

for attempt in 1 2 3; do
  if gh workflow run bridge.yml --repo "$GITHUB_REPOSITORY" --ref "$GITHUB_REF_NAME" -f minutes="$minutes"; then
    echo "Next run started."
    exit 0
  fi
  echo "Could not start the next run (attempt $attempt), trying again in 15 seconds."
  sleep 15
done

echo "::warning::Could not start the next run. The schedule will restart the bridge within about 30 minutes."
exit 0
