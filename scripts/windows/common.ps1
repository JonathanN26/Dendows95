Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Convert-ToWslPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$WindowsPath
    )

    $fullPath = [System.IO.Path]::GetFullPath($WindowsPath)
    $drive = $fullPath.Substring(0, 1).ToLowerInvariant()
    $rest = $fullPath.Substring(2).Replace('\', '/')
    if (-not $rest.StartsWith('/')) {
        $rest = '/' + $rest
    }
    return "/mnt/$drive$rest"
}

function Convert-ToBashLiteral {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    $singleQuoteLiteral = "'" + '"' + "'" + '"' + "'"
    return "'" + $Value.Replace("'", $singleQuoteLiteral) + "'"
}

function Get-WslDistroName {
    param(
        [string]$PreferredDistro
    )

    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
        throw 'WSL is not installed or not available in PATH.'
    }

    if ($PreferredDistro) {
        return $PreferredDistro
    }

    $rawDistroOutput = & wsl.exe -l -q 2>$null
    $distros = @($rawDistroOutput | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($distros.Count -eq 0) {
        throw 'No WSL distributions were found. Install Ubuntu or Debian in WSL first.'
    }

    foreach ($candidate in @('Ubuntu', 'Ubuntu-24.04', 'Ubuntu-22.04', 'Debian')) {
        if ($distros -contains $candidate) {
            return $candidate
        }
    }

    return $distros[0]
}

function Invoke-WslRootScript {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Distro,
        [Parameter(Mandatory = $true)]
        [string]$WorkingDirectory,
        [Parameter(Mandatory = $true)]
        [string]$ScriptPath,
        [string[]]$EnvironmentAssignments = @()
    )

    $wslWorkingDirectory = Convert-ToWslPath -WindowsPath $WorkingDirectory
    $wslScriptPath = Convert-ToWslPath -WindowsPath $ScriptPath
    $envPrefix = ''
    if ($EnvironmentAssignments.Count -gt 0) {
        $quotedAssignments = foreach ($assignment in $EnvironmentAssignments) {
            $parts = $assignment -split '=', 2
            if ($parts.Count -ne 2) {
                throw "Invalid environment assignment: $assignment"
            }

            "{0}={1}" -f $parts[0], (Convert-ToBashLiteral -Value $parts[1])
        }

        $envPrefix = ($quotedAssignments -join ' ') + ' '
    }

    $quotedWorkingDirectory = Convert-ToBashLiteral -Value $wslWorkingDirectory
    $quotedScriptPath = Convert-ToBashLiteral -Value $wslScriptPath
    $bashCommand = "cd $quotedWorkingDirectory && ${envPrefix}bash $quotedScriptPath"
    Invoke-WslRootCommand -Distro $Distro -BashCommand $bashCommand
}

function Invoke-WslRootCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Distro,
        [Parameter(Mandatory = $true)]
        [string]$BashCommand
    )

    $wslPath = (Get-Command wsl.exe -ErrorAction Stop).Source
    $process = Start-Process -FilePath $wslPath `
        -ArgumentList @('-d', $Distro, '-u', 'root', '--', 'bash', '-lc', $BashCommand) `
        -NoNewWindow `
        -Wait `
        -PassThru
    if ($process.ExitCode -ne 0) {
        throw "WSL command failed with exit code $($process.ExitCode)"
    }
}
