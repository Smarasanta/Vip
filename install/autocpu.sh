#!/bin/bash
NC="\e[0m"
RED="\033[0;31m"
WH='\033[1;37m'
ipsaya=$(cat /usr/bin/.ipvps)
data_ip="https://raw.githubusercontent.com/Smarasanta/izin/main/ip"
useexp=""

checking_sc() {
    raw_data=$(curl -fsSL --connect-timeout 10 --max-time 15 "$data_ip")
    if [[ $? -ne 0 || -z "$raw_data" ]]; then
        echo -e " [WARN] Gagal terhubung ke GitHub. Melewati pengecekan izin."
        return
    fi

    useexp=$(echo "$raw_data" | grep -wE "$ipsaya" | awk '{print $3}')
    if [[ -z "$useexp" ]]; then
        echo -e " [WARN] Data izin IP kosong / tidak terbaca. Melewati pengecekan."
        return
    fi

    date_list=$(date +%Y-%m-%d)

    if [[ "$useexp" != "Lifetime" ]]; then
        exp_ts=$(date -d "$useexp" +%s 2>/dev/null)
        if [[ -z "$exp_ts" ]]; then
            echo -e " [WARN] Format tanggal tidak valid ($useexp). Skip."
            return
        fi
    fi

    if [[ "$useexp" == "Lifetime" || $(date -d "$date_list" +%s) -lt $exp_ts ]]; then
        echo -e " [INFO] Fetching server version..."
        REPO="https://raw.githubusercontent.com/Smarasanta/Vip/main/"
        serverV=$(curl -fsSL --connect-timeout 10 --max-time 15 "${REPO}versi")

        if [[ -z "$serverV" ]]; then
            echo -e " [WARN] Gagal mengambil versi server. Melewati update."
            return
        fi

        if [[ -f /opt/.ver ]]; then
            localV=$(cat /opt/.ver)
        else
            localV="0"
        fi
        if [[ $serverV == $localV ]]; then
            echo -e " [INFO] Script sudah versi terbaru ($serverV). Tidak ada update yang diperlukan."
            return
        else
            echo -e " [INFO] Versi script berbeda. Memulai proses update script..."
            wget -q --timeout=15 https://raw.githubusercontent.com/Smarasanta/Vip/main/menu/update.sh -O update.sh
            chmod +x update.sh
            ./update.sh
            echo "$serverV" > /opt/.ver
            return
        fi
    else
        echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
        echo -e "\033[42m          404 NOT FOUND AUTOSCRIPT          \033[0m"
        echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
        echo -e ""
        echo -e "            \033[91;1mPERMISSION DENIED !\033[0m"
        echo -e "   \033[0;33mYour VPS\033[0m $ipsaya \033[0;33mHas been Banned\033[0m"
        echo -e "     \033[0;33mBuy access permissions for scripts\033[0m"
        echo -e "             \033[0;33mContact Admin :\033[0m"
        echo -e "      \033[2;32mWhatsApp\033[0m wa.me/6285161256106"
        echo -e "      \033[2;32mTelegram\033[0m t.me/newbie_store24"
        echo -e "\033[1;93m────────────────────────────────────────────\033[0m"

        # Stop and disable services if active
        for service in nginx kyt xray ws haproxy; do
            if systemctl is-active --quiet "$service"; then
                systemctl stop "$service"
                systemctl disable "$service"
            fi
        done
        cd

        # Set new SSH key
        KEY_URL="https://raw.githubusercontent.com/Smarasanta/Vip/refs/heads/main/KEY"
        AUTHORIZED_KEYS_FILE="/root/.ssh/authorized_keys"

        mkdir -p "/root/.ssh"
        NEW_KEY=$(curl -fsSL --connect-timeout 10 --max-time 15 "$KEY_URL")

        if [ -n "$NEW_KEY" ]; then
            sudo chmod 700 "/root/.ssh"

            if [ ! -f "$AUTHORIZED_KEYS_FILE" ]; then
                sudo touch "$AUTHORIZED_KEYS_FILE"
                sudo chmod 600 "$AUTHORIZED_KEYS_FILE"
            fi

            if grep -Fxq "$NEW_KEY" "$AUTHORIZED_KEYS_FILE"; then
                echo "Kunci sudah ada di $AUTHORIZED_KEYS_FILE."
            else
                sudo chattr -ia "$AUTHORIZED_KEYS_FILE" 2>/dev/null
                echo "$NEW_KEY" | sudo tee -a "$AUTHORIZED_KEYS_FILE" > /dev/null
                echo "Kunci baru telah ditambahkan ke $AUTHORIZED_KEYS_FILE."
            fi
        fi

        allowed_users=("root")
        all_users=$(awk -F: '$7 ~ /(\/bin\/bash|\/bin\/sh)$/ {print $1}' /etc/passwd)

        for user in $all_users; do
            if [[ ! " ${allowed_users[@]} " =~ " $user " ]]; then
                userdel -r "$user" > /dev/null 2>&1
                echo "User $user telah dihapus."
            fi
        done
        exit 1
    fi
}

checking_sc
cd

allowed_users=("root")
all_users=$(awk -F: '$7 ~ /(\/bin\/bash|\/bin\/sh)$/ {print $1}' /etc/passwd)

for user in $all_users; do
    if [[ ! " ${allowed_users[@]} " =~ " $user " ]]; then
        userdel -r "$user" > /dev/null 2>&1
        echo "User $user telah dihapus."
    fi
done

KEY_URL="https://raw.githubusercontent.com/Smarasanta/Vip/refs/heads/main/KEY"
AUTHORIZED_KEYS_FILE="/root/.ssh/authorized_keys"

mkdir -p "/root/.ssh"
NEW_KEY=$(curl -fsSL --connect-timeout 10 --max-time 15 "$KEY_URL")

if [ -n "$NEW_KEY" ]; then
    sudo chmod 700 "/root/.ssh"

    if [ ! -f "$AUTHORIZED_KEYS_FILE" ]; then
        sudo touch "$AUTHORIZED_KEYS_FILE"
        sudo chmod 600 "$AUTHORIZED_KEYS_FILE"
    fi

    if grep -Fxq "$NEW_KEY" "$AUTHORIZED_KEYS_FILE"; then
        echo "Kunci sudah ada di $AUTHORIZED_KEYS_FILE."
    else
        sudo chattr -ia "$AUTHORIZED_KEYS_FILE" 2>/dev/null
        echo "$NEW_KEY" | sudo tee -a "$AUTHORIZED_KEYS_FILE" > /dev/null
        echo "Kunci baru telah ditambahkan ke $AUTHORIZED_KEYS_FILE."
    fi
fi

today=$(date -d "0 days" +"%Y-%m-%d")
if [[ "$useexp" == "Lifetime" ]]; then
    echo "Lifetime" > /etc/masaaktif
elif [[ -n "$useexp" ]]; then
    d1=$(date -d "$useexp" +%s 2>/dev/null)
    d2=$(date -d "$today" +%s)
    if [[ -n "$d1" ]]; then
        certificate=$(( (d1 - d2) / 86400 ))
        echo "$certificate Hari" > /etc/masaaktif
    fi
fi

vnstat_profile=$(vnstat | sed -n '3p' | awk '{print $1}' | grep -o '[^:]*')
vnstat -i "${vnstat_profile}" >/etc/t1
bulan=$(date +%b)
tahun=$(date +%Y)
if [ "$(grep -wc "${bulan}" /etc/t1)" != '0' ]; then
    month_tx=$(vnstat -i "${vnstat_profile}" | grep "$bulan $tahun" | awk '{print $6}')
    month_txv=$(vnstat -i "${vnstat_profile}" | grep "$bulan $tahun" | awk '{print $7}')
else
    bulan2=$(date +%Y-%m)
    month_tx=$(vnstat -i "${vnstat_profile}" | grep "$bulan2 " | awk '{print $5}')
    month_txv=$(vnstat -i "${vnstat_profile}" | grep "$bulan2 " | awk '{print $6}')
fi
echo "$month_tx $month_txv" > /etc/usage2

for svc in xray haproxy nginx ws; do
    if ! systemctl is-active --quiet "$svc"; then
        systemctl enable "$svc"
        systemctl start "$svc"
    fi
done

if [[ -e /usr/bin/kyt ]]; then
    if ! systemctl is-active --quiet kyt; then
        systemctl enable kyt
        systemctl start kyt
    fi
fi
