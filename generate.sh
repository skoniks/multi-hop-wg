#!/usr/bin/env bash

set -euo pipefail

if command -v awg >/dev/null 2>&1; then
  WG_CMD="awg"
elif command -v wg >/dev/null 2>&1; then
  WG_CMD="wg"
else
  echo "Neither awg nor wg is installed" >&2
  exit 1
fi

ENV_FILE=".env"

if [ ! -f "$ENV_FILE" ]; then
  read -r -p "WG Port [585 / 51820]: " PORT
  export PORT="$(printf '%s' ${PORT:-585} | xargs)"
  read -r -p "Server-in host (IP): " IN_HOST
  export IN_HOST="$(printf '%s' "$IN_HOST" | xargs)"
  export IN_PRIVATE=$($WG_CMD genkey)
  export IN_PUBLIC=$(printf '%s' "$IN_PRIVATE" | $WG_CMD pubkey)
  read -r -p "Server-out host (IP): " OUT_HOST
  export OUT_HOST="$(printf '%s' "$OUT_HOST" | xargs)"
  export OUT_PRIVATE=$($WG_CMD genkey)
  export OUT_PUBLIC=$(printf '%s' "$OUT_PRIVATE" | $WG_CMD pubkey)
  echo "export PORT='$PORT'" >> "$ENV_FILE"
  echo "export IN_HOST='$IN_HOST'" >> "$ENV_FILE"
  echo "export IN_PUBLIC='$IN_PUBLIC'" >> "$ENV_FILE"
  echo "export IN_PRIVATE='$IN_PRIVATE'" >> "$ENV_FILE"
  echo "export OUT_HOST='$OUT_HOST'" >> "$ENV_FILE"
  echo "export OUT_PUBLIC='$OUT_PUBLIC'" >> "$ENV_FILE"
  echo "export OUT_PRIVATE='$OUT_PRIVATE'" >> "$ENV_FILE"
else
  set -o allexport
  source "$ENV_FILE"
  set +o allexport
fi

export AWG=$(cat ./templates/awg.conf)

if [ ! -d "./configs" ]; then
  mkdir -p "./configs"
  IN='./templates/server-in.conf'
  OUT='./configs/server-in.conf'
  envsubst < "$IN" > "$OUT"
  IN='./templates/server-out.conf'
  OUT='./configs/server-out.conf'
  envsubst < "$IN" > "$OUT"
else
  read -r -p "Peer ID [2-255]: " PEER_ID
  export PEER_ID="$(printf '%s' "$PEER_ID" | xargs)"
  read -r -e -p "Peer comment: " PEER_COMMENT
  export PEER_COMMENT
  export PEER_PRIVATE=$($WG_CMD genkey)
  export PEER_PUBLIC=$(printf '%s' "$PEER_PRIVATE" | $WG_CMD pubkey)
  IN='./templates/peer-n.conf'
  OUT="./configs/peer-${PEER_ID}.conf"
  envsubst < "$IN" > "$OUT"
  IN='./templates/server-peer.conf'
  OUT="./configs/server-in.conf"
  envsubst < "$IN" >> "$OUT"
fi