#!/usr/bin/env bash
# check-gateway.sh: find out which API protocols a gateway serves, and which base URL form each client needs.
#
#   GATEWAY_ROOT=https://gateway.example.com GATEWAY_KEY=sk-xxxx bash check-gateway.sh
#   ... bash check-gateway.sh --chat MODEL --responses MODEL --messages MODEL
#
# Default run only calls GET /v1/models (no tokens spent).
# Each --chat/--responses/--messages flag sends ONE tiny request (max 16 output tokens),
# which is billed by your gateway like any other request.
# The key is read from the environment and is never printed.
set -u

ROOT="${GATEWAY_ROOT:-}"
KEY="${GATEWAY_KEY:-}"
CHAT_MODEL=""; RESP_MODEL=""; MSG_MODEL=""

while [ $# -gt 0 ]; do
  case "$1" in
    --chat)      CHAT_MODEL="${2:-}"; shift 2 ;;
    --responses) RESP_MODEL="${2:-}"; shift 2 ;;
    --messages)  MSG_MODEL="${2:-}";  shift 2 ;;
    -h|--help)   sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$ROOT" ] || [ -z "$KEY" ]; then
  echo "Set GATEWAY_ROOT (e.g. https://gateway.example.com) and GATEWAY_KEY (your key)." >&2
  exit 2
fi

ROOT="${ROOT%/}"
case "$ROOT" in
  */v1) echo "note: GATEWAY_ROOT ends in /v1; using the root without it."; ROOT="${ROOT%/v1}" ;;
esac

hint() {  # status code -> advice
  case "$1" in
    200|201) echo "OK" ;;
    000)     echo "no HTTP response (DNS, TLS, firewall, or timeout). Try another network." ;;
    400)     echo "bad request: usually a wrong model name or parameter; read the body above." ;;
    401)     echo "key rejected, but the URL path exists. Re-copy the key; check for spaces/newlines." ;;
    403)     echo "key valid but not allowed: quota or balance, group restriction, or a network/geo block." ;;
    404)     echo "path or model not found: check /v1 placement, or whether the model is in this key's group." ;;
    410)     echo "gone: you are probably using a retired host name." ;;
    429)     echo "rate limited: back off and retry." ;;
    5??)     echo "server or upstream error: retry; stream long outputs; raise client timeouts." ;;
    *)       echo "unexpected status." ;;
  esac
}

call() {  # label, method, path, extra curl args...
  local label="$1" method="$2" path="$3"; shift 3
  local out code
  out="$(mktemp)"
  code="$(curl -sS -m 60 -o "$out" -w '%{http_code}' -X "$method" "$ROOT$path" "$@" 2>/dev/null)" || code="000"
  printf '%-22s %s %-24s -> %s: %s\n' "$label" "$method" "$path" "$code" "$(hint "$code")"
  if [ "$code" != "200" ] && [ -s "$out" ]; then
    printf '    body: %s\n' "$(head -c 300 "$out" | tr '\n' ' ')"
  fi
  LAST_BODY="$out"; LAST_CODE="$code"
}

echo "Gateway root: $ROOT"
echo

call "models (free)" GET /v1/models -H "Authorization: Bearer $KEY"
if [ "$LAST_CODE" = "200" ]; then
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$LAST_BODY" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    ids = [m.get("id") for m in d.get("data", []) if isinstance(m, dict)]
    print(f"    {len(ids)} model IDs; first {min(20, len(ids))}: " + ", ".join(map(str, ids[:20])))
except Exception as e:
    print("    (could not parse model list:", e, ")")
PY
  fi
fi
rm -f "${LAST_BODY:-/dev/null}"

if [ -n "$CHAT_MODEL" ]; then
  call "chat completions" POST /v1/chat/completions \
    -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d "{\"model\":\"$CHAT_MODEL\",\"max_tokens\":16,\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}]}"
  rm -f "$LAST_BODY"
fi
if [ -n "$RESP_MODEL" ]; then
  call "responses" POST /v1/responses \
    -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d "{\"model\":\"$RESP_MODEL\",\"max_output_tokens\":16,\"input\":\"ping\"}"
  rm -f "$LAST_BODY"
fi
if [ -n "$MSG_MODEL" ]; then
  call "anthropic messages" POST /v1/messages \
    -H "x-api-key: $KEY" -H "anthropic-version: 2023-06-01" -H "Content-Type: application/json" \
    -d "{\"model\":\"$MSG_MODEL\",\"max_tokens\":16,\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}]}"
  rm -f "$LAST_BODY"
fi

cat <<'EOT'

Which base URL does each client want?
  Anthropic-style clients (Claude Code, Anthropic SDK, Cline in Anthropic mode):
      GATEWAY_ROOT              (no /v1; the client appends /v1/messages)
  OpenAI-style clients (OpenAI SDKs, Codex CLI, Continue "openai", Aider, Cline "OpenAI Compatible"):
      GATEWAY_ROOT/v1           (the client appends /chat/completions or /responses)
EOT
