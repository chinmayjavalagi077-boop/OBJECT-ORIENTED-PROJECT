# CampusBook - start the desktop application
# Usage:  .\run.ps1              (data is read from .\data)
#         .\run.ps1 -Data C:\somewhere\else
#         .\run.ps1 -Fresh       (start again from the sample data set)

param(
    [string]$Data = "data",
    [switch]$Fresh
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if (-not (Test-Path "build\campusbook\Main.class")) {
    Write-Host "No compiled classes yet - running build.ps1 first."
    & "$PSScriptRoot\build.ps1"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if ($Fresh -and (Test-Path $Data)) {
    Write-Host "Clearing $Data so the sample data set is written again."
    Remove-Item $Data -Recurse -Force
}

& java "-Dcampusbook.data=$Data" -cp build campusbook.Main
