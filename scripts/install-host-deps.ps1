[CmdletBinding()]
param(
    [string]$Distro
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $ScriptDir 'windows/common.ps1')

$projectRoot = Split-Path -Parent $ScriptDir
$resolvedDistro = Get-WslDistroName -PreferredDistro $Distro
Write-Host "Using WSL distro: $resolvedDistro"
Invoke-WslRootScript -Distro $resolvedDistro -WorkingDirectory $projectRoot -ScriptPath (Join-Path $projectRoot 'scripts/install-host-deps.sh')
Write-Host 'Dendows95 host dependencies installed inside WSL.'
