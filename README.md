# SovereignCore 4D/5D Commerce, B2B CRM & Media Engine (`sovereigncore-commerce`)

[![CI Verification](https://github.com/Toomer1980/sovereigncore-commerce/actions/workflows/ci.yml/badge.svg)](https://github.com/Toomer1980/sovereigncore-commerce/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![Autonomous Upkeep](https://img.shields.io/badge/Autonomous_Upkeep-Active-brightgreen.svg)](https://github.com/Toomer1980)

> **118-SKU WebGL storefront automation, Stripe webhook fulfillment, Shopify Liquid themes, Printify/TikTok Shop SKU pipelines, B2B outbound CRM, and 52-week YouTube publishing.**

Part of the **Oracle Systems / SovereignCore** autonomous engineering portfolio architected by **Thomas Toomer II** (Oxford, NY).

---

## Repository Telemetry

| Metric | Value |
| :--- | :--- |
| **Deduplicated Verified Files** | `150` (`147` Python / `2` PowerShell / `0` Linux-Bash / `1` Web-GLSL / `0` Android-Termux) |
| **Core Stack** | Python 3.11+, PowerShell 5.1, Stripe API, Shopify Liquid, Printify API, YouTube API v3 |
| **Security Posture** | Automated pre-commit secret firewall (`.env`, API keys, tokens, and SQLite databases excluded by design) |
| **Quality Gate** | 100% Python AST compile-verified + PowerShell AST verified + GitHub Actions CI |
| **Last Verified Sync** | `2026-12-22 16:33:46 EST` |

## Key Python Modules

- `src/python/aura49_custom_renderer.py`
- `src/python/aura49_intake_pipeline.py`
- `src/python/autocreate_printify_codex.py`
- `src/python/b2b_auto_closer_443.py`
- `src/python/b2b_client_acquisition_engine.py`
- `src/python/b2b_funnel_analytics.py`
- `src/python/b2b_lead_verifier.py`
- `src/python/b2b_public_lead_harvester.py`
- `src/python/b2b_wave2_harvester.py`
- `src/python/b2b_wave3_multivertical_harvester.py`
- `src/python/b2b_wave4_harvester.py`
- `src/python/b2b_wave5_autoreplenish.py`
- `src/python/b2b_wave6_studio_harvester.py`
- `src/python/batch_short_factory.py`
- `src/python/build_100_streams_catalog.py`
- `src/python/check_printify_vs_tiktok_skus.py`
- `src/python/cinema_mastering_pipeline.py`
- `src/python/clean_crm_and_patch_closer.py`
- `src/python/clone_codex_to_connected_printify_shop.py`
- `src/python/codex_daily_drop_scheduler.py`
- `src/python/codex_engine.py`
- `src/python/content_visual_001.py`
- `src/python/content_visual_002.py`
- `src/python/content_visual_003.py`
- `src/python/content_visual_004.py`
- *...and 122 additional verified Python modules under `src/python/`.*

## PowerShell Automation Scripts

- `scripts/powershell/Fix-TikTokXlsx.ps1`
- `scripts/powershell/SovereignCore_Full_Fix_Render_Deploy.ps1`

## Web, Storefront & 4D/5D Shader Assets

- `web/oracle_3d_stage.html`

## Local Quick Start

```bash
git clone https://github.com/Toomer1980/sovereigncore-commerce.git
cd sovereigncore-commerce
pip install -r requirements.txt
python -m compileall .
```

1. Place required API keys in a local `.env` file (never commit `.env`).
2. Ensure **Python 3.11+** and **Ollama** (for local LLM inference) are installed.
3. Execute modules under `src/python/` or orchestration scripts under `scripts/powershell/`.

---

*Architected by **Thomas Toomer II** | [Portfolio Hub](https://github.com/Toomer1980) | [Live Storefront](https://sovereigncore-gateway.onrender.com/catalog)*
