CURRENT_DATE=$(date +%d%m%Y)
BACKUP_FOLDER_PATH=$HOME/backup-$CURRENT_DATE
BACKUP_FOLDER_NAME=$(basename "$BACKUP_FOLDER_PATH")
ZIP_FILE_NAME=$(basename "$BACKUP_FOLDER_PATH".zip)
ZIP_FILE_PATH=$HOME/"$ZIP_FILE_NAME"
EXCEPTIONS=(
    "$BACKUP_FOLDER_NAME"
    "VirtualBox VMs"
)

chex() {
    source "../shared/check-execution.sh"
}

#==============================================BEGIN==============================================#
(
echo -e "\nCreating backup folder..."
mkdir -p "$BACKUP_FOLDER_PATH"
) && chex
#===============================================END===============================================#

#==============================================BEGIN==============================================#
(
echo -e "\nCopying files and directories to backup folder..."

for ITEM in "$HOME"/*; do
    NAME=$(basename "$ITEM")

    IS_EXCEPTION=false
    for EXCEPTION in "${EXCEPTIONS[@]}"; do
        if [[ "$NAME" == "$EXCEPTION" ]]; then
            IS_EXCEPTION=true
            break
        fi
    done

    if $IS_EXCEPTION; then
        continue
    fi

    cp -r "$ITEM" "$BACKUP_FOLDER_PATH" 1> /dev/null
done
)

if [ $? -eq 0 ]; then
    echo -e "\nSuccessfully :)"
    echo -e "\nCreating backup .zip file..."
    find "$BACKUP_FOLDER_PATH" -type d -empty -delete
    zip -r "$ZIP_FILE_PATH" "$BACKUP_FOLDER_PATH/" 1> /dev/null
    rm -rf "$BACKUP_FOLDER_PATH"
    ZIP_FILE_SIZE_IN_BYTES=$(stat --printf="%s" $ZIP_FILE_PATH)
    ZIP_FILE_SIZE_IN_MB=$(expr $ZIP_FILE_SIZE_IN_BYTES / 1048576)
    echo -e "\nSize of backup .zip file is $ZIP_FILE_SIZE_IN_MB MB"
    echo -e "\nSuccessfully :)"
else
    echo -e "\nUnsuccessfully :(\nStopping..."
    exit 1
fi
#===============================================END===============================================#
