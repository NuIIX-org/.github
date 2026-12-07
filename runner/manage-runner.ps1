<#
.SYNOPSIS
    Manages the isolated ephemeral Docker Self-Hosted GitHub Actions Runner.

.EXAMPLE
    .\manage-runner.ps1 -Action start -Scope org -Target NuIIX-org -Gpu
    .\manage-runner.ps1 -Action start -Scope repo -Target NuIIX/T-QuantTFT -Gpu
    .\manage-runner.ps1 -Action stop
#>
[CmdletBinding()]
param(
    [ValidateSet("start", "stop", "status", "logs", "build")]
    [string]$Action = "status",

    [ValidateSet("org", "repo")]
    [string]$Scope = "org",

    [string]$Target = "NuIIX-org",

    [switch]$Gpu,

    [string]$Token = ""
)

$ErrorActionPreference = "Stop"
$RunnerDir = $PSScriptRoot
$EnvFile = Join-Path $RunnerDir ".env"

function Resolve-Token {
    param([string]$Explicit)
    if ($Explicit) { return $Explicit }
    if ($env:RUNNER_PAT) { return $env:RUNNER_PAT }
    if ($env:GH_TOKEN) { return $env:GH_TOKEN }
    $gh = Get-Command gh -ErrorAction SilentlyContinue
    if ($gh) {
        $t = (& gh auth token 2>$null)
        if ($LASTEXITCODE -eq 0 -and $t) { return $t.Trim() }
    }
    $localGh = Join-Path $env:LOCALAPPDATA "Programs\GitHub CLI\bin\gh.exe"
    if (Test-Path $localGh) {
        $t = (& $localGh auth token 2>$null)
        if ($LASTEXITCODE -eq 0 -and $t) { return $t.Trim() }
    }
    return ""
}

function Ensure-EnvFile {
    $resolved = Resolve-Token -Explicit $Token
    if (-not $resolved -and (Test-Path $EnvFile)) {
        $line = Get-Content $EnvFile | Where-Object { $_ -match '^RUNNER_PAT=.+' } | Select-Object -First 1
        if ($line) { $resolved = $line.Substring("RUNNER_PAT=".Length).Trim() }
    }
    if (-not $resolved) {
        throw "No GitHub token found. Pass -Token, set `$env:RUNNER_PAT, or run 'gh auth login'."
    }
    $labels = if ($Gpu) { "linux,x64,docker,gpu" } else { "linux,x64,docker" }
    $content = @(
        "RUNNER_SCOPE=$Scope"
        "RUNNER_TARGET=$Target"
        "RUNNER_NAME_PREFIX=nuiix-workstation"
        "RUNNER_LABELS=$labels"
        "RUNNER_GROUP=Default"
        "RUNNER_PAT=$resolved"
    ) -join "`n"
    [System.IO.File]::WriteAllText($EnvFile, $content + "`n", [System.Text.UTF8Encoding]::new($false))
    Write-Host "Updated $EnvFile (scope=$Scope, target=$Target, labels=$labels)."
}

function Ensure-DockerReady {
    $null = & docker version --format '{{.Server.Version}}' 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Docker daemon is not running. Start Docker Desktop first, then re-run manage-runner.ps1."
    }
}

$composeArgs = @("compose", "-f", (Join-Path $RunnerDir "docker-compose.yml"))
if ($Gpu) {
    $composeArgs += @("-f", (Join-Path $RunnerDir "docker-compose.gpu.yml"))
}

switch ($Action) {
    "build" {
        Ensure-DockerReady
        & docker @composeArgs build
    }
    "start" {
        Ensure-DockerReady
        Ensure-EnvFile
        & docker @composeArgs up -d --build
        Write-Host "Ephemeral runner started. View logs via: .\manage-runner.ps1 -Action logs"
    }
    "stop" {
        Ensure-DockerReady
        & docker @composeArgs down
    }
    "status" {
        Ensure-DockerReady
        & docker @composeArgs ps
    }
    "logs" {
        Ensure-DockerReady
        & docker @composeArgs logs -f --tail 100 runner
    }
}
