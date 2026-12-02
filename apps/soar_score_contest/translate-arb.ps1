
[CmdletBinding()]
param(
    [switch]$FullRun,
    [int]$MaxNewTranslations = 10,
    [int]$MaxAttempts = 3,
    [int]$RetryDelaySeconds = 5,
    [string]$Model = "qwen3.8-27b-ista-translate:latest",
    [string]$OllamaUrl = "http://127.0.0.1:11434/v1/chat/completions"
)

$ErrorActionPreference = "Stop"

# Paths are relative to this script, not the current terminal directory.
$root = $PSScriptRoot
$source = Join-Path $root "lib/l10n/app_en.arb"
$outputDir = Join-Path $root "generated_translations/key_output"
$target = Join-Path $outputDir "app_es.arb"
$provenance = "$target.provenance.json"
$logDir = Join-Path $root "generated_translations/logs"

New-Item -ItemType Directory -Force $outputDir, $logDir |
    Out-Null

$logFile = Join-Path $logDir "translation-errors.log"

if (-not (Test-Path $source)) {
    throw "Source ARB not found: $source"
}

if (-not (Get-Command smart_arb_translator -ErrorAction SilentlyContinue)) {
    throw "smart_arb_translator is not on PATH."
}

if ($MaxAttempts -lt 1) {
    throw "MaxAttempts must be at least 1."
}

if ($RetryDelaySeconds -lt 0) {
    throw "RetryDelaySeconds cannot be negative."
}

if (-not $FullRun -and $MaxNewTranslations -lt 1) {
    throw "MaxNewTranslations must be at least 1."
}

function Read-JsonObject {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        return $null
    }

    return (Get-Content $Path -Raw -Encoding UTF8 |
        ConvertFrom-Json)
}

function Get-CompletedKeys {
    $result = @{}

    $p = Read-JsonObject $provenance
    $t = Read-JsonObject $target

    if ($null -eq $p -or $null -eq $t) {
        return $result
    }

    foreach ($property in $p.PSObject.Properties) {
        $key = $property.Name

        # A provenance record alone is insufficient.
        # The translated ARB must also contain the key.
        if ($null -ne $property.Value -and
            $null -ne $t.PSObject.Properties[$key]) {
            $result[$key] = $true
        }
    }

    return $result
}

function Write-ErrorLog {
    param(
        [string]$Key,
        [int]$Attempt,
        [string]$Message
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] Key=$Key Attempt=$Attempt $Message"

    Add-Content -Path $logFile -Value $entry -Encoding UTF8
}

$english = Read-JsonObject $source

$keys = @(
    $english.PSObject.Properties.Name |
        Where-Object { $_ -notlike '@*' }
)

$completed = Get-CompletedKeys
$pending = @(
    $keys | Where-Object { -not $completed.ContainsKey($_) }
)

$total = $keys.Count
$alreadyDone = $total - $pending.Count

Write-Host ""
Write-Host "ARB Translation Runner" -ForegroundColor Cyan
Write-Host "----------------------"
Write-Host "Model:             $Model"
Write-Host "Source keys:       $total"
Write-Host "Already completed: $alreadyDone"
Write-Host "Remaining:         $($pending.Count)"
Write-Host "Output:            $target"

if ($FullRun) {
    $limit = $pending.Count
    Write-Host "Mode:              FULL RUN" -ForegroundColor Yellow
}
else {
    $limit = [Math]::Min($MaxNewTranslations, $pending.Count)
    Write-Host "Mode:              Test ($limit new translations)"
}

if ($pending.Count -eq 0) {
    Write-Host ""
    Write-Host "All keys have provenance records." -ForegroundColor Green
    exit 0
}

Write-Host ""

$newlyCompleted = 0
$failed = 0
$processed = 0
$started = Get-Date

foreach ($key in $pending) {
    if ($newlyCompleted -ge $limit) {
        break
    }

    $processed++

    Write-Host "[$processed/$($pending.Count)] $key" -ForegroundColor Cyan

    $success = $false

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        Write-Host "  Attempt $attempt/$MaxAttempts"

        $arguments = @(
            "--source_arb", $source,
            "--language_codes", "es",
            "--translation_service", "local_llm",
            "--local_llm_url", $OllamaUrl,
            "--local_llm_model", $Model,
            "--local_llm_json_mode",
            "--local_llm_reasoning_effort", "none",
            "--local_llm_max_output_tokens", "2048",
            "--local_llm_timeout_seconds", "600",
            "--parallel_translations", "1",
            "--l10n_directory", $outputDir,
            "--output_file_name", "app_",
            "--l10n_method", "none",
            "--no-generate_dart",
            "--key", $key
        )

        try {
            # Capture stdout and stderr for diagnostics.
            $toolOutput = & smart_arb_translator @arguments 2>&1 |
                Out-String

            $toolExitCode = $LASTEXITCODE

            if ($toolExitCode -ne 0) {
                throw "Translator exit code: $toolExitCode`n$toolOutput"
            }

            $updated = Get-CompletedKeys

            if ($updated.ContainsKey($key)) {
                $success = $true
                $completed[$key] = $true

                Write-Host "  Saved and verified." -ForegroundColor Green
                break
            }

            throw "No verified provenance record after translation.`n$toolOutput"
        }
        catch {
            $message = $_.ToString()

            Write-Host "  Failed: $message" -ForegroundColor Yellow

            Write-ErrorLog `
                -Key $key `
                -Attempt $attempt `
                -Message $message

            if ($attempt -lt $MaxAttempts) {
                Start-Sleep -Seconds $RetryDelaySeconds
            }
        }
    }

    if ($success) {
        $newlyCompleted++
    }
    else {
        $failed++
        Write-Host "  Skipping key after retries." -ForegroundColor Red
    }

    $elapsed = (Get-Date) - $started
    $currentDone = $alreadyDone + $newlyCompleted
    $percent = [Math]::Round(100 * $currentDone / $total, 1)

    $status = "$currentDone/$total completed ($percent%)"

    if ($newlyCompleted -gt 0) {
        $secondsPerKey = $elapsed.TotalSeconds / $newlyCompleted
        $remaining = $total - $currentDone
        $eta = [TimeSpan]::FromSeconds(
            $secondsPerKey * $remaining
        )

        $status += " | Estimated remaining: $($eta.ToString('d\.hh\:mm\:ss'))"
    }

    Write-Progress `
        -Activity "Translating Spanish ARB" `
        -Status $status `
        -PercentComplete $percent
}

Write-Progress -Activity "Translating Spanish ARB" -Completed

$finalCompleted = Get-CompletedKeys
$remainingKeys = @(
    $keys | Where-Object { -not $finalCompleted.ContainsKey($_) }
)

Write-Host ""
Write-Host "Translation session finished" -ForegroundColor Cyan
Write-Host "----------------------------"
Write-Host "New translations:   $newlyCompleted"
Write-Host "Failed this run:    $failed"
Write-Host "Total completed:    $($total - $remainingKeys.Count)/$total"
Write-Host "Remaining:          $($remainingKeys.Count)"
Write-Host "Output file:        $target"
Write-Host "Error log:          $logFile"

if ($failed -gt 0) {
    Write-Warning "Some keys failed. Rerun to retry remaining keys."
}
