#!/bin/bash
cd "$(dirname "$0")"

# Try ports in sequence until one works
PORTS=(3847 3848 3849 3850 3851)

for PORT in "${PORTS[@]}"; do
  if ! lsof -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1; then
    break
  fi
done

# Start a simple Python HTTP server
python3 -c "
import http.server, socketserver, sys

port = int(sys.argv[1])
handler = http.server.SimpleHTTPRequestHandler
handler.extensions_map.update({'.js': 'application/javascript', '.css': 'text/css'})

with socketserver.TCPServer(('', port), handler) as httpd:
    print(f'PORT={port}', flush=True)
    httpd.serve_forever()
" "$PORT" &
SERVER_PID=$!

# Give server a moment to bind
sleep 0.5

# Open in browser
open "http://localhost:${PORT}"

echo ""
echo "ALEFMAN running at http://localhost:${PORT}"
echo "Press Ctrl+C to stop the server."
echo ""

# Wait for Ctrl+C, then kill server
trap "kill $SERVER_PID 2>/dev/null; echo ''; echo 'Server stopped.'; exit 0" INT
wait $SERVER_PID
