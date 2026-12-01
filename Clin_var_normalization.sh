#!/usr/bin/env bash
set -euo pipefail

RAW_DIR="data/raw"
BASE_URL="https://ftp.ncbi.nlm.nih.gov/pub/clinvar/vcf_GRCh38"

mkdir -p "$RAW_DIR"

echo "Pobieranie ClinVar (GRCh38)..."
wget -N -P "$RAW_DIR" "${BASE_URL}/clinvar.vcf.gz"
wget -N -P "$RAW_DIR" "${BASE_URL}/clinvar.vcf.gz.tbi"
wget -N -P "$RAW_DIR" "${BASE_URL}/clinvar.vcf.gz.md5"

echo "Weryfikacja sumy kontrolnej MD5..."
(cd "$RAW_DIR" && md5sum -c clinvar.vcf.gz.md5)

echo "Gotowe: ${RAW_DIR}/clinvar.vcf.gz"