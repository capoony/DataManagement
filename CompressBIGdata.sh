### These commands allow you to keep track of your storage and data sizes

############ Usage / Parameters ###############

usage() {
    echo ""
    echo "Usage: $0 --target <path>"
    echo ""
    echo "  --target   Path to the directory where the cleanup folder was written (required)"
    echo "  --help     Show this help message"
    echo ""
    echo "Example:"
    echo "  $0 --target /media/inter/mkapun/projects"
    echo ""
    exit 1
}

## parse named arguments
target=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target) target="$2"; shift 2 ;;
        --help)   usage ;;
        *) echo "Unknown parameter: $1"; usage ;;
    esac
done

## validate
if [[ -z "${target}" ]]; then
    echo "ERROR: --target is required."
    usage
fi

if [[ ! -d "${target}" ]]; then
    echo "ERROR: target directory does not exist: ${target}"
    exit 1
fi

output="${target}/cleanup"

## collect all file lists produced by FindBIGdata.sh (any size, any date)
shopt -s nullglob
file_lists=("${output}"/file_*MB_*.txt)

if [[ ${#file_lists[@]} -eq 0 ]]; then
    echo "ERROR: no file lists found in ${output}/file_*MB_*.txt"
    echo "  Run FindBIGdata.sh first with --target ${target}."
    exit 1
fi

############ (2) Clean Up ###############

## compress files with the following file extensions using pigz
for item in bed sam fasta fna fastq tsv csv txt; do
    for list in "${file_lists[@]}"; do
        while IFS=$" " read -r S P; do
            if [[ ${P} == *.${item} ]]; then
                pigz ${P}
            fi
        done <"${list}"
    done
done

######## CAVE !!!!!!! ##########

# ## remove *.jf files from GenomeSize pipeline
# while IFS=$" " read -r S P; do
#     if [[ ${P} == *.jf ]]; then
#         echo ${P}
#         #rm -rf ${P}
#     fi
# done <${output}/file_${size}MB_$(date -I).txt
