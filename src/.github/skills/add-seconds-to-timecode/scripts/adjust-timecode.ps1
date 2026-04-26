param(
    [Parameter(Mandatory = $true)]
    [string]$FilePath,
    
    [Parameter(Mandatory = $false)]
    [int]$SecondsToAdd = 2
)

$content = Get-Content $FilePath
$result = @()

foreach ($line in $content) {
    if ($line -match '^(\d{2}):(\d{2})\s(.*)$') {
        $minutes = [int]$matches[1]
        $seconds = [int]$matches[2]
        $seconds += $SecondsToAdd
        
        if ($seconds -ge 60) {
            $minutes += [int]($seconds / 60)
            $seconds = $seconds % 60
        }
        
        $newTime = "{0:D2}:{1:D2}" -f $minutes, $seconds
        $result += "$newTime $($matches[3])"
    }
    else {
        $result += $line
    }
}

$result | Set-Content $FilePath
Write-Host "✓ Timecodes adjusted: +$SecondsToAdd seconds added to $FilePath"
