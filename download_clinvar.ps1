# Skrypt pobierajacy dane ClinVar (GRCh38) z serwera FTP NCBI
$ErrorActionPreference = "Stop"

$TargetDir = "data\raw"
$BaseUrl = "https://ftp.ncbi.nlm.nih.gov/pub/clinvar/vcf_GRCh38"

# Utworzenie katalogu docelowego
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

# Lista plikow do pobrania
$Files = @(
    "clinvar.vcf.gz",
    "clinvar.vcf.gz.tbi",
    "clinvar.vcf.gz.md5"
)

foreach ($File in $Files) {
    Write-Host "Pobieranie $File..." -ForegroundColor Cyan
    curl.exe -L -o "$TargetDir\$File" "$BaseUrl/$File"
}

Write-Host "Pobieranie zakonczone. Pliki zapisano w: $TargetDir" -ForegroundColor Green
