<#
.SYNOPSIS
  Run the hiring-agent resume scorer on a PDF and route results into Career OS.
.DESCRIPTION
  Wraps `python score.py`. Refreshes PATH so the bundled Ollama server is found,
  runs inside the repo venv, writes the human-readable report + a copy of the
  running CSV into 03_Career_OS/Resume_Scores/ (OneDrive-synced).
.EXAMPLE
  .\score_resume.ps1 -Pdf "C:\...\RichardPillaca_Resume.pdf"
  .\score_resume.ps1 -Pdf "...resume.pdf" -Model gemma3:12b
#>
param(
  [Parameter(Mandatory = $true)][string]$Pdf,
  [string]$Model
)
$ErrorActionPreference = "Stop"
$repo    = "C:\Users\a2021\dev\hiring-agent"
$results = "C:\Users\a2021\OneDrive\Escritorio\2026\Second Brain-20260505T222430Z-3-001\Second Brain\03_Career_OS\Resume_Scores"
$venvPy  = Join-Path $repo ".venv\Scripts\python.exe"

# Make the Ollama CLI/server reachable in this fresh shell.
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
# Force UTF-8 stdout/stderr: score.py prints emoji; redirected stdout on Windows defaults to cp1252 and crashes.
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
if ($Model) { $env:DEFAULT_MODEL = $Model }

if (-not (Test-Path $Pdf))    { throw "PDF not found: $Pdf" }
if (-not (Test-Path $venvPy)) { throw "venv missing: $venvPy  (run setup first)" }
New-Item -ItemType Directory -Force $results | Out-Null

$stamp  = Get-Date -Format "yyyy-MM-dd_HHmmss"
$base   = [IO.Path]::GetFileNameWithoutExtension($Pdf)
$report = Join-Path $results "score_${base}_${stamp}.txt"
$log    = Join-Path $results "score_${base}_${stamp}.log"

Write-Output "Scoring: $Pdf"
Write-Output "Model:   $(if ($Model) { $Model } else { 'from .env (gemma3:4b)' })"
Write-Output "Report:  $report"
Write-Output "(LLM runs per section; first run on a PDF is slowest. Be patient.)"

# stdout = readable report, stderr = logging noise. Start-Process avoids the PS 5.1
# NativeCommandError that fires when a native exe writes to stderr under -ErrorAction Stop.
$argList = "score.py `"$Pdf`""
$proc = Start-Process -FilePath $venvPy -ArgumentList $argList -WorkingDirectory $repo `
  -NoNewWindow -Wait -PassThru -RedirectStandardOutput $report -RedirectStandardError $log
if ($proc.ExitCode -ne 0) {
  Write-Output "score.py FAILED (exit $($proc.ExitCode)). Last log lines:"
  if (Test-Path $log) { Get-Content $log -Tail 25 }
  throw "scoring failed"
}

if (Test-Path (Join-Path $repo "resume_evaluations.csv")) {
  Copy-Item (Join-Path $repo "resume_evaluations.csv") (Join-Path $results "resume_evaluations.csv") -Force
}

Write-Output "`n===== REPORT ====="
Get-Content $report
Write-Output "`nSaved report -> $report"
