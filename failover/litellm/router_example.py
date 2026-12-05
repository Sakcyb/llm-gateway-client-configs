#!/usr/bin/env python3
"""Build a LiteLLM Router that keeps the original provider and fails over.

Requires: pip install litellm
Docs: https://docs.litellm.ai/docs/proxy/reliability

Load env vars first, for example:
  set -a; source failover/litellm/.env; set +a

This script only constructs the Router. It does not send a request unless
you uncomment the completion() call, which is billed by whichever
provider answers.
"""
import os

from litellm import Router


def build_router() -> Router:
    return Router(
        model_list=[
            {
                "model_name": "primary-provider",
                "litellm_params": {
                    "model": f"openai/{os.environ['PRIMARY_MODEL']}",
                    "api_base": os.environ["PRIMARY_API_BASE"],
                    "api_key": os.environ["PRIMARY_API_KEY"],
                },
            },
            {
                "model_name": "backup-provider",
                "litellm_params": {
                    "model": f"openai/{os.environ['BACKUP_MODEL']}",
                    "api_base": os.environ.get(
                        "BACKUP_API_BASE", "https://api.hzapi.vip/v1"
                    ),
                    "api_key": os.environ["BACKUP_API_KEY"],
                },
            },
        ],
        num_retries=2,
        fallbacks=[{"primary-provider": ["backup-provider"]}],
    )


if __name__ == "__main__":
    router = build_router()
    # Uncomment to send one short request:
    # resp = router.completion(
    #     model="primary-provider",
    #     messages=[{"role": "user", "content": "ping"}],
    #     max_tokens=16,
    # )
    # print(resp.choices[0].message.content)
    print("Router constructed. primary-provider falls back to backup-provider.")
