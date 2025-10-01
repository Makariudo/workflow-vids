#!/bin/sh
set -e

if [ -d /opt/custom-certificates ]; then
  echo "Trusting custom certificates from /opt/custom-certificates."
  if [ -n "${NODE_OPTIONS:-}" ]; then
    export NODE_OPTIONS="--use-openssl-ca $NODE_OPTIONS"
  else
    export NODE_OPTIONS="--use-openssl-ca"
  fi
  export SSL_CERT_DIR=/opt/custom-certificates
  c_rehash /opt/custom-certificates
fi

if [ -d /docker-entrypoint-initn8n.d ]; then
  for file in /docker-entrypoint-initn8n.d/*; do
    if [ -f "$file" ]; then
      case "$file" in
        *.sh)
          echo "[entrypoint] running $file"
          if [ -x "$file" ]; then
            "$file"
          else
            /bin/sh "$file"
          fi
          ;;
        *.js)
          echo "[entrypoint] running $file"
          node "$file"
          ;;
        *)
          echo "[entrypoint] ignoring $file"
          ;;
      esac
    fi
  done
fi

if [ "$#" -gt 0 ]; then
  exec n8n "$@"
else
  exec n8n
fi