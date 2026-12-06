# Security and privacy

1. **Free tiers may use your prompts** to improve models (several providers say so in their terms; read the current terms of each one you enable). Never send `.env` files, API keys, passwords, personal data, or private business logic.
2. **Keys**: add provider keys only in the FreeLLMAPI dashboard. The unified key goes through environment variables or OpenCode's credential store. `.gitignore` here blocks `auth.json`, `.env*`, `*.db`.
3. **Network**: keep the router on loopback (`127.0.0.1`). `scripts/validate_configs.py` fails if an example config points elsewhere.
4. **Cost**: don't add a payment method to the accounts used here, disable auto-inclusion of new models, and never allow paid fallbacks.
5. **Terms**: FreeLLMAPI's README calls it personal experimentation, not production, and says upstream terms still apply. Don't share your pool with others or script around quotas.
6. **Before you publish anything derived from this setup** run `python scripts/scan_secrets.py --extra-term <your-username>`.
7. Agents given shell access can read your files. Open agents in a project folder, not your home or repo root, when other folders hold secrets.
