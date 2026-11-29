# KOTEYO - vérification qualité (flutter analyze + flutter test)
# Écrit un rapport dans check-report.log (ignoré par Git) à joindre aux revues de lot.
$ErrorActionPreference = "Continue"
$report = "check-report.log"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter est introuvable dans le PATH."
}

"=== KOTEYO check - $(Get-Date -Format s) ===" | Tee-Object -FilePath $report
git rev-parse --abbrev-ref HEAD 2>$null | Tee-Object -FilePath $report -Append
git rev-parse --short HEAD 2>$null | Tee-Object -FilePath $report -Append
flutter --version 2>&1 | Tee-Object -FilePath $report -Append

"`n--- flutter pub get ---" | Tee-Object -FilePath $report -Append
flutter pub get 2>&1 | Tee-Object -FilePath $report -Append
$pub = $LASTEXITCODE

"`n--- flutter analyze ---" | Tee-Object -FilePath $report -Append
flutter analyze 2>&1 | Tee-Object -FilePath $report -Append
$analyze = $LASTEXITCODE

"`n--- flutter test ---" | Tee-Object -FilePath $report -Append
flutter test 2>&1 | Tee-Object -FilePath $report -Append
$test = $LASTEXITCODE

"`nRésultat : pub get=$pub  analyze=$analyze  test=$test  (0 = succès)" | Tee-Object -FilePath $report -Append
if (($pub + $analyze + $test) -ne 0) { exit 1 }
