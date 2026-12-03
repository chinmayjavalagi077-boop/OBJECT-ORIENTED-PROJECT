# CampusBook - serve the web version on localhost
# Usage:  .\serve.ps1                 (http://localhost:8080)
#         .\serve.ps1 -Port 9000
#         .\serve.ps1 -Data C:\somewhere\else
#         .\serve.ps1 -Fresh          (start again from the sample data set)
#         .\serve.ps1 -NoBrowser      (do not open a browser window)

param(
    [int]$Port = 8080,
    [string]$Data = "data",
    [switch]$Fresh,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if (-not (Test-Path "build\campusbook\web\WebServer.class")) {
    Write-Host "No compiled classes yet - running build.ps1 first."
    & "$PSScriptRoot\build.ps1"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if ($Fresh -and (Test-Path $Data)) {
    Write-Host "Clearing $Data so the sample data set is written again."
    Remove-Item $Data -Recurse -Force
}

if (-not $NoBrowser) {
    Start-Job -ScriptBlock {
        param($u)
        Start-Sleep -Seconds 2
        Start-Process $u
    } -ArgumentList "http://localhost:$Port/" | Out-Null
}

& java "-Dcampusbook.data=$Data" "-Dcampusbook.port=$Port" -cp build campusbook.web.WebServer
