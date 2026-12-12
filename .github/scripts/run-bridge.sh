#!/usr/bin/env bash
# Keeps the uploader running for RUN_MINUTES minutes.
# If it ever stops early (crash, bad network, wrong setting), it is restarted after 60 seconds.
set -u

minutes="${RUN_MINUTES:-340}"
if ! [[ "$minutes" =~ ^[0-9]+$ ]] || [ "$minutes" -lt 1 ]; then minutes=340; fi
if [ "$minutes" -gt 345 ]; then minutes=345; fi

end=$((SECONDS + minutes * 60))
restarts=0
echo "Uploader will run for $minutes minutes."

while [ "$SECONDS" -lt "$end" ]; do
  left=$((end - SECONDS))
  timeout --signal=TERM --kill-after=20 "${left}s" node dist/index.js
  code=$?
  if [ "$code" -eq 124 ] || [ "$code" -eq 137 ]; then
    break # time is up
  fi
  restarts=$((restarts + 1))
  echo "::warning::Uploader stopped unexpectedly (exit code $code). Restarting in 60 seconds (restart #$restarts)."
  left=$((end - SECONDS))
  if [ "$left" -le 0 ]; then break; fi
  sleep $(( left < 60 ? left : 60 ))
done

echo "Finished after $minutes minutes with $restarts restart(s)."
exit 0
