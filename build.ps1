# CampusBook - compile every source file into .\build
# Usage:  .\build.ps1

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if (-not (Get-Command javac -ErrorAction SilentlyContinue)) {
    Write-Host "javac was not found on PATH. Install a JDK (17 or newer) and try again." -ForegroundColor Red
    exit 1
}

$sources = Get-ChildItem -Path "src" -Filter "*.java" -Recurse | ForEach-Object { $_.FullName }
Write-Host ("Compiling {0} source files ..." -f $sources.Count)

if (Test-Path "build") { Remove-Item "build" -Recurse -Force }
New-Item -ItemType Directory -Path "build" | Out-Null

& javac -d build @sources
if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed." -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "Build OK - classes are in .\build" -ForegroundColor Green
Write-Host "Start the app with .\run.ps1"
