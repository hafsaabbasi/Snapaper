# Set-ClientPolicy.ps1 - CyberOps Route 1 policy
$PolicyVersion = "v1"
$Base    = "C:\CorpPolicy"
$Log     = "$Base\policy.log"
$WallUrl = "https://raw.githubusercontent.com/hafsaabbasi/Snapaper/main/Wallpaper.jpg"
New-Item -ItemType Directory -Path $Base -Force | Out-Null
function Log($m){ "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') [$env:COMPUTERNAME] $m" | Add-Content $Log }

Log "Policy $PolicyVersion started"

# (a) Wallpaper
try {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $img = "$Base\wallpaper.jpg"
  Invoke-WebRequest -Uri "$WallUrl?cb=$(Get-Random)" -OutFile $img -UseBasicParsing
  Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name Wallpaper -Value $img
  Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name WallpaperStyle -Value "10"
  Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name TileWallpaper -Value "0"
  if (-not ([System.Management.Automation.PSTypeName]'Wall').Type) {
    Add-Type @"
using System.Runtime.InteropServices;
public class Wall { [DllImport("user32.dll", CharSet=CharSet.Auto)]
  public static extern int SystemParametersInfo(int a,int b,string c,int d); }
"@
  }
  [Wall]::SystemParametersInfo(20,0,$img,3) | Out-Null
  Log "Wallpaper applied"
} catch { Log "Wallpaper FAILED: $_" }

# (b) Local user + groups
try {
  if (-not (Get-LocalUser -Name "LabAdmin" -ErrorAction SilentlyContinue)) {
    $pw = ConvertTo-SecureString "Lab@Admin123!" -AsPlainText -Force
    New-LocalUser -Name "LabAdmin" -Password $pw -FullName "Lab Administrator" `
      -Description "Created by policy $PolicyVersion" -PasswordNeverExpires | Out-Null
    Log "LabAdmin created"
  }
  Add-LocalGroupMember -Group "Administrators" -Member "LabAdmin" -ErrorAction SilentlyContinue
  Add-LocalGroupMember -Group "Remote Desktop Users" -Member "LabAdmin" -ErrorAction SilentlyContinue
  Set-LocalUser -Name "LabAdmin" -Description "Managed by policy $PolicyVersion"
  Log "LabAdmin groups set"
} catch { Log "User FAILED: $_" }

# (c) Local account policies
net accounts /minpwlen:8 /maxpwage:42 /minpwage:1 /uniquepw:5 /lockoutthreshold:5 /lockoutduration:30 /lockoutwindow:30 | Out-Null
Log "Account policy enforced"
Log "Policy $PolicyVersion finished"