# Pull-Policy.ps1 - runs every minute on each client
$ErrorActionPreference = "Stop"
$Base = "C:\CorpPolicy"
$Log  = "$Base\policy.log"
New-Item -ItemType Directory -Path $Base -Force | Out-Null
function Log($m){ "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') [$env:COMPUTERNAME] $m" | Add-Content -Path $Log -ErrorAction SilentlyContinue }

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$url  = "https://raw.githubusercontent.com/hafsaabbasi/Snapaper/main/Set-ClientPolicy.ps1"
$dest = "$Base\Set-ClientPolicy.ps1"
$tmp  = "$Base\Set-ClientPolicy.tmp"

try {
  Invoke-WebRequest -Uri "${url}?cb=$(Get-Random)" -OutFile $tmp -UseBasicParsing -TimeoutSec 60
  Move-Item $tmp $dest -Force
} catch {
  Log "PULL FAILED: $($_.Exception.Message)"
}

if (Test-Path $dest) {
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dest
}