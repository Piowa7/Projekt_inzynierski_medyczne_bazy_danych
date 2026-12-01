mkdir -p data/ref
wget -P data/ref https://ftp.ensembl.org/pub/release-113/fasta/homo_sapiens/dna/Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz
gunzip data/ref/Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz
samtools faidx data/ref/Homo_sapiens.GRCh38.dna.primary_assembly.fa