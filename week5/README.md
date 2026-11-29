# Week 5 – Self-Hosted LLM Chat

Flask + Gunicorn web chat served at `/week5/` on Server A with local `qwen3.5:4b` via Ollama and conversation history stored in MariaDB (`week5_chat`).

## Setup & Deployment

1. Create non-login user `week5`, directories `/opt/week5` and `/etc/week5`, MariaDB database `week5_chat` with least-privilege user `week5_app`, and `/etc/week5/week5.env` (`640`, `root:week5`).
2. Include `week5-nginx.conf` inside the existing Nginx site (`include /etc/nginx/snippets/week5-nginx.conf;`).
3. Configure GitHub Actions secrets (`SSH_HOST`, `SSH_USER`, `SSH_PRIVATE_KEY`, `SSH_KNOWN_HOSTS`). Pushing to `main` runs `ruff` and `pytest`, then deploys automatically via `deploy/deploy.sh` and verifies `/week5/health`.
