# DataManagement

A small collection of Bash scripts to help keep bioinformatics project folders tidy:
find large files, compress them, and scaffold new project directories.

---

## Scripts

### 1. `FindBIGdata.sh` — Identify large files

Scans a project directory for large uncompressed and compressed files and summarises
folder sizes. Results are written to a `cleanup/` subfolder inside the target directory,
dated automatically.

**Output files in `<target>/cleanup/`:**

| File | Content |
| --- | --- |
| `file_<size>MB_<date>.txt` | Uncompressed files larger than `--size` MB |
| `compressed_file_<size>MB_<date>.txt` | Compressed files larger than `--size` MB |
| `folder_<date>.txt` | Disk usage summary per subfolder |

**Usage:**

```bash
sh FindBIGdata.sh --target <path> --size <size_in_MB>
```

**Parameters:**

| Parameter | Description | Required |
| --- | --- | --- |
| `--target` | Path to the project directory to scan | yes |
| `--size` | Minimum file size in MB to report | yes |
| `--help` | Show usage information | — |

**Example:**

```bash
sh FindBIGdata.sh \
    --target /media/inter/mkapun/projects/MyProject \
    --size 400
```

---

### 2. `CompressBIGdata.sh` — Compress large uncompressed files

Reads the file lists produced by `FindBIGdata.sh` and compresses uncompressed files
using [`pigz`](https://zlib.net/pigz/) (parallel gzip). Supported extensions:
`bed`, `sam`, `fasta`, `fna`, `fastq`, `tsv`, `csv`, `txt`.

> ⚠️ Run `FindBIGdata.sh` first. `CompressBIGdata.sh` automatically picks up all
> `file_*MB_*.txt` lists found in the `cleanup/` folder, regardless of size or date.

**Usage:**

```bash
sh CompressBIGdata.sh --target <path>
```

**Parameters:**

| Parameter | Description | Required |
| --- | --- | --- |
| `--target` | Same project directory used with `FindBIGdata.sh` | yes |
| `--help` | Show usage information | — |

**Example:**

```bash
sh CompressBIGdata.sh \
    --target /media/inter/mkapun/projects/MyProject
```

---

### 3. `template_projectfolders.sh` — Scaffold a new project directory

Creates a standardised project folder structure with the following layout and
an empty `README.md` and `main.sh`:

```text
<project>/
├── data/
├── results/
├── shell/
│   └── main.sh
├── scripts/
└── README.md
```

**Usage:**

```bash
sh template_projectfolders.sh <project_path>
```

**Example:**

```bash
sh template_projectfolders.sh /media/inter/mkapun/projects/NewProject

ls -lht /media/inter/mkapun/projects/NewProject
```

---

## Typical workflow

```bash
## 1. find large files (>= 400 MB) in your project
sh FindBIGdata.sh \
    --target /media/inter/mkapun/projects/MyProject \
    --size 400

## 2. review the output lists in cleanup/
ls -lht /media/inter/mkapun/projects/MyProject/cleanup/

## 3. compress the uncompressed files found
sh CompressBIGdata.sh \
    --target /media/inter/mkapun/projects/MyProject
```

---

## Requirements

| Tool | Purpose |
| --- | --- |
| `bash` ≥ 4 | Script interpreter |
| `pigz` | Parallel gzip compression |
| `find`, `du`, `sort`, `awk` | Standard UNIX utilities (pre-installed on most systems) |
