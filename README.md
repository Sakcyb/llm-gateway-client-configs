# llm-gateway-client-configs

Copy-paste config templates for pointing coding clients at **any** OpenAI-compatible or Anthropic-compatible LLM gateway (your own LiteLLM/New API/sub2api, or a hosted one), plus a small script that tells you which protocols a gateway actually serves.

Clients covered: **Claude Code, Codex CLI, Continue, Aider, Cline, OpenAI Python/Node SDKs.**

Replace `https://gateway.example.com`, `sk-xxxx` and `your-model-id` with your own values. Nothing here contains a real key.

## The rule behind most "404 on first run" problems

| Client family | Base URL | Why |
|---|---|---|
| Anthropic-style: Claude Code, Anthropic SDK, Cline (Anthropic mode), Continue `provider: anthropic` | `https://gateway.example.com` (**no** `/v1`) | The client appends `/v1/messages` |
| OpenAI-style: OpenAI SDKs, Codex CLI, Aider, Continue `provider: openai`, Cline "OpenAI Compatible" | `https://gateway.example.com/v1` | The client appends `/chat/completions` or `/responses` |

## Files

| Path | For |
|---|---|
| [`claude-code/settings.json`](claude-code/settings.json) | `~/.claude/settings.json` `env` block (`ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`) |
| [`codex/config.toml`](codex/config.toml), [`codex/mygateway.config.toml`](codex/mygateway.config.toml) | Codex CLI provider block + profile layer (`wire_api = "responses"`) |
| [`continue/config.yaml`](continue/config.yaml) | Continue, OpenAI-compatible and Anthropic entries |
| [`aider/.aider.conf.yml`](aider/.aider.conf.yml) | Aider (`openai-api-base`, `openai/` model prefix) |
| [`cline/README.md`](cline/README.md) | Cline settings walk-through |
| [`openai-sdk/.env.example`](openai-sdk/.env.example) | `OPENAI_BASE_URL` / `OPENAI_API_KEY` for the official SDKs |
| [`check-gateway.sh`](check-gateway.sh) | Probe a gateway: models list (free) and optional one-token requests per protocol |
| [`presets/hzapi.env`](presets/hzapi.env) | Optional preset for [HZAPI (HZ AI)](https://hziai.cc/?utm_source=github&utm_medium=readme&utm_campaign=llm-gateway-client-configs) |
| [`failover/litellm/`](failover/litellm/) | LiteLLM Proxy/Router: keep your current provider, fail over to a second OpenAI-compatible gateway |
| [`failover/n8n/`](failover/n8n/) | n8n: a second OpenAI credential plus an error-branch (n8n has no built-in provider failover) |

## Dual-credential failover

If a primary provider already works, you do not have to replace it. Keep its base URL and key, and add a second credential that is used only after the first call fails (and after LiteLLM's retries, when you use the Proxy/Router).

- LiteLLM supports this as `router_settings.fallbacks`. See [`failover/litellm/`](failover/litellm/).
- n8n does not; [`failover/n8n/`](failover/n8n/) shows how to point an error output at a second OpenAI node with a backup credential.

Model IDs on the backup may differ from the primary. Check `GET /v1/models` (or the backup's model list) before you copy an ID across. For HZAPI, the OpenAI-compatible base is `https://api.hzapi.vip/v1`; model IDs and live rates are on the [official guide](https://hziai.cc/guide/?utm_source=github&utm_medium=readme&utm_campaign=llm-gateway-client-configs). Do not put real keys in these files.

## check-gateway.sh

```bash
GATEWAY_ROOT=https://gateway.example.com GATEWAY_KEY=sk-xxxx bash check-gateway.sh
# optional, each sends ONE tiny billed request (max 16 output tokens):
GATEWAY_ROOT=... GATEWAY_KEY=... bash check-gateway.sh --chat MODEL --responses MODEL --messages MODEL
```

It prints one line per endpoint with the HTTP status and what that status usually means (`401` = key wrong but URL right, `404` = path or model not found, `000` = network problem). The default run only calls `GET /v1/models`, which doesn't consume tokens. The key comes from the environment and is never printed. Requires `bash` and `curl`; `python3` is used only to pretty-print model IDs.

## Notes on verification

- Field names were checked against each client's public documentation (Claude Code *Connect to an LLM gateway* page, OpenAI Codex *Advanced configuration*, Continue config reference, Aider *OpenAI compatible APIs* and config reference, Cline provider docs).
- Codex 0.134.0+ reads profiles from `~/.codex/<name>.config.toml`. Older guides that use `[profiles.<name>]` inside `config.toml` apply to older versions only.
- `check-gateway.sh` was tested against a local mock server; the templates were not run against a live production gateway.

## Further reading

- [Why your LLM gateway returns 404: the /v1 rule for Claude Code vs OpenAI SDKs](https://dev.to/hzapi/why-your-llm-gateway-returns-404-the-v1-rule-for-claude-code-vs-openai-sdks-4pli) (DEV.to)
- [OpenAI SDK with a custom base_url: fixing 404 "Invalid URL (POST /chat/completions)", 401 and model_not_found](https://dev.to/hzapi/openai-sdk-with-a-custom-baseurl-fixing-404-invalid-url-post-chatcompletions-401-and-58pk) (DEV.to)
- Blog: [HZAPI Dev Notes on Hashnode](https://hzapi.hashnode.dev)
- Medium: [medium.com/@hzapi](https://medium.com/@hzapi)

## Related

- Worked examples and error guides: [Sakcyb/hzapi-examples](https://github.com/Sakcyb/hzapi-examples)

## Disclosure

I maintain HZAPI (HZ AI), which is why a preset for it is included. The templates are gateway-neutral and the repo is MIT licensed.

## License

MIT, see [LICENSE](LICENSE).
