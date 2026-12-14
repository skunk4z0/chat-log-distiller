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

## WSL 移行メモ（2026-09-17・要修正）

移行前は Windows ネイティブ前提のため、WSL では以下が動作しない。**再開時は要修正。**

1. **`.venv` が Windows ネイティブのまま（最重要）**
   - `pyvenv.cfg`: `home = C:\Users\daiya\AppData\Local\Programs\Python\Python313` / `command = C:\Dev\chat-log-distiller\.venv`
   - 構造が `Lib/` + `Scripts/*.exe` で、`.venv/bin/python` が存在しない。`.venv/Scripts/python.exe` は `PE32+ executable for MS Windows`。
   - 対応: `.venv` を削除し WSL で再作成する（例: `uv venv --python 3.13 .venv && uv pip install -r requirements.txt`）。
2. **`.env` の Vault パスが Windows 形式**
   - `.env:34` `OBSIDIAN_VAULT_PATH=C:/Users/daiya/Documents/Obsidian_Vault`
   - 対応: `/mnt/c/Users/daiya/Documents/Obsidian_Vault` に変更（Vault は Windows 側にあり Obsidian 本体も Windows で動くため `/mnt/c` が正しい）。
3. **`scripts/import_and_run.py` の既定 raw ディレクトリが Windows 形式**
   - `scripts/import_and_run.py:28` `DEFAULT_RAW_DIR = Path(r"C:\Users\daiya\Documents\Obsidian_Vault\300_Resources\AI_Logs\01_Raw")`
   - 対応: `/mnt/c/Users/daiya/Documents/Obsidian_Vault/300_Resources/AI_Logs/01_Raw` に変更。
   - 実測（2026-09-17）: `300_Resources/AI_Logs/` は存在するが `01_Raw/` は現存しない。既定実行は失敗するため、入力先の確認も必要。
4. **`start-vibe-proxy.ps1` は PowerShell 専用**
   - ただし拡張子なしの `start-vibe-proxy` は bash スクリプトで、`litellm` を PATH から呼ぶため WSL で使える（要 `.venv` 再作成）。
   - 対応: `.venv` 再作成後 `./start-vibe-proxy` で起動確認。`.ps1` は Windows 専用として残置。

## 参照

- `README.md`
- `requirements.txt`
