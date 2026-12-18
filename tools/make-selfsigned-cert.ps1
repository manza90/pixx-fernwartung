<#
.SYNOPSIS
  Erzeugt einmalig das selbstsignierte Codesignatur-Zertifikat von PiXX Media
  für den Bau (SIGN_PROVIDER=selfsigned) und bereitet die GitHub-Secrets vor.

.DESCRIPTION
  Zertifikat: "CN=PiXX Media, O=PiXX Media, L=Aschau am Inn, C=DE",
  erweiterte Schlüsselverwendung Codesignatur, RSA 3072, SHA-256, 5 Jahre.

  Ergebnis im Zielordner:
    PiXX-Media-Codesignatur.pfx      privater Schlüssel + Zertifikat (GEHEIM)
    PiXX-Media-Codesignatur.pfx.b64  dasselbe als Base64 -> Secret SELFSIGNED_PFX_BASE64
    PiXX-Media-Codesignatur.cer      öffentlicher Teil (darf weitergegeben werden)

  Danach in GitHub (Settings -> Secrets and variables -> Actions):
    Secret SELFSIGNED_PFX_BASE64   = Inhalt der .pfx.b64-Datei
    Secret SELFSIGNED_PFX_PASSWORD = das hier eingegebene Kennwort
  (SIGN_PROVIDER leer lassen oder auf "selfsigned" setzen.)

  Mit gh-CLI geht das auch direkt:
    gh secret set SELFSIGNED_PFX_BASE64 -R manza90/pixx-fernwartung < PiXX-Media-Codesignatur.pfx.b64
    gh secret set SELFSIGNED_PFX_PASSWORD -R manza90/pixx-fernwartung

  Die .pfx- und .b64-Datei danach sicher verwahren (Passwortmanager/Tresor)
  oder löschen – sie gehören NIE ins Repository. Das Zertifikat wird nach dem
  Export wieder aus dem Windows-Zertifikatspeicher entfernt.

  Hinweis: Ein selbstsigniertes Zertifikat ändert für Kunden nichts an der
  Windows-Warnung ("Unbekannter Herausgeber", SmartScreen). Vertrauen kann man
  ihm nur auf eigenen Rechnern, indem man die .cer importiert
  (certlm.msc -> "Vertrauenswürdige Stammzertifizierungsstellen" und
  "Vertrauenswürdige Herausgeber"). Für Kunden: Azure Trusted Signing.

.EXAMPLE
  pwsh -File tools/make-selfsigned-cert.ps1 -OutDir C:\Tresor\pixx
#>
[CmdletBinding()]
param(
  [string]$OutDir = (Get-Location).Path,
  [int]$Years = 5
)
$ErrorActionPreference = 'Stop'

if (-not $IsWindows -and $PSVersionTable.PSEdition -eq 'Core') {
  throw "New-SelfSignedCertificate gibt es nur unter Windows."
}

$password = Read-Host -AsSecureString "Kennwort für die PFX-Datei (mind. 16 Zeichen empfohlen)"
$plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR(
  [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password))
if ($plain.Length -lt 12) { throw "Kennwort zu kurz (mindestens 12 Zeichen)." }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$pfx = Join-Path $OutDir 'PiXX-Media-Codesignatur.pfx'
$b64 = "$pfx.b64"
$cer = Join-Path $OutDir 'PiXX-Media-Codesignatur.cer'
foreach ($f in @($pfx, $b64, $cer)) {
  if (Test-Path -LiteralPath $f) { throw "$f existiert schon – nicht überschrieben." }
}

$cert = New-SelfSignedCertificate -Type CodeSigningCert `
  -Subject 'CN=PiXX Media, O=PiXX Media, L=Aschau am Inn, C=DE' `
  -FriendlyName 'PiXX Media Codesignatur (selbstsigniert)' `
  -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 `
  -KeyExportPolicy Exportable -NotAfter (Get-Date).AddYears($Years) `
  -CertStoreLocation 'Cert:\CurrentUser\My'
try {
  Export-PfxCertificate -Cert $cert -FilePath $pfx -Password $password | Out-Null
  Export-Certificate -Cert $cert -FilePath $cer -Type CERT | Out-Null
  [IO.File]::WriteAllText($b64, [Convert]::ToBase64String([IO.File]::ReadAllBytes($pfx)))
} finally {
  Remove-Item -LiteralPath "Cert:\CurrentUser\My\$($cert.Thumbprint)" -DeleteKey -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Zertifikat erzeugt:"
Write-Host "  Inhaber:     $($cert.Subject)"
Write-Host "  Gültig bis:  $($cert.NotAfter)"
Write-Host "  SHA-1:       $($cert.Thumbprint)"
Write-Host ""
Write-Host "  $pfx   (GEHEIM)"
Write-Host "  $b64   -> Secret SELFSIGNED_PFX_BASE64 (GEHEIM)"
Write-Host "  $cer   (öffentlich)"
Write-Host ""
Write-Host "Kennwort -> Secret SELFSIGNED_PFX_PASSWORD"
