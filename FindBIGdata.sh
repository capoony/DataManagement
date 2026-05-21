### These commands allow you to keep track of your storage and data sizes

############ Usage / Parameters ###############

usage() {
    echo ""
    echo "Usage: $0 --target <path> --size <size_in_MB>"
    echo ""
    echo "  --target   Path to the directory that should be searched (required)"
    echo "  --size     Minimum file size in MB to report (required)"
    echo "  --help     Show this help message"
    echo ""
    echo "Example:"
    echo "  $0 --target /media/inter/mkapun/projects --size 400"
    echo ""
    exit 1
}

## parse named arguments
target=""
size=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target) target="$2"; shift 2 ;;
        --size)   size="$2";   shift 2 ;;
        --help)   usage ;;
        *) echo "Unknown parameter: $1"; usage ;;
    esac
done

## validate
if [[ -z "${target}" ]] || [[ -z "${size}" ]]; then
    echo "ERROR: --target and --size are required."
    usage
fi

if [[ ! -d "${target}" ]]; then
    echo "ERROR: target directory does not exist: ${target}"
    exit 1
fi

if ! [[ "${size}" =~ ^[0-9]+$ ]]; then
    echo "ERROR: --size must be a positive integer (MB), got: ${size}"
    exit 1
fi

output="${target}/cleanup"

if [[ ! -d ${output} ]]; then
    mkdir ${output}
fi

############ (1) Identify ###############

## uncompressed files larger than $size in $target
find \
    ${target} \
    -type f  -name "*.bam" ! -name "*.gz" ! -name "*.zip" ! -name "*.rar" ! -name "*.tar" \
    -size +${size}M \
    -exec du -ah {} + |
    sort -rh |
    awk '{print $1, $2, $3}' \
        >${output}/file_${size}MB_$(date -I).txt

## compressed files larger than $size in $target
find \
    ${target} \
    -type f \( -iname \*.gz -o -iname \*.zip -o -iname \*.rar -o -iname \*.tar \) \
    -size +${size}M \
    -exec du -ah {} + |
    sort -rh |
    awk '{print $1, $2, $3}' \
        >${output}/compressed_file_${size}MB_$(date -I).txt

## folder sizes in target
echo "######## ${target} #######" \
    >${output}/folder_$(date -I).txt

du -hs ${target}/* |
    sort -hr >>${output}/folder_$(date -I).txt

echo "######## ${target}/projects #######" \
    >>${output}/folder_$(date -I).txt

du -hs ${target}/projects/* |
    sort -hr >>${output}/folder_$(date -I).txt

## home folder size

# go to home directory
cd

echo "######## $(pwd) #######" \
    >>${output}/folder_$(date -I).txt

du -hs * |
    sort -hr >>${output}/folder_$(date -I).txt

############ (2) Clean Up ###############

## compress files with the following file extensions using pigz
for item in bed sam fasta fna fastq tsv csv txt; do
    while IFS=$" " read -r S P; do
        if [[ ${P} == *.${item} ]]; then
            pigz ${P}
        fi
    done <${output}/file_${size}MB_$(date -I).txt
done

######## CAVE !!!!!!! ##########

# ## remove *.jf files from GenomeSize pipeline
# while IFS=$" " read -r S P; do
#     if [[ ${P} == *.jf ]]; then
#         echo ${P}
#         #rm -rf ${P}
#     fi
# done <${output}/file_${size}MB_$(date -I).txt
