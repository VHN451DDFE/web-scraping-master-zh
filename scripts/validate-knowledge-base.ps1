param(
    [string]$Path = (Join-Path $PSScriptRoot "..\references\knowledge-base.md")
)

$resolvedPath = (Resolve-Path -LiteralPath $Path).Path
$lines = Get-Content -LiteralPath $resolvedPath -Encoding UTF8
$errors = [System.Collections.Generic.List[string]]::new()
$insideFence = $false
$fenceLanguage = $null
$fenceStart = 0
$fenceContentLines = 0
$h1Count = 0
$h2Names = [System.Collections.Generic.List[string]]::new()
$blankRun = 0

for ($index = 0; $index -lt $lines.Count; $index++) {
    $lineNumber = $index + 1
    $line = $lines[$index]
    $trimmed = $line.Trim()

    if ($line -match '[\x00-\x08\x0B\x0C\x0E-\x1F]') {
        $errors.Add("L${lineNumber}: contains an invalid control character")
    }

    if ($trimmed -eq '') {
        $blankRun++
        if ($blankRun -gt 1) {
            $errors.Add("L${lineNumber}: more than one consecutive blank line")
        }
    } else {
        $blankRun = 0
    }

    if ($trimmed -match '^```(.*)$') {
        $suffix = $Matches[1]
        if (-not $insideFence) {
            if ([string]::IsNullOrWhiteSpace($suffix)) {
                $errors.Add("L${lineNumber}: fenced block requires a language; use text for diagrams")
            }
            $insideFence = $true
            $fenceLanguage = $suffix
            $fenceStart = $lineNumber
            $fenceContentLines = 0
        } else {
            if (-not [string]::IsNullOrWhiteSpace($suffix)) {
                $errors.Add("L${lineNumber}: closing fence must not include a language")
            }
            if ($fenceContentLines -eq 0) {
                $errors.Add("L${fenceStart}: empty fenced block")
            }
            $insideFence = $false
            $fenceLanguage = $null
        }
        continue
    }

    if ($insideFence) {
        $fenceContentLines++
        continue
    }

    if ($trimmed -eq '`' -or $trimmed -match '^`(?:python|bash|javascript|yaml|dockerfile)$') {
        $errors.Add("L${lineNumber}: single-backtick fence detected")
    }

    if ($line -match '^# ') {
        $h1Count++
    } elseif ($line -match '^## (.+)$') {
        $h2Names.Add($Matches[1])
    }
}

if ($insideFence) {
    $errors.Add("L${fenceStart}: unclosed fenced block (language: $fenceLanguage)")
}

if ($h1Count -ne 1) {
    $errors.Add("document must contain exactly one H1; found $h1Count")
}

$duplicates = $h2Names | Group-Object | Where-Object Count -gt 1
foreach ($duplicate in $duplicates) {
    $errors.Add("duplicate H2: $($duplicate.Name)")
}

if ($errors.Count -gt 0) {
    Write-Host "FAIL: $resolvedPath" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  $_" }
    exit 1
}

Write-Host "PASS: $resolvedPath" -ForegroundColor Green
Write-Host "  lines=$($lines.Count), h2=$($h2Names.Count)"
