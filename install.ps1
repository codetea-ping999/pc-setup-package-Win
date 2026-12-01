[CmdletBinding()]
param(
    [ValidateSet('base', 'dev', 'cloud', 'security', 'ai', 'shell', 'all')]
    [string[]] $Profile = @('base'),

    [ValidateSet('minimal', 'fullstack', 'ai-lab')]
    [string] $Preset,

    [switch] $DryRun,
    [switch] $AcceptAgreements,
    [switch] $List
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$availableProfiles = @('base', 'dev', 'cloud', 'security', 'ai', 'shell')
if ($Preset -and $PSBoundParameters.ContainsKey('Profile')) {
    throw 'Specify either -Preset or -Profile, not both.'
}

$selectedProfiles = if ($Preset) {
    switch ($Preset) {
        'minimal' { @('base') }
        'fullstack' { @('base', 'dev', 'cloud', 'shell') }
        'ai-lab' { @('base', 'dev', 'ai', 'security', 'shell') }
    }
} elseif ($Profile -contains 'all') { $availableProfiles } else { $Profile }
$ids = New-Object System.Collections.Generic.List[string]
$seen = @{}

foreach ($name in $selectedProfiles) {
    $path = Join-Path $PSScriptRoot "packages/$name.txt"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing manifest: $path"
    }

    foreach ($rawLine in Get-Content -LiteralPath $path -Encoding UTF8) {
        $id = $rawLine.Trim()
        if (-not $id -or $id.StartsWith('#')) { continue }
        if ($id -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') {
            throw "Invalid winget ID '$id' in $path"
        }
        if (-not $seen.ContainsKey($id)) {
            $seen[$id] = $true
            $ids.Add($id)
        }
    }
}

Write-Host "Profiles: $($selectedProfiles -join ', ')"
Write-Host "Packages: $($ids.Count)"

if ($List) {
    foreach ($id in $ids) { Write-Host $id }
    exit 0
}

if ($DryRun) {
    foreach ($id in $ids) {
        Write-Host "[DRY RUN] winget install --id $id --exact --source winget"
    }
    exit 0
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget was not found. Install or update Microsoft App Installer, then retry.'
}

# winget exit codes that mean "already satisfied" rather than failure:
#   0x8A15002B  UPDATE_NOT_APPLICABLE ("No applicable update found")
#   0x8A150061  PACKAGE_ALREADY_INSTALLED
$alreadySatisfied = @(-1978335189, -1978335135)

$failed = New-Object System.Collections.Generic.List[string]
foreach ($id in $ids) {
    Write-Host "`nInstalling $id ..."
    $wingetArgs = @('install', '--id', $id, '--exact', '--source', 'winget')
    if ($AcceptAgreements) {
        $wingetArgs += @('--accept-package-agreements', '--accept-source-agreements')
    }

    & winget @wingetArgs
    if ($alreadySatisfied -contains $LASTEXITCODE) {
        Write-Host "Already installed and current: $id"
    }
    elseif ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed: $id (exit code $LASTEXITCODE)"
        $failed.Add($id)
    }
}

if ($failed.Count -gt 0) {
    Write-Error "Failed packages: $($failed -join ', ')" -ErrorAction Continue
    exit 1
}

Write-Host 'Setup completed.'
