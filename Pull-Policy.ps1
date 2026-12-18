# Pull-Policy.ps1 - runs every minute on each client
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$url  = "https://raw.githubusercontent.com/hafsaabbasi/Snapaper/main/Set-ClientPolicy.ps1"
$dest = "C:\CorpPolicy\Set-ClientPolicy.ps1"
Invoke-WebRequest -Uri "$url?cb=$(Get-Random)" -OutFile $dest -UseBasicParsing
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dest