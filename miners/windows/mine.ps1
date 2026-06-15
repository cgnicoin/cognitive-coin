#Requires -Version 5.1
<#
.SYNOPSIS
  Скачивает XMRig и майнит CGNI testnet через пул cgnicoin.com

.EXAMPLE
  .\mine.ps1 -Address "cm4iВАШ_АДРЕС_ИЗ_КОШЕЛЬКА"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Address,

    [string]$RigName = $env:COMPUTERNAME,

    [string]$Pool = "cgnicoin.com:3333",

    [int]$Threads = 0,

    [string]$XmrigVersion = "6.22.2"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$BinDir = Join-Path $Root "xmrig"
$Zip = Join-Path $env:TEMP "xmrig-$XmrigVersion-win64.zip"
$Url = "https://github.com/xmrig/xmrig/releases/download/v$XmrigVersion/xmrig-$XmrigVersion-win64.zip"

if ($Address -notmatch '^cm4i') {
    Write-Warning "Адрес testnet CGNI обычно начинается с cm4i. Проверь адрес."
}

if (-not (Test-Path $BinDir)) {
    New-Item -ItemType Directory -Path $BinDir | Out-Null
}

$Exe = Join-Path $BinDir "xmrig-$XmrigVersion\xmrig.exe"
if (-not (Test-Path $Exe)) {
    Write-Host "Скачиваю XMRig $XmrigVersion ..."
    Invoke-WebRequest -Uri $Url -OutFile $Zip -UseBasicParsing
    Expand-Archive -Path $Zip -DestinationPath $BinDir -Force
    Remove-Item $Zip -Force
}

$User = "$Address.$RigName"
$Args = @("-a", "rx/0", "-o", $Pool, "-u", $User, "-p", "x")
if ($Threads -gt 0) { $Args += @("-t", "$Threads") }

Write-Host ""
Write-Host "Пул:      $Pool"
Write-Host "Адрес:    $User"
Write-Host "Статистика: https://cgnicoin.com"
Write-Host ""
Write-Host "Старт... (Ctrl+C — стоп)"
Write-Host ""

& $Exe @Args
