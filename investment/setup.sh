#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base="$PWD/.tools"
mkdir -p "$base"
export UV_CACHE_DIR="$base/cache"
export UV_PYTHON_INSTALL_DIR="$base/python"
export npm_config_cache="$base/npm-cache"

checkout() {
  local dest="$base/$1"
  if [[ ! -d "$dest/.git" ]]; then
    git init -q "$dest"
    git -C "$dest" remote add origin "https://github.com/$2.git"
  fi
  if [[ "$(git -C "$dest" rev-parse HEAD 2>/dev/null || true)" != "$3" ]]; then
    git -C "$dest" fetch -q --depth=1 origin "$3"
    git -C "$dest" checkout -q --detach "$3"
  fi
}

python_tool() {
  local env="$base/$1-env"
  if [[ ! -x "$env/bin/python" ]]; then
    uv venv --python "$2" "$env"
  fi
  uv pip install --python "$env/bin/python" "$3"
  "$env/bin/python" -c "import $4; print('$1 OK')"
}

case "${1:-all}" in
  akshare) python_tool akshare 3.12 akshare akshare ;;
  adata) python_tool adata 3.12 adata adata ;;
  edgar) python_tool edgar 3.12 edgartools edgar ;;
  qlib) python_tool qlib 3.12 pyqlib qlib ;;
  radar)
    checkout radar sansan0/TrendRadar c4dd6063814018585399bcbc3d1a3d06c02bc7aa
    cp frequency_words.txt "$base/radar/config/frequency_words.txt"
    python_tool radar 3.12 "$base/radar" trendradar
    ;;
  cn)
    checkout cn hsliuping/TradingAgents-CN 7f7afac61695d599edb7b579af004c236d940aa2
    cd "$base/cn"
    if [[ ! -e .env ]]; then
      (umask 077; cp .env.example .env)
    fi
    uv venv --allow-existing --python 3.11 .venv
    uv pip install --python .venv/bin/python -e .
    cd frontend
    npm ci --registry=https://registry.npmjs.org --replace-registry-host=always --legacy-peer-deps
    ;;
  agents) npm install --prefix "$base/agents" @tauric/tradingagents@1.0.2 ;;
  last30days)
    checkout last30days mvanhorn/last30days-skill f9dadcaf1797cf5ed38f2c1eb50841f37c2d46c7
    python3.12 "$base/last30days/skills/last30days/scripts/last30days.py" --preflight
    ;;
  all)
    failed=()
    for tool in akshare adata edgar qlib radar agents cn last30days; do
      bash setup.sh "$tool" || failed+=("$tool")
    done
    if (( ${#failed[@]} )); then echo "Failed: ${failed[*]}" >&2; exit 1; fi
    ;;
  *) echo "Unknown tool: $1" >&2; exit 2 ;;
esac
