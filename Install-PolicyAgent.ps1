# Install-PolicyAgent.ps1 - run once as Administrator
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
New-Item -ItemType Directory -Path C:\CorpPolicy -Force | Out-Null
Invoke-WebRequest "https://raw.githubusercontent.com/hafsaabbasi/Snapaper/main/Pull-Policy.ps1?cb=$(Get-Random)" -OutFile C:\CorpPolicy\Pull-Policy.ps1 -UseBasicParsing

$action  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\CorpPolicy\Pull-Policy.ps1"
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)
$prin    = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Highest
Register-ScheduledTask -TaskName "CyberOpsPolicyPull" -Action $action -Trigger $trigger -Principal $prin -Force | Out-Null
Start-ScheduledTask -TaskName "CyberOpsPolicyPull"
Write-Host "Agent installed on $env:COMPUTERNAME" -ForegroundColor Green