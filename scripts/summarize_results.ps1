<#
.SYNOPSIS
  Parse every results\<tag>\score_*.txt into a ranked benchmark table (SUMMARY.md + summary.csv).
.DESCRIPTION
  Run after batch_score.ps1 (or any time) to roll up scores. Safe to re-run; overwrites the summary.
  ASCII-only on purpose: PowerShell 5.1 mis-decodes non-ASCII in .ps1 files without a BOM.
.EXAMPLE
  .\summarize_results.ps1 -Tag gemma3-4b
  .\summarize_results.ps1 -Tag gemini-2.5-flash
#>
param([string]$Tag = "gemma3-4b")   # which results\<tag>\ folder to summarize (per-model)
$results = "C:\Users\a2021\OneDrive\Escritorio\Vibe projects workspace\PROYECTOS\ResumeScorer\results"
if ($Tag) { $results = Join-Path $results $Tag }
if (-not (Test-Path $results)) { Write-Output "No results folder: $results"; return }
$rows = @()
Get-ChildItem $results -Filter "score_*.txt" | ForEach-Object {
  $t = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
  if (-not $t) { $t = "" }
  function num($pat){ if ($t -match $pat){ [double]$Matches[1] } else { $null } }
  $name = ($_.BaseName -replace '^score_','')
  $rows += [pscustomobject]@{
    Resume   = $name
    Overall  = num 'OVERALL SCORE:\s*([0-9.]+)'
    OpenSrc  = num 'Open Source:\s*([0-9.]+)'
    SelfProj = num 'Self Projects:\s*([0-9.]+)'
    Prod     = num 'Production Experience:\s*([0-9.]+)'
    Tech     = num 'Technical Skills:\s*([0-9.]+)'
    Bonus    = num 'BONUS POINTS:\s*([0-9.]+)'
  }
}
$rows = $rows | Sort-Object -Property @{Expression={ if ($null -eq $_.Overall){-1}else{$_.Overall} }} -Descending
$rows | Export-Csv (Join-Path $results "summary.csv") -NoTypeInformation -Encoding UTF8

$md = @()
$md += "# Benchmark summary - $Tag"
$md += ""
$md += "Generated from results\$Tag\score_*.txt. Scores are a noisy heuristic - read patterns, not absolutes. Zeros = the model failed to produce a valid evaluation (re-run that resume)."
$md += ""
$md += "| Resume | Overall /100 | OpenSrc /35 | SelfProj /30 | Prod /25 | Tech /10 | Bonus |"
$md += "|---|--:|--:|--:|--:|--:|--:|"
foreach ($r in $rows) {
  $md += "| $($r.Resume) | $($r.Overall) | $($r.OpenSrc) | $($r.SelfProj) | $($r.Prod) | $($r.Tech) | $($r.Bonus) |"
}
$ok = ($rows | Where-Object { $_.Overall -gt 0 } | Measure-Object).Count
$md += ""
$md += "_$(($rows | Measure-Object).Count) resumes, $ok scored, $((($rows|Measure-Object).Count) - $ok) failed - $(Get-Date -Format 'yyyy-MM-dd HH:mm')_"
$md -join "`r`n" | Out-File (Join-Path $results "SUMMARY.md") -Encoding utf8
Write-Output "Wrote SUMMARY.md + summary.csv ($(($rows|Measure-Object).Count) resumes, $ok scored) -> $results"
$rows | Format-Table -AutoSize | Out-String | Write-Output
