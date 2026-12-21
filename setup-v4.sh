#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6

# ==========================
# WARNA & KONSTANTA
# ==========================
Green="\e[92;1m"
UK='\e[38;5;99m'
f="\033[1;97;41m"
y='\033[1;33m'
Suffix='\e[0m'
RED="\033[1;31m"
YELLOW="\033[33m"
BLUE="\033[36m"
WHITE="\033[1;37m"
FONT="\033[0m"
GREENBG="\033[42;37m"
REDBG="\033[41;37m"
OK="${Green}--->${FONT}"
ERROR="${RED}[ERROR]${FONT}"
GRAY="\e[1;30m"
NC='\033[0m'
red='\e[1;31m'
green='\e[0;32m'

TIME=$(date '+%d %b %Y')
IP_FILE="/usr/bin/.ipvps"
ENV_FILE="/etc/sps.env"
ENV_DRIVE_URL="https://drive.google.com/uc?export=download&id=1pl7lldZURr70Q68Hk6RksCSUnoTrzvHM"
TIMES=10

if [[ "${EUID}" -ne 0 ]]; then
    echo -e "${ERROR} Kamu harus menjalankan script ini sebagai root!"
    exit 1
fi

# ==========================
# DETEKSI IP & LOAD CONFIG ENV
# ==========================
MYIP=$(curl -sL --max-time 10 ip.dekaa.my.id)
if [[ -z "$MYIP" ]]; then
    echo -e "${ERROR} Gagal mendeteksi IP publik VPS."
    exit 1
fi
echo "$MYIP" > "$IP_FILE"
export IP="$MYIP"

# Pastikan paket dasar untuk fetch tersedia sebelum cek izin
if ! command -v wget >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
    apt-get update -y && apt-get install -y wget curl
fi

# Ambil environment variables dari Google Drive secara aman (tanpa eval langsung)
wget -qO "$ENV_FILE" --max-redirect=10 "$ENV_DRIVE_URL"
if [[ -s "$ENV_FILE" ]] && grep -q "^export REPO=" "$ENV_FILE"; then
    chmod 600 "$ENV_FILE"
    # shellcheck disable=SC1090
    source "$ENV_FILE"
else
    echo -e "${ERROR} Gagal mengunduh konfigurasi environment (sps.env) atau file bukan format export yang valid."
    rm -f "$ENV_FILE"
    exit 1
fi

# ==========================
# CEK IZIN IP & MASA AKTIF
# Format izin GitHub: ### <username> <YYYY-MM-DD> <IP>
# ==========================
IZIN_URL="${IZIN:-https://raw.githubusercontent.com/Smarasanta/izin/main/ip}"
IZIN_LINE=$(curl -sS --max-time 10 "$IZIN_URL" | awk -v ip="$MYIP" '$1 == "###" && $4 == ip {print; exit}')

if [[ -z "$IZIN_LINE" ]]; then
    clear
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e "\033[41;1m ⚠️       AKSES DITOLAK          ⚠️ \033[0m"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e ""
    echo -e "        \033[91;1m❌ SCRIPT LOCKED ❌\033[0m"
    echo -e ""
    echo -e "  \033[0;33m🔒 VPS\033[0m $MYIP \033[0;33mTidak Terdaftar / Gagal Koneksi\033[0m"
    echo -e "  \033[0;33m💡 Beli izin resmi hanya dari Admin!\033[0m"
    echo -e ""
    echo -e "  \033[92;1m📞 Contact Admin:\033[0m"
    echo -e "  \033[96m🌍 Telegram: https://t.me/bukanseller\033[0m"
    echo -e "  \033[96m📱 WhatsApp: https://wa.me/6285161256106\033[0m"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    exit 1
fi

username=$(echo "$IZIN_LINE" | awk '{print $2}')
exp=$(echo "$IZIN_LINE" | awk '{print $3}')
ALLOWED_IP=$(echo "$IZIN_LINE" | awk '{print $4}')
today=$(date +"%Y-%m-%d")

exp_sec=$(date -d "$exp" +%s 2>/dev/null || echo 0)
today_sec=$(date -d "$today" +%s)

if [[ "$today_sec" -gt "$exp_sec" ]]; then
    clear
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e "\033[41;1m ⚠️     MASA AKTIF SUDAH HABIS   ⚠️ \033[0m"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e "  \033[0;33mIP:\033[0m $MYIP | \033[0;33mUser:\033[0m $username | \033[0;33mExpired:\033[0m $exp"
    echo -e "  \033[92;1m📞 Contact Admin:\033[0m https://t.me/bukanseller"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    exit 1
fi

clear
echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
echo -e "\033[42;97m ⚠️       ACCESS ACCEPTED         ⚠️ \033[0m"
echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
echo -e "  User: ${green}${username}${NC} | IP: ${green}${MYIP}${NC} | Exp: ${green}${exp}${NC}"
sleep 1

apt-get update -y
apt-get upgrade -y
apt-get install -y sudo wget curl ncurses-bin lolcat ruby
if ! command -v lolcat >/dev/null 2>&1; then
    gem install lolcat
fi

URL="https://api.telegram.org/bot${KEY}/sendMessage"
NET=$(ip -o -4 route show to default | awk '{print $5}' | head -n1)
[[ -z "$NET" ]] && NET="eth0"

function Banner_Newbie {
    clear
    echo -e " ${UK}┌──────────────────────────────────────────┐${Suffix}"
    echo -e "   ${y}${f}            SABDO PALON STORE           ${NC}"
    echo -e " ${UK}└──────────────────────────────────────────┘${Suffix}"
    echo -e " ${UK}┌──────────────────────────────────────────┐${Suffix}"
    echo -e " ${UK}│${NC}${WHITE}     Welcome To SPS Script Installer ${NC}"
    echo -e " ${UK}│${NC}${WHITE} This Will Quick Setup VPN On Your Server${NC}"
    echo -e " ${UK}│${NC}${WHITE}     Author : SABDO PALON [ GALANG F ] ${NC}"
    echo -e " ${UK}│${NC}${WHITE}          © Recode By SPS [ 2026 ] ${NC}"
    echo -e " ${UK}└──────────────────────────────────────────┘${Suffix}"
}

Banner_Newbie

ARCH=$(uname -m | awk '{print $1}')
if [[ "$ARCH" == "x86_64" ]]; then
    echo -e "${OK} Your Architecture Is Supported ( ${green}${ARCH}${NC} )"
else
    echo -e "${ERROR} Your Architecture Is Not Supported ( ${YELLOW}${ARCH}${NC} )"
    exit 1
fi

OS_ID=$(grep -w ID /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')
OS_PRETTY=$(grep -w PRETTY_NAME /etc/os-release | head -n1 | cut -d= -f2- | tr -d '"')
if [[ "$OS_ID" == "ubuntu" || "$OS_ID" == "debian" ]]; then
    echo -e "${OK} Your OS Is Supported ( ${green}${OS_PRETTY}${NC} )"
else
    echo -e "${ERROR} Your OS Is Not Supported ( ${YELLOW}${OS_PRETTY}${NC} )"
    exit 1
fi

echo -e "${OK} IP Address ( ${green}${IP}${NC} )"
echo ""

if [[ "$(systemd-detect-virt)" == "openvz" ]]; then
    echo -e "${ERROR} OpenVZ is not supported"
    exit 1
fi

mkdir -p /etc/xray /usr/local/sbin
echo " "
echo -e "${green}┌──────────────────────────────────────────┐${NC}"
echo -e "${green}│              MASUKKAN NAMA KAMU          │${NC}"
echo -e "${green}└──────────────────────────────────────────┘${NC}"
echo " "
until [[ $name =~ ^[a-zA-Z0-9_.-]+$ ]]; do
    read -rp "Masukan Nama Kamu Disini tanpa spasi : " -e name
done
echo "SABDO PALON STORE" > /etc/xray/username

# Simpan data izin lokal
echo "$username" > /usr/bin/user
echo "$exp" > /usr/local/sbin/e

DAYS_LEFT=$(( (exp_sec - today_sec) / 86400 ))
EXP="$DAYS_LEFT"
Info="(${green}Active${NC})"
Error="(${RED}Expired${NC})"
sts="${Info}"

clear
start=$(date +%s)

secs_to_human() {
    echo "Installation time : $((${1} / 3600)) hours $(((${1} / 60) % 60)) minute's $((${1} % 60)) seconds"
}

function print_ok() {
    echo -e "${OK} ${BLUE} $1 ${FONT}"
}

function print_install() {
    echo -e " ${green} =============================== ${FONT}"
    echo -e " ${YELLOW} # $1 ${FONT}"
    echo -e " ${green} =============================== ${FONT}"
    sleep 1
}

function print_error() {
    echo -e "${ERROR} ${REDBG} $1 ${FONT}"
}

function print_success() {
    if [[ 0 -eq $? ]]; then
        echo -e " ${green} =============================== ${FONT}"
        echo -e " ${Green} # $1 berhasil dipasang ${FONT}"
        echo -e " ${green} =============================== ${FONT}"
        sleep 1
    fi
}

function first_setup() {
    print_install "Membuat direktori xray & setup awal"
    echo "$MYIP" > /etc/xray/ipvps
    touch /etc/xray/domain
    mkdir -p /var/log/xray /var/lib/kyt
    chown www-data:www-data /var/log/xray
    chmod 755 /var/log/xray
    touch /var/log/xray/access.log /var/log/xray/error.log

    timedatectl set-timezone Asia/Jakarta
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections

    echo "Setup Dependencies ${OS_PRETTY}"
    apt-get install -y haproxy
    print_success "Directory Xray & HAProxy"
}

function nginx_install() {
    print_install "Setup nginx For OS Is ${OS_PRETTY}"
    apt-get install -y nginx
    print_success "Nginx"
}

function base_package() {
    print_install "Menginstall Packet Yang Dibutuhkan"
    apt-get install -y at zip pwgen openssl socat cron bash-completion figlet ntpdate
    ntpdate pool.ntp.org || true
    apt-get dist-upgrade -y
    apt-get clean all
    apt-get autoremove -y
    apt-get install -y debconf-utils util-linux bsdmainutils
    apt-get remove --purge -y exim4 apache2 stunnel4 stunnel
    apt-get install -y --no-install-recommends software-properties-common

    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections

    apt-get -y install \
        gawk iptables iptables-persistent netfilter-persistent ruby libxml-parser-perl \
        squid nmap screen curl jq bzip2 gzip coreutils rsyslog iftop htop unzip net-tools \
        sed gnupg gnupg1 bc apt-transport-https build-essential dirmngr \
        neofetch lsof openvpn easy-rsa fail2ban tmux \
        xz-utils gnupg2 dnsutils lsb-release chrony libnss3-dev libnspr4-dev pkg-config libpam0g-dev \
        libcap-ng-dev libcap-ng-utils libselinux1-dev libcurl4-openssl-dev flex bison make \
        libnss3-tools libevent-dev xl2tpd git speedtest-cli p7zip-full libjpeg-dev \
        zlib1g-dev python3-full shc nodejs php php-fpm php-cli php-mysql

    systemctl enable chrony --now
    chronyc sourcestats -v || true
    chronyc tracking -v || true
    print_success "Packet Yang Dibutuhkan"
}

function pasang_domain() {
    clear
    echo -e "    ----------------------------------"
    echo -e "   |\e[1;32mPlease Select a Domain Type Below \e[0m|"
    echo -e "    ----------------------------------"
    echo -e "     \e[1;32m1)\e[0m Your Domain"
    echo -e "     \e[1;32m2)\e[0m Random Domain / Pointing Otomatis"
    echo -e "   ------------------------------------"
    read -rp "   Please select numbers 1-2 : " host
    echo ""
    if [[ "$host" == "1" ]]; then
        clear
        echo -e "   \e[1;36m_______________________________${NC}"
        echo -e "   \e[1;32m      INPUT YOUR DOMAIN ${NC}"
        echo -e "   \e[1;36m_______________________________${NC}"
        echo ""
        read -rp "   INPUT YOUR DOMAIN  : " host1
        mkdir -p /var/lib/kyt /etc/xray
        echo "IP=${host1}" > /var/lib/kyt/ipvps.conf
        echo "$host1" > /etc/xray/domain
        echo "$host1" > /root/domain
    else
        echo -e "   \e[1;36m_______________________________${NC}"
        echo -e "   \e[1;32m   INPUT SUBDOMAIN / POINTING   ${NC}"
        echo -e "   \e[1;36m_______________________________${NC}"
        echo ""
        read -rp "   INPUT YOUR DOMAIN  : " dnss
        mkdir -p /var/lib/kyt /etc/xray
        echo "$dnss" > /root/domain
        echo "$dnss" > /etc/xray/domain
        echo "IP=$dnss" > /var/lib/kyt/ipvps.conf
        wget -q "${REPO}install/pointing.sh" -O /root/pointing.sh && chmod +x /root/pointing.sh && /root/pointing.sh
        rm -f /root/pointing.sh
    fi
}

function restart_system() {
    local domain ISP CITY TEXT
    domain=$(cat /etc/xray/domain 2>/dev/null)
    ISP=$(cat /etc/xray/isp 2>/dev/null)
    CITY=$(cat /etc/xray/city 2>/dev/null)
    TEXT="
<code>────────────────────
⚡AUTOSCRIPT PREMIUM⚡
────────────────────
Owner    : ${username}
Domain   : ${domain}
IPVPS    : ${MYIP}
ISP      : ${ISP}
CITY     : ${CITY}
Time     : ${TIME}
Exp Sc.  : ${EXP} Days (${exp})
────────────────────
    DATA LOGIN VPS
────────────────────
User    : root
────────────────────
 SABDO PALON SCRIPT
────────────────────
Automatic Notification from Github</code>
"'&reply_markup={"inline_keyboard":[[{"text":"🔥ᴏʀᴅᴇʀ","url":"https://t.me/Smarasanta01"},{"text":"🔥GRUP","url":"https://wa.me/6285161256106"}]]}'
    curl -s --max-time "$TIMES" -d "chat_id=${CHATID}&disable_web_page_preview=1&text=${TEXT}&parse_mode=html" "$URL" >/dev/null
}

function pasang_ssl() {
    print_install "Memasang SSL Pada Domain"
    rm -rf /etc/xray/xray.key /etc/xray/xray.crt
    domain=$(cat /root/domain)
    STOPWEBSERVER=$(lsof -i:80 | awk 'NR==2 {print $1}')
    [[ -n "$STOPWEBSERVER" ]] && systemctl stop "$STOPWEBSERVER" || true
    systemctl stop nginx haproxy 2>/dev/null || true

    mkdir -p /root/.acme.sh
    curl -s https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
    chmod +x /root/.acme.sh/acme.sh
    /root/.acme.sh/acme.sh --upgrade --auto-upgrade
    /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
    /root/.acme.sh/acme.sh --issue -d "$domain" --standalone -k ec-384
    /root/.acme.sh/acme.sh --installcert -d "$domain" --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key --ecc

    chmod 777 /etc/xray/xray.key
    print_success "SSL Certificate"
}

function make_folder_xray() {
    rm -f /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db \
          /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    mkdir -p /etc/bot /etc/xray /etc/vmess /etc/vless /etc/trojan /etc/shadowsocks /etc/ssh \
             /usr/bin/xray /var/log/xray /var/www/html \
             /etc/kyt/limit/vmess/ip /etc/kyt/limit/vless/ip /etc/kyt/limit/trojan/ip /etc/kyt/limit/ssh/ip \
             /etc/limit/vmess /etc/limit/vless /etc/limit/trojan /etc/limit/ssh /etc/github
    chmod 755 /var/log/xray
    touch /etc/xray/domain /var/log/xray/access.log /var/log/xray/error.log \
          /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db \
          /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    for db in /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db; do
        echo "& plughin Account" >> "$db"
    done
}

function install_xray() {
    print_install "Core Xray 25.10.15"
    mkdir -p /run/xray
    chown www-data:www-data /run/xray
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install --version 25.10.15
    wget -qO /etc/xray/config.json "${REPO}install/newbie.json"
    chown -R www-data:www-data /etc/xray /var/log/xray

    cat > /etc/systemd/system/runn.service <<EOF
[Unit]
Description=casper9
After=network.target

[Service]
Type=simple
ExecStartPre=-/usr/bin/mkdir -p /var/run/xray
ExecStart=/usr/bin/chown www-data:www-data /var/run/xray
Restart=on-abort

[Install]
WantedBy=multi-user.target
EOF

    domain=$(cat /etc/xray/domain)
    curl -s "ipinfo.io/city?token=75082b4831f909" > /etc/xray/city
    curl -s "ipinfo.io/org?token=75082b4831f909" | cut -d " " -f 2-10 > /etc/xray/isp

    print_install "Memasang Konfigurasi HAProxy & Nginx"
    wget -qO /etc/haproxy/haproxy.cfg "${REPO}install/haproxy.cfg"
    wget -qO /etc/nginx/conf.d/xray.conf "${REPO}install/xray.conf"
    sed -i "s/xxx/${domain}/g" /etc/haproxy/haproxy.cfg
    sed -i "s/xxx/${domain}/g" /etc/nginx/conf.d/xray.conf
    curl -sS "${REPO}install/nginx.conf" > /etc/nginx/nginx.conf
    cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
    chmod 600 /etc/haproxy/hap.pem

    rm -rf /etc/systemd/system/xray.service.d
    cat > /etc/systemd/system/xray.service <<EOF
[Unit]
Description=Xray Service
Documentation=https://github.com/XTLS/Xray-core
After=network.target nss-lookup.target

[Service]
User=www-data
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/usr/local/bin/xray run -config /etc/xray/config.json
Restart=on-failure
RestartPreventExitStatus=23
LimitNPROC=10000
LimitNOFILE=1000000

[Install]
WantedBy=multi-user.target
EOF
    print_success "Konfigurasi Xray, HAProxy & Nginx"
}

function ssh() {
    print_install "Memasang Password SSH"
    curl -sS "${REPO}install/password" | openssl aes-256-cbc -d -a -pass pass:Smarasanta -pbkdf2 > /etc/pam.d/common-password
    chmod 644 /etc/pam.d/common-password
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
    sed -i 's/^AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config
    print_success "Password SSH"
}

function udp_mini() {
    print_install "Memasang Service Limit Quota & BadVPN"
    wget -q "${REPO}install/limit.sh" -O /root/limit.sh && chmod +x /root/limit.sh && /root/limit.sh
    rm -f /root/limit.sh
    wget -qO /usr/bin/limit-ip "${REPO}install/limit-ip"
    sed -i 's/\r//' /usr/bin/limit-ip
    chmod +x /usr/bin/limit-ip

    for svc in vmip vlip trip; do
        cat > "/etc/systemd/system/${svc}.service" <<EOF
[Unit]
Description=Limit IP ${svc}
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/limit-ip ${svc}
Restart=always

[Install]
WantedBy=multi-user.target
EOF
    done

    wget -qO /usr/sbin/badvpn "${REPO}install/badvpn"
    chmod +x /usr/sbin/badvpn
    for n in 1 2 3; do
        wget -qO "/etc/systemd/system/badvpn${n}.service" "${REPO}install/badvpn${n}.service"
    done
    systemctl daemon-reload
    for n in 1 2 3; do
        systemctl enable --now "badvpn${n}" || true
    done
    print_success "Quota & BadVPN Service"
}

function ssh_slow() {
    print_install "Memasang modul SlowDNS Server"
    wget -q "${REPO}slowdns/installsl.sh" -O /root/installsl.sh
    chmod +x /root/installsl.sh
    /root/installsl.sh | tee /root/install.log
    rm -f /root/installsl.sh
    print_success "SlowDNS"
}

function ins_SSHD() {
    print_install "Memasang Konfigurasi SSHD"
    sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/g' /etc/ssh/sshd_config
    sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config
    for port in 22 500 2223 51443 58080 200; do
        if ! grep -qE "^Port ${port}\b" /etc/ssh/sshd_config; then
            echo "Port ${port}" >> /etc/ssh/sshd_config
        fi
    done
    if ! grep -qE "^Banner /etc/issue.net" /etc/ssh/sshd_config; then
        echo "Banner /etc/issue.net" >> /etc/ssh/sshd_config
    fi
    if sshd -t 2>/dev/null; then
        systemctl restart ssh || /etc/init.d/ssh restart
    else
        echo "[WARN] sshd_config error, cek dengan sshd -t"
    fi
    print_success "SSHD"
}

function ins_dropbear() {
    print_install "Menginstall Dropbear"
    apt-get install -y dropbear
    wget -qO /etc/default/dropbear "${REPO}install/dropbear"
    systemctl restart dropbear || /etc/init.d/dropbear restart
    print_success "Dropbear"
}

function ins_vnstat() {
    print_install "Menginstall Vnstat"
    apt-get -y install vnstat libsqlite3-dev >/dev/null 2>&1
    wget -q https://humdi.net/vnstat/vnstat-2.6.tar.gz -O /root/vnstat-2.6.tar.gz
    tar zxf /root/vnstat-2.6.tar.gz -C /root
    (
        cd /root/vnstat-2.6 && ./configure --prefix=/usr --sysconfdir=/etc && make && make install
    )
    vnstat -u -i "$NET" || true
    sed -i "s/Interface \"eth0\"/Interface \"${NET}\"/g" /etc/vnstat.conf
    chown -R vnstat:vnstat /var/lib/vnstat
    systemctl enable --now vnstat
    rm -rf /root/vnstat-2.6.tar.gz /root/vnstat-2.6
    print_success "Vnstat"
}

function ins_openvpn() {
    print_install "Menginstall OpenVPN"
    wget -q "${REPO}install/vpn.sh" -O /root/vpn.sh && chmod +x /root/vpn.sh && /root/vpn.sh
    rm -f /root/vpn.sh
    print_success "OpenVPN"
}

function ins_backup() {
    print_install "Memasang Backup Server"
    apt-get install -y rclone
    mkdir -p /root/.config/rclone
    curl -sS "${REPO}install/rclone.conf" | openssl aes-256-cbc -d -a -pass pass:Smarasanta -pbkdf2 > /root/.config/rclone/rclone.conf
    chmod 600 /root/.config/rclone/rclone.conf

    git clone https://github.com/magnific0/wondershaper.git /tmp/wondershaper
    (cd /tmp/wondershaper && make install)
    rm -rf /tmp/wondershaper

    echo > /home/files
    wget -q "${REPO}install/ipserver" -O /root/ipserver && chmod +x /root/ipserver && /root/ipserver
    rm -f /root/ipserver
    print_success "Backup Server"
}

function ins_swab() {
    print_install "Memasang Swap 1 GB"
    gotop_latest="$(curl -s https://api.github.com/repos/xxxserxxx/gotop/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
    gotop_link="https://github.com/xxxserxxx/gotop/releases/download/v${gotop_latest}/gotop_v${gotop_latest}_linux_amd64.deb"
    curl -sL "$gotop_link" -o /tmp/gotop.deb
    dpkg -i /tmp/gotop.deb >/dev/null 2>&1 || true
    rm -f /tmp/gotop.deb

    if [[ ! -f /swapfile ]]; then
        dd if=/dev/zero of=/swapfile bs=1024 count=1048576
        mkswap /swapfile
        chown root:root /swapfile
        chmod 0600 /swapfile
        swapon /swapfile
        if ! grep -q "/swapfile" /etc/fstab; then
            echo "/swapfile      swap swap   defaults    0 0" >> /etc/fstab
        fi
    fi

    chronyd -q 'server 0.id.pool.ntp.org iburst' || true
    wget -q "${REPO}install/bbr.sh" -O /root/bbr.sh && chmod +x /root/bbr.sh && /root/bbr.sh
    rm -f /root/bbr.sh
    print_success "Swap 1 GB & BBR"
}

function ins_Fail2ban() {
    print_install "Menginstall Fail2ban"
    mkdir -p /usr/local/ddos
    wget -qO /etc/issue.net "${REPO}install/issue.net"
    wget -q "${REPO}install/setrsyslog.sh" -O /root/setrsyslog.sh && chmod +x /root/setrsyslog.sh && /root/setrsyslog.sh
    rm -f /root/setrsyslog.sh
    print_success "Fail2ban"
}

function ins_epro() {
    print_install "Menginstall ePro WebSocket Proxy"
    wget -q "${REPO}sshws/insshws.sh" -O /root/insshws.sh && chmod +x /root/insshws.sh && /root/insshws.sh
    rm -f /root/insshws.sh
    mkdir -p /usr/local/share/xray
    wget -qO /usr/local/share/xray/geosite.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat"
    wget -qO /usr/local/share/xray/geoip.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat"

    for str in "get_peers" "announce_peer" "find_node" "BitTorrent" "BitTorrent protocol" \
               "peer_id=" ".torrent" "announce.php?passkey=" "torrent" "announce" "info_hash"; do
        iptables -C FORWARD -m string --string "$str" --algo bm -j DROP 2>/dev/null || \
        iptables -A FORWARD -m string --string "$str" --algo bm -j DROP
    done
    for p in 22 500 2223 51443 58080 200; do
        iptables -C INPUT -p tcp --dport "$p" -j ACCEPT 2>/dev/null || \
        iptables -I INPUT -p tcp --dport "$p" -j ACCEPT
    done
    iptables-save > /etc/iptables.up.rules
    netfilter-persistent save
    netfilter-persistent reload
    apt-get autoclean -y >/dev/null 2>&1
    apt-get autoremove -y >/dev/null 2>&1
    print_success "ePro WebSocket Proxy"

    print_install "Menginstall UDP-CUSTOM"
    rm -rf /root/udp
    mkdir -p /root/udp
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime

    wget -q --show-progress --load-cookies /tmp/cookies.txt \
        "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1Alr7rbAPlUEWh5i8j6iZ0HswuRsZZ_OV' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1Alr7rbAPlUEWh5i8j6iZ0HswuRsZZ_OV" \
        -O /root/udp/udp-custom && rm -f /tmp/cookies.txt
    chmod +x /root/udp/udp-custom

    wget -q --show-progress --load-cookies /tmp/cookies.txt \
        "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1_XNXsufQXzcTUVVKQoBeX5Ig0J7GngGM' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1_XNXsufQXzcTUVVKQoBeX5Ig0J7GngGM" \
        -O /root/udp/config.json && rm -f /tmp/cookies.txt
    chmod 644 /root/udp/config.json

    cat > /etc/systemd/system/udp-custom.service <<EOF
[Unit]
Description=UDP Custom by ePro Dev. Team

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
    systemctl daemon-reload
    systemctl enable --now udp-custom || true
    print_success "UDP-CUSTOM"
}

function ins_restart() {
    print_install "Restarting All Packet"
    systemctl daemon-reload
    for svc in nginx xray runn rc-local dropbear openvpn cron haproxy netfilter-persistent ws fail2ban udp-custom ssh vnstat; do
        systemctl enable --now "$svc" 2>/dev/null || true
        systemctl restart "$svc" 2>/dev/null || true
    done
    rm -f /root/openvpn /root/key.pem /root/cert.pem
    print_success "All Packet"
}

function menu() {
    print_install "Memasang Menu Packet"
    wget -q "${REPO}menu/update.sh" -O /root/update.sh && chmod +x /root/update.sh && /root/update.sh
    rm -f /root/update.sh
}

function profile() {
    cat > /root/.profile <<'EOF'
if [ "$BASH" ]; then
    if [ -f ~/.bashrc ]; then
        . ~/.bashrc
    fi
fi
mesg n || true
command -v menu >/dev/null 2>&1 && menu
EOF

    cat > /etc/cron.d/xp_otm <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 0 * * * root /usr/local/sbin/xp
END

    cat > /etc/cron.d/bckp_otm <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 22 * * * root /usr/local/sbin/backup
END

    cat > /etc/cron.d/cpu_otm <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
*/5 * * * * root /usr/bin/autocpu
END

    wget -qO /usr/bin/autocpu "${REPO}install/autocpu.sh" && chmod +x /usr/bin/autocpu

    cat > /etc/cron.d/xp_sc <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
1 0 * * * root /usr/local/sbin/expsc
END

    cat > /etc/cron.d/logclean <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
*/10 * * * * root truncate -s 0 /var/log/syslog && truncate -s 0 /var/log/nginx/error.log && truncate -s 0 /var/log/nginx/access.log && truncate -s 0 /var/log/xray/error.log && truncate -s 0 /var/log/xray/access.log
END

    cat > /etc/cron.d/daily_reboot <<'END'
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
5 0 * * * root /sbin/reboot
END

    cat > /etc/xray/.lock.db <<'END'
#vmess
#vless
#trojan
END

    cat > /home/daily_reboot <<'END'
5
END

    cat > /etc/systemd/system/rc-local.service <<'EOF'
[Unit]
Description=/etc/rc.local Compatibility
Documentation=man:systemd-rc-local-generator(8)
ConditionPathExists=/etc/rc.local
After=network.target

[Service]
Type=forking
ExecStart=/etc/rc.local start
RemainAfterExit=yes
TimeoutSec=0
StandardOutput=tty
StandardError=tty

[Install]
WantedBy=multi-user.target
EOF

    grep -qxF "/bin/false" /etc/shells || echo "/bin/false" >> /etc/shells
    grep -qxF "/usr/sbin/nologin" /etc/shells || echo "/usr/sbin/nologin" >> /etc/shells

    cat > /etc/rc.local <<'EOF'
#!/bin/bash
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
systemctl restart netfilter-persistent
exit 0
EOF
    chmod +x /etc/rc.local
    systemctl restart cron
    print_success "Menu Packet & Cron"
}

function enable_services() {
    print_install "Enable Service"
    systemctl daemon-reload
    systemctl enable --now rc-local cron netfilter-persistent
    systemctl restart nginx xray cron haproxy
    print_success "Enable Service"
}

function instal() {
    first_setup
    nginx_install
    base_package
    make_folder_xray
    pasang_ssl
    install_xray
    ssh
    udp_mini
    ssh_slow
    ins_SSHD
    ins_dropbear
    ins_vnstat
    ins_openvpn
    ins_backup
    ins_swab
    ins_Fail2ban
    ins_epro
    ins_restart
    menu
    profile
    enable_services
    restart_system
}

fun_bar() {
    local CMD="$1"
    local LOG_FILE="${HOME}/output.log"
    : > "$LOG_FILE"

    (
        [[ -e "${HOME}/fim" ]] && rm -f "${HOME}/fim"
        $CMD >> "$LOG_FILE" 2>&1
        touch "${HOME}/fim"
    ) &

    tput civis
    echo -ne "  Proses Menginstal File - ["

    while true; do
        for ((i = 0; i < 10; i++)); do
            echo -ne "#"
            sleep 0.1
            if [[ -e "${HOME}/fim" ]]; then
                rm -f "${HOME}/fim"
                break 2
            fi
        done
        tput cr
        tput el
        echo -ne "  Proses Menginstal File - ["
        for ((j = 0; j < 10; j++)); do echo -ne "#"; done
    done

    echo -e "] - Success !"
    tput cnorm
}

Banner_Newbie
pasang_domain
Banner_Newbie
print_install "Proses Memasang Script Tunneling"
fun_bar 'instal'
print_success "Script Selesai Dipasang"

echo ""
rm -rf /root/menu /root/*.zip /root/*.sh /root/LICENSE /root/README.md /root/domain
Banner_Newbie
secs_to_human "$(($(date +%s) - start))"
hostnamectl set-hostname "$username"
echo -e ""
echo -e " \033[96m==========================\033[0m"
echo -e " \033[92m      INSTALL SUCCESS     \033[0m"
echo -e " \033[96m==========================\033[0m"
echo -e ""
sleep 2
read -rp "Press [ Enter ] TO REBOOT"
clear
figlet "BYE BYE" | lolcat
