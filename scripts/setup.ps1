$ErrorActionPreference = "Stop"

Write-Host "=== OFFLINECORE Social - setup Flutter ===" -ForegroundColor Cyan

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter est introuvable. Installe Flutter, ajoute son dossier bin au PATH, puis relance ce script."
}

flutter --version
if ($LASTEXITCODE -ne 0) { throw "Flutter ne répond pas correctement." }

# Génère les dossiers natifs Windows, Android et iOS sans écraser lib/ ou pubspec.yaml.
flutter create --platforms=windows,android,ios --project-name offlinecore_social .

if ($LASTEXITCODE -ne 0) { throw "Échec de flutter create." }

flutter pub get
if ($LASTEXITCODE -ne 0) { throw "Échec de flutter pub get." }

Write-Host "`nConfiguration terminée." -ForegroundColor Green
Write-Host "Windows : flutter run -d windows"
Write-Host "Appareils : flutter devices"
