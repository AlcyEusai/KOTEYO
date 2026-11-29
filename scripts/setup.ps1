# KOTEYO - préparation de l'environnement de développement (Windows / PowerShell)
# Idempotent : ne régénère que les dossiers de plateforme manquants et
# n'écrase jamais lib/, test/ ni pubspec.yaml.
$ErrorActionPreference = "Stop"

Write-Host "=== KOTEYO - setup Flutter ===" -ForegroundColor Cyan

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter est introuvable. Installe Flutter, ajoute son dossier bin au PATH, puis relance ce script."
}

flutter --version
if ($LASTEXITCODE -ne 0) { throw "Flutter ne répond pas correctement." }

# Ne recrée que les plateformes absentes (évite d'écraser une configuration existante).
$platforms = @(@("windows", "android", "ios", "web") | Where-Object { -not (Test-Path $_) })
if ($platforms.Count -gt 0) {
    $list = $platforms -join ","
    Write-Host "Plateformes manquantes : $list" -ForegroundColor Yellow
    flutter create "--platforms=$list" --project-name koteyo .
    if ($LASTEXITCODE -ne 0) { throw "Échec de flutter create." }
} else {
    Write-Host "Dossiers de plateforme déjà présents : rien à régénérer." -ForegroundColor Green
}

flutter pub get
if ($LASTEXITCODE -ne 0) { throw "Échec de flutter pub get." }

Write-Host "`nConfiguration terminée." -ForegroundColor Green
Write-Host "Vérification complète : .\scripts\check.ps1"
Write-Host "Windows : flutter run -d windows"
Write-Host "Appareils : flutter devices"
