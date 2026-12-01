# Skrypt pobierajacy, rozpakowujacy i indeksujacy genom referencyjny GRCh38 (Ensembl)
$ErrorActionPreference = "Stop"

$TargetDir = "data\ref"
$FileNameGz = "Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz"
$FileNameFa = "Homo_sapiens.GRCh38.dna.primary_assembly.fa"
$Url = "https://ftp.ensembl.org/pub/release-113/fasta/homo_sapiens/dna/$FileNameGz"

$GzPath = Join-Path $TargetDir $FileNameGz
$FaPath = Join-Path $TargetDir $FileNameFa

# 1. Utworzenie katalogu docelowego
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

# 2. Pobranie pliku (ok. 880 MB)
Write-Host "Pobieranie $FileNameGz..." -ForegroundColor Cyan
curl.exe -L -o $GzPath $Url

# 3. Rozpakowanie .gz (strumieniowo - bezpieczne dla duzych plikow, wynik ok. 3.1 GB)
Write-Host "Rozpakowywanie $FileNameGz (to moze potrwac kilka minut)..." -ForegroundColor Cyan
$FullGzPath = (Resolve-Path $GzPath).Path
$FullFaPath = Join-Path (Resolve-Path $TargetDir).Path $FileNameFa

$inStream = [System.IO.File]::OpenRead($FullGzPath)
$gzipStream = New-Object System.IO.Compression.GZipStream($inStream, [System.IO.Compression.CompressionMode]::Decompress)
$outStream = [System.IO.File]::Create($FullFaPath)

try {
    $gzipStream.CopyTo($outStream)
}
finally {
    $outStream.Close()
    $gzipStream.Close()
    $inStream.Close()
}

# Usuniecie archiwum .gz po rozpakowaniu (tak jak robi gunzip)
Remove-Item $FullGzPath -Force
Write-Host "Rozpakowano do: $FaPath" -ForegroundColor Green

# 4. Indeksowanie za pomoca samtools faidx
Write-Host "Indeksowanie pliku FASTA (samtools faidx)..." -ForegroundColor Cyan
if (Get-Command samtools -ErrorAction SilentlyContinue) {
    samtools faidx $FaPath
    Write-Host "Gotowe! Utworzono indeks $FaPath.fai" -ForegroundColor Green
}
elseif (Get-Command wsl -ErrorAction SilentlyContinue) {
    Write-Host "Nie znaleziono samtools w Windows - proba uruchomienia przez WSL..." -ForegroundColor Yellow
    wsl samtools faidx "data/ref/$FileNameFa"
    Write-Host "Gotowe! Utworzono indeks $FaPath.fai (przez WSL)" -ForegroundColor Green
}
else {
    Write-Warning "Plik zostal pobrany i rozpakowany, ale nie znaleziono 'samtools' ani WSL."
    Write-Host "Zainstaluj samtools (np. w WSL: 'sudo apt install samtools') i uruchom:" -ForegroundColor Yellow
    Write-Host "samtools faidx data/ref/$FileNameFa"
}
