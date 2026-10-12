#!/bin/bash
# usage: ./live.sh LO_MHz HI_MHz GAIN_dB MINUTES MODE G DBFILE [PORT]
# starts scanner2.py (uses the RTL-SDR) and the GUI on the same database
SCAN=${SCAN:-scanner2.py}; GUI=${GUI:-gui9d.py}
[ $# -ge 7 ] || { echo "usage: $0 LO HI GAIN MINUTES MODE G DBFILE [PORT]"; exit 1; }
DB="$7"; PORT="${8:-8765}"
python3 "$SCAN" "${@:1:7}" > scan_live.log 2>&1 &
SP=$!
trap 'kill $SP 2>/dev/null' EXIT INT TERM
echo "scanner pid $SP (log: scan_live.log); waiting for the first data..."
for i in $(seq 1 30); do
  sleep 1
  kill -0 $SP 2>/dev/null || { echo "scanner stopped early:"; grep -v 'Using avx' scan_live.log | tail -8; exit 1; }
  [ -s "$DB" ] && break
done
(sleep 2; xdg-open "http://127.0.0.1:$PORT" >/dev/null 2>&1 || true) &
python3 "$GUI" "$DB" "$PORT"
