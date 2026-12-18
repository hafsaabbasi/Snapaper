# Install-PolicyAgent.ps1 - run once as Administrator
$ErrorActionPreference = "Stop"
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Write-Host "ERROR: Run PowerShell as Administrator." -ForegroundColor Red; return }

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
New-Item -ItemType Directory -Path C:\CorpPolicy -Force | Out-Null
Invoke-WebRequest "https://raw.githubusercontent.com/hafsaabbasi/Snapaper/main/Pull-Policy.ps1?cb=$(Get-Random)" -OutFile C:\CorpPolicy\Pull-Policy.ps1 -UseBasicParsing -TimeoutSec 60

$action   = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\CorpPolicy\Pull-Policy.ps1"
$trigger  = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1) -RepetitionDuration (New-TimeSpan -Days 365)
$prin     = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName "CyberOpsPolicyPull" -Action $action -Trigger $trigger -Principal $prin -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName "CyberOpsPolicyPull"
Write-Host "Agent installed on $env:COMPUTERNAME" -ForegroundColor Green