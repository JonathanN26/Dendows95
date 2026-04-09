[CmdletBinding()]
param(
    [string]$Distro,
    [string]$Release = 'bookworm',
    [string]$Arch = 'amd64',
    [string]$Mirror = 'http://deb.debian.org/debian',
    [string]$VmName = 'Dendows95',
    [string]$Hostname = 'dendows95',
    [string]$BuildDir,
    [int]$DiskSizeGb = 16,
    [int]$MemoryMb = 2048,
    [int]$CpuCount = 2
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $ScriptDir 'windows/common.ps1')

$projectRoot = Split-Path -Parent $ScriptDir
$resolvedDistro = Get-WslDistroName -PreferredDistro $Distro
Write-Host "Using WSL distro: $resolvedDistro"

$windowsDistDir = Join-Path $projectRoot 'dist'
$wslWindowsDistDir = Convert-ToWslPath -WindowsPath $windowsDistDir
if ($BuildDir) {
    $wslBuildDir = $BuildDir
}
else {
    $wslBuildDir = "/var/tmp/dendows95-build/$VmName"
}
$wslArtifactDir = "$wslBuildDir/dist"

$envAssignments = @(
    "RELEASE=$Release",
    "ARCH=$Arch",
    "MIRROR=$Mirror",
    "VM_NAME=$VmName",
    "HOSTNAME=$Hostname",
    "BUILD_DIR=$wslBuildDir",
    "DIST_DIR=$wslArtifactDir",
    "DISK_SIZE_GB=$DiskSizeGb",
    "MEMORY_MB=$MemoryMb",
    "CPU_COUNT=$CpuCount"
)

Invoke-WslRootScript -Distro $resolvedDistro -WorkingDirectory $projectRoot -ScriptPath (Join-Path $projectRoot 'scripts/install-host-deps.sh')
Invoke-WslRootScript -Distro $resolvedDistro -WorkingDirectory $projectRoot -ScriptPath (Join-Path $projectRoot 'scripts/build-vmware.sh') -EnvironmentAssignments $envAssignments
$syncAssignments = @(
    "SRC_DIR=$wslArtifactDir",
    "DEST_DIR=$wslWindowsDistDir"
)
Invoke-WslRootScript -Distro $resolvedDistro -WorkingDirectory $projectRoot -ScriptPath (Join-Path $projectRoot 'scripts/sync-artifacts.sh') -EnvironmentAssignments $syncAssignments

Write-Host 'Dendows95 build completed.'
Write-Host ("Artifacts: {0}" -f $windowsDistDir)
