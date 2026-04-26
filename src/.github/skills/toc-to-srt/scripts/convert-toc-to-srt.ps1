param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $false)]
    [string]$OutputPath,

    [Parameter(Mandatory = $false)]
    [int]$DurationSeconds = 5,

    [Parameter(Mandatory = $false)]
    [switch]$SkipValidation
)

if (-not (Test-Path -LiteralPath $InputPath)) {
    throw "Input file not found: $InputPath"
}

if (-not $OutputPath) {
    $resolvedInput = Resolve-Path -LiteralPath $InputPath
    $inputItem = Get-Item -LiteralPath $resolvedInput.ProviderPath
    $OutputPath = [System.IO.Path]::ChangeExtension($inputItem.FullName, ".srt")
}

if ($DurationSeconds -le 0) {
    throw "DurationSeconds must be greater than zero."
}

$workspaceRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$validatorPath = Join-Path $workspaceRoot "scripts\validate_toc.ps1"

if (-not $SkipValidation -and (Test-Path -LiteralPath $validatorPath)) {
    $validationOutput = & $validatorPath -Path $InputPath 2>&1
    if ($LASTEXITCODE -ne 0) {
        $message = ($validationOutput | Out-String).Trim()
        throw "TOC validation failed.`n$message"
    }
}

$lines = Get-Content -LiteralPath $InputPath
$blocks = New-Object System.Collections.Generic.List[string]
$index = 1

foreach ($line in $lines) {
    if ([string]::IsNullOrWhiteSpace($line)) {
        continue
    }

    if ($line -notmatch '^(\d{2}):(\d{2})\s+(.+)$') {
        throw "Unsupported TOC line format: $line"
    }

    $start = [TimeSpan]::FromMinutes([int]$matches[1]) + [TimeSpan]::FromSeconds([int]$matches[2])
    $end = $start + [TimeSpan]::FromSeconds($DurationSeconds)
    $text = $matches[3]

    $startText = "{0:D2}:{1:D2}:{2:D2},{3:D3}" -f [int]$start.Hours, [int]$start.Minutes, [int]$start.Seconds, [int]$start.Milliseconds
    $endText = "{0:D2}:{1:D2}:{2:D2},{3:D3}" -f [int]$end.Hours, [int]$end.Minutes, [int]$end.Seconds, [int]$end.Milliseconds

    $blocks.Add([string]$index)
    $blocks.Add("$startText --> $endText")
    $blocks.Add($text)
    $blocks.Add("")
    $index++
}

[System.IO.File]::WriteAllLines($OutputPath, $blocks, [System.Text.UTF8Encoding]::new($false))

Write-Host "Generated SRT: $OutputPath"
Write-Host "Cue count: $($index - 1)"
Write-Host "Duration per cue: $DurationSeconds seconds"