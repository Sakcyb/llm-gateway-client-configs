# LiteLLM dual-credential failover

Keep the provider you already use. Add a second OpenAI-compatible gateway that LiteLLM only calls after the primary request fails (and after `num_retries`).

This follows LiteLLM's [Fallbacks (Provider Failover)](https://docs.litellm.ai/docs/proxy/reliability) docs. Field names were checked against that page and the [YAML configuration](https://docs.litellm.ai/docs/proxy/configs) page. These files were not run against a live gateway.

## Files

| Path | For |
|---|---|
| [`config.yaml`](config.yaml) | LiteLLM Proxy (`litellm --config config.yaml`) |
| [`.env.example`](.env.example) | Environment variables for the two keys and model IDs |
| [`router_example.py`](router_example.py) | The same routing, as a `litellm.Router` in Python |

## How to use it

1. Copy `.env.example` to `.env` (the repo root already gitignores `.env`) and fill in both keys. Leave `PRIMARY_API_BASE` pointing at your current provider.
2. Set `your-primary-model-id` and `your-backup-model-id` to IDs that each provider actually serves. They are often not the same string. For the backup, call `GET /v1/models` or open that provider's model list. For HZAPI, see the [official guide](https://hziai.cc/guide/?utm_source=github&utm_medium=readme&utm_campaign=llm-gateway-client-configs).
3. Start the proxy with `litellm --config config.yaml`, or run `python router_example.py` after `pip install litellm`. Clients should request the alias `primary-provider`.
4. The backup `api_base` in the templates is `https://api.hzapi.vip/v1` (OpenAI-compatible). Claude Code and other Anthropic-style clients need the root `https://api.hzapi.vip` with no `/v1`; that form is not used in this LiteLLM example.

Do not commit real keys. Billing happens on whichever provider answers a real request.
