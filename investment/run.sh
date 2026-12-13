#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.tools"
case "${1:-}" in
  akshare)
    akshare-env/bin/python - <<'PY'
import akshare as ak
for symbol in ["301308", "603986", "688008"]:
    print(symbol, ak.stock_zh_a_hist(symbol=symbol, adjust="qfq").tail(5))
PY
    ;;
  adata)
    adata-env/bin/python - <<'PY'
import adata
from datetime import date, timedelta
start = (date.today() - timedelta(days=30)).isoformat()
for symbol in ["301308", "603986", "688008"]:
    print(symbol, adata.stock.market.get_market(stock_code=symbol, start_date=start).tail(5))
PY
    ;;
  edgar)
    : "${EDGAR_IDENTITY:?Set EDGAR_IDENTITY to your name and email}"
    edgar-env/bin/python - <<'PY'
from edgar import Company
for symbol in ["MU", "SNDK", "NVDA"]:
    print(symbol, Company(symbol).get_filings(form=["10-Q", "10-K", "8-K"]).head(5))
PY
    ;;
  radar) cd radar; AI_ANALYSIS_ENABLED=false AI_TRANSLATION_ENABLED=false ../radar-env/bin/python -m trendradar ;;
  last30days) FROM_BROWSER=off python3.12 last30days/skills/last30days/scripts/last30days.py 'Micron DRAM NAND HBM' --auto-resolve --emit=compact ;;
  agents) exec agents/node_modules/.bin/tradingagents ;;
  cn) cd cn; exec .venv/bin/uvicorn app.main:app --host 127.0.0.1 ;;
  frontend) cd cn/frontend; exec npm run dev ;;
  qlib) qlib-env/bin/python -c 'import qlib, sys; qlib.init(provider_uri=sys.argv[1])' "${QLIB_DATA_DIR:?Set QLIB_DATA_DIR to an existing Qlib data directory}" ;;
  *) echo 'Select akshare, adata, edgar, radar, last30days, agents, cn, frontend or qlib' >&2; exit 2 ;;
esac
