# start-vibe-proxy.ps1 - Start LiteLLM Proxy (PowerShell)
#
# Usage:
#   cd C:\Dev\chat-log-distiller
#   .\start-vibe-proxy.ps1
#
# Loads .env, maps GOOGLE_API_KEY -> GEMINI_API_KEY if needed,
# then starts litellm on port 8000.

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigFile = Join-Path $ScriptDir "continue_proxy_config.yaml"
$EnvFile = Join-Path $ScriptDir ".env"
$Port = 8000

function Import-DotEnv {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        Write-Warning ".env not found: $Path"
        return
    }
    Get-Content $Path | ForEach-Object {
        $line = $_.Trim()
        if (-not $line -or $line.StartsWith("#")) { return }
        $idx = $line.IndexOf("=")
        if ($idx -lt 1) { return }
        $key = $line.Substring(0, $idx).Trim()
        $value = $line.Substring($idx + 1).Trim()
        if (
            ($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))
        ) {
            $value = $value.Substring(1, $value.Length - 2)
        }
        [Environment]::SetEnvironmentVariable($key, $value, "Process")
    }
}

Write-Host "Starting Vibe Proxy (LiteLLM)..."
Write-Host "Config: $ConfigFile"

if (-not (Test-Path $ConfigFile)) {
    Write-Error "continue_proxy_config.yaml not found"
    exit 1
}

Import-DotEnv -Path $EnvFile

if (-not $env:GEMINI_API_KEY -and $env:GOOGLE_API_KEY) {
    $env:GEMINI_API_KEY = $env:GOOGLE_API_KEY
    Write-Host "Mapped GOOGLE_API_KEY -> GEMINI_API_KEY"
}

if (-not $env:CLOUDFLARE_API_KEY -and $env:CLOUDFLARE_WORKERS_AI_API_KEY) {
    $env:CLOUDFLARE_API_KEY = $env:CLOUDFLARE_WORKERS_AI_API_KEY
    Write-Host "Mapped CLOUDFLARE_WORKERS_AI_API_KEY -> CLOUDFLARE_API_KEY"
}

if (-not $env:CLOUDFLARE_ACCOUNT_ID -and $env:CLOUDFLARE_WORKERS_AI_ACCOUNT_ID) {
    $env:CLOUDFLARE_ACCOUNT_ID = $env:CLOUDFLARE_WORKERS_AI_ACCOUNT_ID
    Write-Host "Mapped CLOUDFLARE_WORKERS_AI_ACCOUNT_ID -> CLOUDFLARE_ACCOUNT_ID"
}

if (-not $env:GEMINI_API_KEY -and -not $env:GOOGLE_API_KEY) {
    Write-Warning "GEMINI_API_KEY / GOOGLE_API_KEY is not set"
}

$VenvLiteLlm = Join-Path $ScriptDir ".venv\Scripts\litellm.exe"
$LiteLlmCmd = $null
if (Test-Path $VenvLiteLlm) {
    $LiteLlmCmd = $VenvLiteLlm
} else {
    $cmd = Get-Command litellm -ErrorAction SilentlyContinue
    if ($cmd) { $LiteLlmCmd = $cmd.Source }
}

if (-not $LiteLlmCmd) {
    Write-Error @"
litellm CLI not found.
Install into the project venv:
  .\.venv\Scripts\python.exe -m pip install 'litellm[proxy]'
"@
    exit 1
}

# continue_proxy_config.yaml is UTF-8 (JP comments). Without this,
# Windows opens it as cp932 and litellm crashes with UnicodeDecodeError.
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"

Write-Host "Using: $LiteLlmCmd"
Write-Host "Endpoint: http://127.0.0.1:$Port"
Write-Host "Model: vibe-master-free"
Write-Host "Press Ctrl+C to stop"
Write-Host ""

$env:LITELLM_LOG = "DEBUG"

& $LiteLlmCmd `
  --config $ConfigFile `
  --port $Port `
  --detailed_debug
