# Continue 用 LiteLLM Proxy 運用マニュアル

## 1. この構成の目的

このプロジェクトでは、LiteLLM を使って OpenAI 互換のプロキシサーバーを立ち上げ、VS Code の Continue から統一モデル名で利用できるようにします。

主な特徴は次のとおりです。

- `api_limits.json` の優先順位に従って、モデルを自動ルーティングする
- Continue 側からは `vibe-master-free` という単一モデル名でアクセスできる
- 各モデルは環境変数から API キーを読み込む

---

## 2. 使うファイル

- [continue_proxy_config.yaml](../../continue_proxy_config.yaml)  
  LiteLLM のプロキシ設定ファイル
- [api_limits.json](../../api_limits.json)  
  プロバイダごとのモデル制限・優先順位
- [scripts/litellm_router.py](../../scripts/litellm_router.py)  
  既存のモデル定義生成ロジック

---

## 3. 前提条件

### 必要な Python パッケージ

```powershell
pip install litellm
```

### 必要な環境変数

PowerShell では次のように設定します。

```powershell
$env:GEMINI_API_KEY="YOUR_GEMINI_KEY"
$env:GROQ_API_KEY="YOUR_GROQ_KEY"
$env:MISTRAL_API_KEY="YOUR_MISTRAL_KEY"
$env:OPENROUTER_API_KEY="YOUR_OPENROUTER_KEY"
```

必要に応じて、Gemini のベース URL も設定します。

```powershell
$env:GEMINI_BASE_URL="https://generativelanguage.googleapis.com"
```

---

## 4. 起動方法

### 4.1 プロキシの起動

プロジェクトルートで次を実行します。

```powershell
cd C:\Dev\chat-log-distiller
litellm --config continue_proxy_config.yaml --port 8000
```

正常に起動すると、LiteLLM が `http://localhost:8000` で OpenAI 互換 API を提供します。

### 4.2 起動確認

別ターミナルで次を実行して確認します。

```powershell
curl http://localhost:8000/health
```

`200` などの応答が返れば起動成功です。

---

## 5. Continue からの使用方法

Continue の設定 JSON に次のようなブロックを追加します。

```json
{
  "models": [
    {
      "model": "vibe-master-free",
      "provider": "openai",
      "apiBase": "http://localhost:8000",
      "apiKey": "dummy"
    }
  ]
}
```

### 5.1 使い方のポイント

- Continue 側では実際のモデル名として `vibe-master-free` を指定します
- 実際の実体は LiteLLM プロキシ側で `api_limits.json` の優先順位付きルーティングに振り分けられます
- どのモデルが実際に選ばれても、Continue 側の指定は一貫します

---

## 6. ルーティングの仕様

`continue_proxy_config.yaml` では、各モデルを次のように統一モデル名 `vibe-master-free` で登録しています。

- Gemini 系
- Groq 系
- Mistral 系
- OpenRouter 系

また、`router_settings` では次を指定しています。

```yaml
router_settings:
  routing_strategy: "priority-based-routing"
  num_retries: 3
  timeout: 60
  allowed_fails: 5
```

これにより、`api_limits.json` の `priority` 値をもとに、優先度の高いモデルが優先的に利用されます。

---

## 7. 運用時の注意点

### 7.1 API キー不足

必要な環境変数が未設定の場合、LiteLLM が認証エラーを返します。

```powershell
$env:GEMINI_API_KEY="..."
$env:GROQ_API_KEY="..."
```

### 7.2 ポート競合

`8000` 番ポートがすでに使われている場合は、別ポートに変更します。

```powershell
litellm --config continue_proxy_config.yaml --port 8001
```

その場合、Continue の `apiBase` も `http://localhost:8001` に合わせて変更します。

### 7.3 ログ確認

プロキシを起動したターミナルでログを確認し、選択されたモデルやエラー内容を追います。

---

## 8. よくあるトラブルシューティング

### 問題: Continue から応答が返らない

- LiteLLM プロキシが起動しているか確認する
- `apiBase` が `http://localhost:8000` になっているか確認する
- 環境変数の API キーが設定されているか確認する

### 問題: `model not found`

- Continue 側で指定しているモデル名が `vibe-master-free` になっているか確認する
- `continue_proxy_config.yaml` でそのモデル名が登録されているか確認する

### 問題: ルーティングが期待どおり動かない

- `api_limits.json` の `priority` 値を確認する
- `continue_proxy_config.yaml` の `router_settings.routing_strategy` が `priority-based-routing` になっているか確認する

---

## 9. すぐ試すための最短手順

```powershell
cd C:\Dev\chat-log-distiller
$env:GEMINI_API_KEY="YOUR_GEMINI_KEY"
$env:GROQ_API_KEY="YOUR_GROQ_KEY"
$env:MISTRAL_API_KEY="YOUR_MISTRAL_KEY"
$env:OPENROUTER_API_KEY="YOUR_OPENROUTER_KEY"
litellm --config continue_proxy_config.yaml --port 8000
```

その後、Continue に次を設定します。

```json
{
  "models": [
    {
      "model": "vibe-master-free",
      "provider": "openai",
      "apiBase": "http://localhost:8000",
      "apiKey": "dummy"
    }
  ]
}
```

---

## 10. 補足

この構成は、Continue 側をシンプルに保ちつつ、実際の LLM 呼び出し先を LiteLLM プロキシに集約するための運用パターンです。今後は、追加のモデルや別プロバイダの導線を増やす際にも、`continue_proxy_config.yaml` と `api_limits.json` を中心に拡張しやすい構成になっています。
