# ⚡ AI Workbench

**Run AI locally — Ollama + Open WebUI + Claude Code, fully Dockerized.**

One command to set up a complete local AI development environment with a ChatGPT-like interface, one-click model downloads, and seamless switching between local (free) and cloud models.

Works on **macOS**, **Linux**, and **Windows**.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?logo=docker&logoColor=white)
![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-lightgrey)

---

## What You Get

| Service         | URL                    | Purpose                                           |
| --------------- | ---------------------- | ------------------------------------------------- |
| **Open WebUI**  | http://localhost:3000  | ChatGPT-like chat interface with model management |
| **Ollama**      | http://localhost:11434 | Local model server                                |
| **Claude Code** | Terminal               | Agentic coding assistant (local + cloud)          |

```
┌─────────────────────────────────────────────┐
│  Docker (always running)                    │
│  ┌─────────────┐  ┌──────────────────────┐  │
│  │  Open WebUI  │──│  Ollama              │  │
│  │  :3000       │  │  :11434              │  │
│  │  Chat + Mgmt │  │  Model Server        │  │
│  └─────────────┘  └──────────┬───────────┘  │
└──────────────────────────────┼──────────────┘
                               │
         ┌─────────────────────┤
         ▼                     ▼
  ┌──────────────┐    ┌──────────────────┐
  │ claude-local  │    │ claude (cloud)   │
  │ Free, private │    │ Anthropic API    │
  │ Runs on host  │    │ Best quality     │
  └──────────────┘    └──────────────────┘
```

---

## Quick Start

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (macOS/Windows) or Docker Engine (Linux)
- 16 GB RAM minimum (32 GB recommended)
- 20 GB free disk space

### Setup

**macOS / Linux:**

```bash
git clone https://github.com/YOUR_USERNAME/ai-workbench.git
cd ai-workbench
chmod +x setup.sh
./setup.sh
```

**Windows (PowerShell):**

```powershell
git clone https://github.com/YOUR_USERNAME/ai-workbench.git
cd ai-workbench
.\setup.ps1
```

The setup script will:

1. Start Ollama + Open WebUI via Docker Compose
2. Install Claude Code (if not already installed)
3. Add `claude-local` alias to your shell for easy switching

### After Setup

1. Open **http://localhost:3000** and create your admin account
2. Go to the chat page → click the model selector → type a model name (e.g. `gemma3:12b`) → download it
3. Start chatting!

---

## Downloading Models

Open WebUI manages models for you — no command line needed.

**From the chat page:** Click the model dropdown → type any model name → Open WebUI prompts you to download it.

**From admin settings:** Go to Settings → Connections → click the 🔧 wrench icon next to the Ollama URL → pull models from there.

### Recommended Models

| Model              | Size   | RAM Needed | Best For                      |
| ------------------ | ------ | ---------- | ----------------------------- |
| `gemma3:4b`        | 3 GB   | 8 GB       | Quick tasks, low-end hardware |
| `gemma3:12b`       | 8 GB   | 16 GB      | Good all-rounder (start here) |
| `gemma3:27b`       | 17 GB  | 32 GB      | High quality coding + chat    |
| `qwen3-coder:30b`  | 19 GB  | 32 GB      | Best open-source coder        |
| `devstral-small-2` | 15 GB  | 32 GB      | Coding-focused                |
| `glm-4.7-flash`    | 21 GB  | 32 GB      | Fast, great tool calling      |
| `llama3.3:70b`     | 40 GB  | 64 GB      | Near frontier quality         |
| `nomic-embed-text` | 0.3 GB | 1 GB       | Embeddings for RAG/search     |

---

## Claude Code: Local ↔ Cloud Switching

If you have an Anthropic subscription, you can seamlessly switch between free local models and cloud models.

```bash
# Cloud — uses your Anthropic subscription (best quality)
claude

# Local — uses Ollama (free, private, offline)
claude-local --model gemma3:12b
```

### Switch Mid-Session

Inside any Claude Code session, use the `/model` command:

```
/model gemma3:12b                   # switch to local
/model claude-sonnet-4-20250514     # switch to cloud
```

### When to Use Which

| Use Case                 | Command          | Why                         |
| ------------------------ | ---------------- | --------------------------- |
| Complex refactoring      | `claude` (cloud) | Best reasoning quality      |
| Quick fixes              | `claude-local`   | Free, fast enough           |
| Private/sensitive code   | `claude-local`   | Nothing leaves your machine |
| Offline / airplane       | `claude-local`   | No internet needed          |
| Learning / experimenting | `claude-local`   | Zero cost                   |

---

## GPU Acceleration

### NVIDIA GPU (Linux / Windows WSL2)

1. Install the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
2. Uncomment the GPU section in `docker-compose.yml`:

```yaml
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          count: all
          capabilities: [gpu]
```

3. Restart: `docker compose up -d`

### Apple Silicon (macOS)

Docker Desktop cannot pass Apple GPU to containers. For best performance, run Ollama natively on the host:

```bash
brew install ollama
ollama serve
```

Then change `OLLAMA_BASE_URL` in `docker-compose.yml` to `http://host.docker.internal:11434` and comment out the `ollama` service.

---

## Configuration

Edit `.env` to customize:

| Variable           | Default            | Description                    |
| ------------------ | ------------------ | ------------------------------ |
| `WEBUI_PORT`       | `3000`             | Open WebUI port                |
| `WEBUI_NAME`       | `AI Workbench`     | Name shown in the UI           |
| `WEBUI_SECRET_KEY` | `change-me-please` | Auth secret (**change this!**) |
| `OLLAMA_NUM_CTX`   | `32768`            | Context window size (tokens)   |

---

## Commands

```bash
# Start services
docker compose up -d

# Stop services
docker compose down

# Stop + delete all data (models, chats)
docker compose down -v

# View logs
docker compose logs -f

# Update to latest images
docker compose pull && docker compose up -d

# Pull a model via CLI
docker compose exec ollama ollama pull phi4:14b
```

---

## Project Structure

```
ai-workbench/
├── docker-compose.yml    # Ollama + Open WebUI services
├── .env                  # Configuration variables
├── .env.example          # Template for .env
├── setup.sh              # macOS/Linux setup script
├── setup.ps1             # Windows setup script
├── .gitignore
├── LICENSE
└── README.md
```

---

## Troubleshooting

**Open WebUI can't find models:**
Go to Admin Settings → Connections → Ollama → make sure URL is `http://ollama:11434`.

**Models download slowly:**
First download is large (multi-GB). Subsequent runs use cached data in the Docker volume.

**Claude Code: "connection refused":**
Make sure Ollama is running: `docker compose ps`. For local mode, the URL should be `http://localhost:11434` (from host) not `http://ollama:11434` (that's for inside Docker).

**Out of disk space:**
Remove unused models from Open WebUI, or run `docker compose exec ollama ollama rm model-name`.

**Apple Silicon slow in Docker:**
Expected — Docker can't use the GPU. Run Ollama natively instead (see GPU section above).

---

## Contributing

Contributions welcome! Feel free to open issues or submit PRs.

---

## License

[MIT](LICENSE)
