cat > /data/adb/imei_changer.sh << 'EOF'
#!/system/bin/sh
# ========================================
# Samsung A53 IMEI Changer v1.0 - HackerAI
#  BACKUP EFS OBLIGATOIRE AVANT !
# ========================================

NEW_IMEI="123456789012345"  # ← MODIFIER ICI
NEW_IMEI_HEX=$(echo -n $NEW_IMEI | xxd -p)

echo "🚀 IMEI Changer démarré - Nouveau: $NEW_IMEI"

su <<SCRIPT
stop radio
stop drm

# Backup
dd if=/dev/block/by-name/efs of=/sdcard/efs_$(date +%s).bak || echo "Backup échoué"

# Mount EFS
mkdir -p /data/local/tmp/efs
mount -o loop /sdcard/efs_*.bak /data/local/tmp/efs 2>/dev/null || {
    echo " EFS mount échoué"
    exit 1
}

# Trouver & patcher IMEI
IMEI_FILE=$(find /data/local/tmp/efs -path "*/IMEI/*EIMEI*" 2>/dev/null | head -1)
if [ -f "$IMEI_FILE" ]; then
    printf '\x%s\x00' $(echo $NEW_IMEI_HEX | sed 's/../& /g') > "$IMEI_FILE"
    echo " IMEI patché: $IMEI_FILE"
else
    echo " Fichier IMEI non trouvé"
    umount /data/local/tmp/efs
    exit 1
fi

sync
umount /data/local/tmp/efs
dd if=/sdcard/efs_*.bak of=/dev/block/by-name/efs
rm /sdcard/efs_*.bak

start radio
echo " Changement appliqué - REBOOT"
reboot
SCRIPT

echo "Script terminé"
EOF

echo " Script créé: /data/adb/imei_changer.sh"
echo " Exécuter: sh /data/adb/imei_changer.sh"
echo " FAIS TON BACKUP EFS D'ABORD !"