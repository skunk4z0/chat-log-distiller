<!-- BEGIN agent-rules COMMON -->
> 共通ルールの正本: GitHub skunk4z0/agent-rules（ローカル: ~/Dev/agent-rules）
> 絶対禁止: Google Places API / 有料APIの無断実行 / force push・reset --hard / 秘密情報のコミット
> このファイルは repo 固有の事実のみ。共通ルールを緩める方向には上書きしない
<!-- END agent-rules COMMON -->

# AGENTS.md

本リポジトリ（`chat-log-distiller`）で opencode / AI エージェントが作業する際のルールです。

## Environment & platform quirks

- 開発環境は WSL に移行済み（2026-09-16）。実体は `/home/dai/Dev/chat-log-distiller`（Windows からは `\\wsl.localhost\Ubuntu\home\dai\Dev\chat-log-distiller`）。旧 `C:\Dev\chat-log-distiller` は使わない。
- シェルは **bash (WSL)**（Windows PowerShell ではない）。here-document（`<<'EOF'`）が使える。
- 改行コードは **LF** を維持する（`core.autocrlf=false`）。**編集は WSL 側で完結させる。**
- Python / Node コマンドは **WSL 内**で実行する。Windows シェルから UNC パス経由で実行しない。
- 秘密情報（`.env`、APIキー）はコミットしない。

## WSL 移行メモ（2026-09-17・要修正 / 2026-12-14 に再検証）

移行前は Windows ネイティブ前提のため、WSL では以下が動作しない。**2026-12-14 に再検証し、4件とも未解消**。
この repo で作業を始めたら、まずここを直す（推測で「直っている」と書かない）。

1. **`.venv` が Windows ネイティブのまま（最重要）** — `.venv/bin/python` が無く `Lib/` と `Scripts/*.exe` 構成。`rm -rf .venv && uv venv --python 3.13 .venv && uv pip install -r requirements.txt` で作り直す
2. **`.env:34` の `OBSIDIAN_VAULT_PATH` が Windows 形式** — `/mnt/c/Users/daiya/Documents/Obsidian_Vault` に変える
3. **`scripts/import_and_run.py:28` の `DEFAULT_RAW_DIR` が Windows 形式** — `/mnt/c/...` に変える
4. **入力先 `300_Resources/AI_Logs/01_Raw/` が存在しない**（2026-12-14 時点も無し）— 入力先を決めてから実行する
5. `start-vibe-proxy.ps1` は Windows 専用。拡張子なしの `start-vibe-proxy`（bash）は .venv 再作成後に使える

## 参照

- `README.md`
- `requirements.txt`
