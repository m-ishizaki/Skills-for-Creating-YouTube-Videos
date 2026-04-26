param(
    [string]$Path = ".\\TOC.md"
)

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Output "FILE_NOT_FOUND: $Path"
    exit 1
}

$lines = Get-Content -LiteralPath $Path
$hasError = $false

for ($i = 0; $i -lt $lines.Count; $i++) {
    $lineNo = $i + 1
    $line = $lines[$i]

    if ([string]::IsNullOrWhiteSpace($line)) {
        Write-Output ("EMPTY_LINE line {0}" -f $lineNo)
        $hasError = $true
        continue
    }

    if ($line -match '^(\*\*|---|-\s|\*\s|#)') {
        Write-Output ("MARKDOWN_FORBIDDEN line {0}: {1}" -f $lineNo, $line)
        $hasError = $true
    }

    if ($line -notmatch '^\d{2}:\d{2} .+ .+$') {
        Write-Output ("FORMAT_FAIL line {0}: {1}" -f $lineNo, $line)
        $hasError = $true
        continue
    }

    $parts = $line -split ' ', 3
    $titleAndBody = $parts[1] + $parts[2]
    if ($titleAndBody.Length -gt 60) {
        Write-Output ("LEN_FAIL line {0} len={1}: {2}" -f $lineNo, $titleAndBody.Length, $line)
        $hasError = $true
    }

    if ($line -match '[A-Za-z0-9#\+\.\-/][ぁ-んァ-ン一-龥]') {
        Write-Output ("SPACING_FAIL_EN_JA line {0}: {1}" -f $lineNo, $line)
        $hasError = $true
    }

    if ($line -match '[ぁ-んァ-ン一-龥][A-Za-z0-9#\+\.\-/]') {
        Write-Output ("SPACING_FAIL_JA_EN line {0}: {1}" -f $lineNo, $line)
        $hasError = $true
    }

    if ($line -match '[A-Za-z0-9]\s+\.\s+[A-Za-z0-9]') {
        Write-Output ("DOT_SPACING_FAIL line {0}: {1}" -f $lineNo, $line)
        $hasError = $true
    }
}

if ($hasError) {
    Write-Output "TOC_VALIDATION_FAILED"
    exit 1
}

Write-Output "TOC_VALIDATION_PASSED"
exit 0
