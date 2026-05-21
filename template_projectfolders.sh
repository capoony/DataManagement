### make blank project folder

## read name of project
name=$1

## make folders and subfolders
mkdir -p $name/data
mkdir -p $name/results
mkdir -p $name/shell
mkdir -p $name/scripts

## make README file and master shell script
echo "# "$name > $name/README.md
echo "## Main shell script for project "$name > $name/shell/main.sh
