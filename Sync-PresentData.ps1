 param(
    [string] $Source = 'D:\Code\framedropanalyzer\FrameDropAnalyzer\PresentData',
    [string] $Destination = 'D:\Code\PresentMonPatching\PresentMon\PresentData'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Source -PathType Container)) {
    throw "Source directory does not exist: $Source"
}

if (-not (Test-Path -LiteralPath $Destination -PathType Container)) {
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
}

# Robocopy overwrites files with the same relative path. It does not remove
# destination-only files because /MIR and /PURGE are intentionally not used.
$excludedDirectories = @(
    'x64', 'x86', 'Win32', 'Debug', 'Release', 'RelWithDebInfo', 'MinSizeRel',
    '.vs', 'ipch', 'bin', 'obj'
)
$excludedFiles = @(
    '*.suo', '*.user', '*.userosscache', '*.sln.docstates', '*.aps', '*.ncb',
    '*.opendb', '*.opensdf', '*.sdf', '*.cachefile', '*.db', '*.psess',
    '*.vsp', '*.vspx', '*.sap', '*.pdb', '*.ilk', '*.obj', '*.pch', '*.idb',
    '*.tlog', '*.lastbuildstate', '*.recipe', '*.res', '*.manifest'
)

$arguments = @(
    $Source,
    $Destination,
    '/E',
    '/COPY:DAT',
    '/DCOPY:DAT',
    '/R:2',
    '/W:1',
    '/XJ',
    '/XD'
) + $excludedDirectories + @('/XF') + $excludedFiles

& robocopy @arguments
$robocopyExitCode = $LASTEXITCODE

# Robocopy codes 0 through 7 indicate success (including copied files).
if ($robocopyExitCode -ge 8) {
    throw "Robocopy failed with exit code $robocopyExitCode."
}

Write-Host "PresentData sync completed (robocopy exit code $robocopyExitCode)."
