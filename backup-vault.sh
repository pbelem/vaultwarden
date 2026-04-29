#!/bin/bash
# Configuration paths
DATA_DIR="/home/$USER/Docker/vaultwarden/vw-data"
BACKUP_DIR="/home/$USER/Docker/vaultwarden/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Database backup (using sqlite3 .backup to ensure integrity)
# Requirements: sqlite3 must be installed (sudo pacman -S sqlite)
sqlite3 "$DATA_DIR/db.sqlite3" ".backup '$BACKUP_DIR/db_backup_$TIMESTAMP.sqlite3'"

# Optional: Compress attachments and config files
#tar -czf "$BACKUP_DIR/config_backup_$TIMESTAMP.tar.gz" -C "$DATA_DIR" attachments config.json rsa_key.der

# Retention Policy: Keep only the 3 most recent versions
# List files by time (newest first), skip the first 3, and remove the rest
ls -t $BACKUP_DIR/db_backup_*.sqlite3 | tail -n +4 | xargs -r rm --
ls -t $BACKUP_DIR/config_backup_*.tar.gz | tail -n +4 | xargs -r rm --

echo "Backup successfully completed at: $TIMESTAMP"

###############################################################################
# BACKUP-VAULT INSTRUCTIONS:
# Add execute permission to backup-vault.sh
# chmod +x /home/user/Docker/vaultwarden/backup-vault.sh
###############################################################################


###############################################################################
# CRONTAB INSTRUCTIONS:
# To automate this script, follow these steps:
# 1. Open the crontab editor by running: crontab -e
# 2. Add the following line at the end of the file to run the backup daily at 3 AM:
# 00 03 * * * /bin/bash /home/user/Docker/vaultwarden/backup_vault.sh >> /home/coding/Docker/vaultwarden/backup.log 2>&1
# 3. Save and exit the editor.
###############################################################################