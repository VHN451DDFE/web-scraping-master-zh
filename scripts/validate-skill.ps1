$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$requiredFiles = @(
    "SKILL.md",
    "AGENTS.md",
    "README.md",
    "LICENSE",
    "CHANGELOG.md",
    "CONTRIBUTING.md",
    "agents/openai.yaml",
    "references/knowledge-base.md",
    "references/sources-zh.md",
    "scripts/validate-knowledge-base.ps1"
)

$errors = [System.Collections.Generic.List[string]]::new()

foreach ($relativePath in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $relativePath) -PathType Leaf)) {
        $errors.Add("Missing required file: $relativePath")
    }
}

foreach ($relativePath in @("SKILL.md", "AGENTS.md", "README.md", "CONTRIBUTING.md")) {
    $path = Join-Path $repoRoot $relativePath
    if (Test-Path -LiteralPath $path) {
        $text = Get-Content -Raw -Encoding UTF8 $path
        if ($text -match 'D:\\Notes folder\\|C:\\Users\\') {
            $errors.Add("$relativePath contains a machine-specific absolute path")
        }
    }
}

$skillText = Get-Content -Raw -Encoding UTF8 (Join-Path $repoRoot "SKILL.md")
if (-not $skillText.StartsWith("---")) {
    $errors.Add("SKILL.md must start with YAML front matter")
}

if ($errors.Count -gt 0) {
    Write-Host "FAIL: $repoRoot" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  $_" }
    exit 1
}

Write-Host "PASS: $repoRoot" -ForegroundColor Green
Write-Host "  required files=$($requiredFiles.Count)"
