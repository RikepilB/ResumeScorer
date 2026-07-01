<#
.SYNOPSIS
  Batch-score a fixed corpus of resumes through hiring-agent and collect reports.
.DESCRIPTION
  Scores Richard's 4 Toronto resumes + the ScoutLane sample corpus (deduped),
  writing one report .txt + .log per resume into results\, plus a CSV snapshot.
  Forces the local CPU Ollama server (GPU disabled via user env OLLAMA_LLM_LIBRARY).
.EXAMPLE
  .\batch_score.ps1                 # default gemma3:4b
  .\batch_score.ps1 -Model gemma3:1b  # faster, lower quality
#>
param([string]$Model = "gemma3:4b", [string]$Tag = "")
$ErrorActionPreference = "Stop"

$repo      = "C:\Users\a2021\dev\hiring-agent"
$venvPy    = Join-Path $repo ".venv\Scripts\python.exe"
$results   = "C:\Users\a2021\OneDrive\Escritorio\Vibe projects workspace\PROYECTOS\ResumeScorer\results"
$scoutlane = "C:\Users\a2021\OneDrive\Escritorio\Vibe projects workspace\PROYECTOS\ScoutLane\docs\samples of resumes"

# Tag = per-model subfolder so each model's run is a clean, comparable benchmark
# (e.g. results\gemini-2.5-flash\ vs results\ for the original gemma3:4b run).
if (-not $Tag) { $Tag = $Model -replace '[:.\\/]', '-' }
$results = Join-Path $results $Tag

$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
# Force UTF-8 (score.py prints emoji; redirected stdout on Windows defaults to cp1252 and crashes).
$env:PYTHONUTF8 = "1"; $env:PYTHONIOENCODING = "utf-8"
$env:DEFAULT_MODEL = $Model
New-Item -ItemType Directory -Force $results | Out-Null

# Ensure an Ollama server is up ONLY for local models. Cloud model ids contain "/"
# (OpenRouter, e.g. deepseek/...) or start with "gemini" -> no local server needed.
$isLocal = ($Model -notmatch '/') -and ($Model -notlike 'gemini*')
if ($isLocal) {
  try { $null = Invoke-RestMethod "http://127.0.0.1:11434/api/tags" -TimeoutSec 3 }
  catch { Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Hidden; Start-Sleep 6 }
}

# Richard's 4 priority resumes (scored first), then the deduped ScoutLane corpus.
$richard = @(
  "C:\Users\a2021\OneDrive\Escritorio\2026\Toronto\RichardPillaca_Resume.pdf",
  "C:\Users\a2021\OneDrive\Escritorio\2026\Toronto\RichardPillaca_Resume_QA.pdf",
  "C:\Users\a2021\OneDrive\Escritorio\2026\Toronto\RichardPillaca_Resume_SWE_DATA.pdf",
  "C:\Users\a2021\OneDrive\Escritorio\2026\Toronto\RichardPillaca_Resume_FS.pdf"
)
$samples = Get-ChildItem $scoutlane -Filter *.pdf |
  Where-Object { $_.Name -notmatch '\(1\)' } |   # drop duplicate "(1)" copies
  Select-Object -ExpandProperty FullName
$all = @($richard + $samples)

Write-Output "==== BATCH START | model=$Model | $($all.Count) resumes | $(Get-Date -Format s) ===="
$summary = @()
$idx = 0
foreach ($pdf in $all) {
  $idx++
  $name = [IO.Path]::GetFileName($pdf)
  if (-not (Test-Path $pdf)) { Write-Output "[$idx/$($all.Count)] MISSING: $pdf"; continue }
  $base   = ([IO.Path]::GetFileNameWithoutExtension($pdf) -replace '[^\w\-]','_')
  $report = Join-Path $results "score_$base.txt"
  $logf   = Join-Path $results "score_$base.log"
  # Resumable: skip if a valid (non-zero) report already exists.
  if (Test-Path $report) {
    $existing = Get-Content $report -Raw -ErrorAction SilentlyContinue
    if ($existing -match 'OVERALL SCORE:\s*([0-9.]+)' -and [double]$Matches[1] -gt 0) {
      Write-Output "[$idx/$($all.Count)] skip (already scored): $name"
      $summary += [pscustomobject]@{ resume=$name; exit=0; seconds=0; bytes=(Get-Item $report).Length; ok=$true }
      continue
    }
  }
  Write-Output "[$idx/$($all.Count)] scoring: $name ..."
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $p = Start-Process -FilePath $venvPy -ArgumentList "score.py `"$pdf`"" -WorkingDirectory $repo `
        -NoNewWindow -Wait -PassThru -RedirectStandardOutput $report -RedirectStandardError $logf
  $sw.Stop()
  $secs = [math]::Round($sw.Elapsed.TotalSeconds)
  $size = if (Test-Path $report) { (Get-Item $report).Length } else { 0 }
  $ok   = ($p.ExitCode -eq 0 -and $size -gt 0)
  Write-Output "    -> exit=$($p.ExitCode) ${secs}s bytes=$size ok=$ok"
  $summary += [pscustomobject]@{ resume=$name; exit=$p.ExitCode; seconds=$secs; bytes=$size; ok=$ok }
}

# CSV snapshot from the repo's accumulating evaluations file.
if (Test-Path "$repo\resume_evaluations.csv") {
  Copy-Item "$repo\resume_evaluations.csv" (Join-Path $results "resume_evaluations.csv") -Force
}
$summary | Export-Csv (Join-Path $results "_batch_runlog.csv") -NoTypeInformation -Encoding UTF8
Write-Output "==== BATCH DONE | $(Get-Date -Format s) | results -> $results ===="
$summary | Format-Table -AutoSize | Out-String | Write-Output
