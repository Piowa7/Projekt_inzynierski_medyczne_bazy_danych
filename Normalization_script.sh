#!/usr/bin/env bash
set -euo pipefail

RAW_VCF="data/raw/clinvar.vcf.gz"
REF_FASTA="data/ref/Homo_sapiens.GRCh38.dna.primary_assembly.fa"
OUT_DIR="data/processed"
OUT_VCF="${OUT_DIR}/clinvar_pathogenic_norm.vcf.gz"

mkdir -p "$OUT_DIR"

echo "1/3 Filtrowanie wariantów Pathogenic / Likely_pathogenic oraz normalizacja..."
bcftools view \
  -i 'INFO/CLNSIG ~ "(^|[|/,])(Pathogenic|Likely_pathogenic)($|[|/,])"' \
  -Ou "$RAW_VCF" \
| bcftools norm \
  -m -any \
  -f "$REF_FASTA" \
  -Oz -o "$OUT_VCF"

echo "2/3 Indeksowanie wynikowego pliku VCF..."
tabix -p vcf "$OUT_VCF"

echo "3/3 Podsumowanie liczby rekordów po filtracji i normalizacji:"
bcftools view -H "$OUT_VCF" | wc -l