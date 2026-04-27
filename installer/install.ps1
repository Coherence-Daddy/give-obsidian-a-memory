# Claude x Ollama Brain - one-click installer (Windows / PowerShell)
# Invoked by install.bat. Requires Windows 10+ with winget.

$ErrorActionPreference = 'Stop'
$ScriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$TemplateDir = Join-Path $ScriptDir 'vault-template'

function Banner($t) { Write-Host "`n--- $t ---" -ForegroundColor DarkYellow }
function OK($t)     { Write-Host "  OK   $t"   -ForegroundColor Green }
function Info($t)   { Write-Host "  ->   $t"   -ForegroundColor Cyan }
function Muted($t)  { Write-Host "  $t"        -ForegroundColor DarkGray }
function Ask($t)    { Write-Host ""; Write-Host "?  $t " -NoNewline -ForegroundColor DarkYellow }

Clear-Host
@"

   ██████╗  ██████╗  █████╗ ██╗███╗   ██╗
   ██╔══██╗██╔════╝ ██╔══██╗██║████╗  ██║
   ██████╔╝██║  ███╗███████║██║██╔██╗ ██║
   ██╔══██╗██║   ██║██╔══██║██║██║╚██╗██║
   ██████╔╝╚██████╔╝██║  ██║██║██║ ╚████║
   ╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝

   Claude x Ollama x Obsidian - local memory installer

"@ | Write-Host -ForegroundColor DarkYellow

if (-not (Test-Path $TemplateDir)) {
    Write-Host "Error: vault-template\ not found next to this script." -ForegroundColor Red
    exit 1
}

Banner "Step 1 - Checking dependencies"

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget is required (Windows 10 1709+ or Windows 11)." -ForegroundColor Red
    Write-Host "Install 'App Installer' from the Microsoft Store, then re-run." -ForegroundColor Red
    exit 1
}
OK "winget is available"

function Ensure-Pkg($id, $name) {
    $installed = winget list --id $id --exact 2>$null | Select-String $id
    if ($installed) {
        OK "$name is installed"
    } else {
        Info "Installing $name..."
        winget install --id $id --exact --accept-source-agreements --accept-package-agreements --silent
    }
}

Ensure-Pkg 'Anthropic.Claude'  'Claude Desktop'
Ensure-Pkg 'Obsidian.Obsidian' 'Obsidian'
Ensure-Pkg 'Ollama.Ollama'     'Ollama'

Banner "Step 2 - Starting Ollama and pulling models"

$OllamaExe = "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe"
if (-not (Test-Path $OllamaExe)) { $OllamaExe = (Get-Command ollama -ErrorAction SilentlyContinue).Source }
if (-not $OllamaExe) {
    Muted "Ollama just installed - opening a new shell may be required for PATH."
    $OllamaExe = "ollama"
}

try {
    $null = Invoke-WebRequest http://localhost:11434/api/tags -UseBasicParsing -TimeoutSec 2
    OK "Ollama is running"
} catch {
    Info "Starting Ollama..."
    Start-Process -FilePath $OllamaExe -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep 4
    OK "Ollama started"
}

foreach ($model in @('llama3.1','nomic-embed-text')) {
    $list = & $OllamaExe list 2>$null
    if ($list -match $model) {
        OK "Model '$model' already pulled"
    } else {
        Info "Pulling model '$model' (can take a few minutes)..."
        & $OllamaExe pull $model
    }
}

Banner "Step 3 - Creating your vault"

$DefaultVault = Join-Path $env:USERPROFILE 'Documents\Obsidian Vault\Brain'
Ask "Where should your Brain vault live? [$DefaultVault]"
$VaultPath = Read-Host
if ([string]::IsNullOrWhiteSpace($VaultPath)) { $VaultPath = $DefaultVault }

if (Test-Path $VaultPath) {
    Ask "Vault already exists at $VaultPath. Overwrite? (y/N)"
    $confirm = Read-Host
    if ($confirm -eq 'y' -or $confirm -eq 'Y') {
        Remove-Item -Recurse -Force $VaultPath
        New-Item -ItemType Directory -Path $VaultPath | Out-Null
        Copy-Item -Recurse -Force "$TemplateDir\*" $VaultPath
        OK "Vault created at $VaultPath"
    } else {
        Muted "Skipping vault creation."
    }
} else {
    New-Item -ItemType Directory -Path $VaultPath -Force | Out-Null
    Copy-Item -Recurse -Force "$TemplateDir\*" $VaultPath
    OK "Vault created at $VaultPath"
}

Banner "Step 4 - Wiring Claude Desktop to the vault"

$ClaudeCfgDir = Join-Path $env:APPDATA 'Claude'
$ClaudeCfg    = Join-Path $ClaudeCfgDir 'claude_desktop_config.json'
New-Item -ItemType Directory -Path $ClaudeCfgDir -Force | Out-Null

if (Test-Path $ClaudeCfg) {
    $stamp = [int][double]::Parse((Get-Date -UFormat %s))
    Copy-Item $ClaudeCfg "$ClaudeCfg.backup-$stamp"
    OK "Backed up existing config"
}

$VaultEsc = $VaultPath -replace '\\','\\'
@"
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "$VaultEsc"
      ]
    }
  }
}
"@ | Set-Content -Path $ClaudeCfg -Encoding UTF8
OK "Claude Desktop configured to read your vault"
Muted "Config: $ClaudeCfg"

Banner "Step 5 - Opening everything"

$ObsidianExe = "$env:LOCALAPPDATA\Obsidian\Obsidian.exe"
if (Test-Path $ObsidianExe) {
    Start-Process $ObsidianExe -ArgumentList "obsidian://open?path=$([uri]::EscapeDataString($VaultPath))"
} else {
    Muted "Open Obsidian manually -> Open folder as vault -> $VaultPath"
}

$ClaudeExe = "$env:LOCALAPPDATA\AnthropicClaude\Claude.exe"
if (Test-Path $ClaudeExe) {
    Start-Process $ClaudeExe
} else {
    Muted "Open Claude Desktop manually."
}

Banner "All done"

@"

  Your Brain is live.

  What just happened
    * Installed Claude Desktop, Obsidian, and Ollama
    * Pulled the local models (llama3.1, nomic-embed-text)
    * Created a fresh vault at: $VaultPath
    * Wired Claude Desktop to read it via MCP

  Try it
    1. Obsidian opened your new vault - click 'Welcome'
    2. Open 'Tools/Ask Brain' and follow the instructions
    3. Ask Claude Desktop: "What's in my Brain vault?"

"@ | Write-Host -ForegroundColor Green
