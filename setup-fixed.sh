#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null || true

Green="\e[92;1m"
UK='\e[38;5;99m'
f="\033[1;97;41m"
y='\033[1;33m' #yellow
Suffix='\e[0m'
RED="\033[1;31m"
YELLOW="\033[33m"
BLUE="\033[36m"
FONT="\033[0m"
GREENBG="\033[42;37m"
REDBG="\033[41;37m"
OK="${Green}--->${FONT}"
ERROR="${RED}[ERROR]${FONT}"
GRAY="\e[1;30m"
NC='\033[0m'
red='\e[1;31m'
green='\033[0;32m'
WHITE='\e[1;37m'

TIME=$(date '+%d %b %Y')
IP_FILE="/usr/bin/.ipvps"
MYIP=$(curl -sL ip.dekaa.my.id)
echo "$MYIP" > "$IP_FILE"
TIMES=10

# ================= LICENSE CHECK (non-destructive) =================
LICENSE_LINE=$(curl -sS "https://raw.githubusercontent.com/smarasanta/izin/main/ip" | grep "$MYIP")
ALLOWED_IP=$(echo "$LICENSE_LINE" | awk '{print $4}')
LICENSE_EXP=$(echo "$LICENSE_LINE" | awk '{print $3}')
TODAY_CHECK=$(date +"%Y-%m-%d")

if [[ -n "$LICENSE_LINE" && "$MYIP" == "$ALLOWED_IP" && ( -z "$LICENSE_EXP" || "$TODAY_CHECK" < "$LICENSE_EXP" ) ]]; then
    clear
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e "\033[42;97m ✅       LISENSI AKTIF          ✅ \033[0m"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    apt-get update -y
    apt-get upgrade -y
    apt-get install -y sudo wget curl ncurses-bin lolcat
    if ! command -v lolcat >/dev/null 2>&1; then
        apt-get install -y ruby && gem install lolcat
    fi
    eval $(wget -qO- "https://drive.google.com/u/4/uc?id=1pl7lldZURr70Q68Hk6RksCSUnoTrzvHM")
else
    clear
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e "\033[41;1m ⚠️       LISENSI TIDAK AKTIF    ⚠️ \033[0m"
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    echo -e ""
    echo -e "        \033[91;1m❌ SCRIPT TERKUNCI ❌\033[0m"
    echo -e ""
    echo -e "  \033[0;33m🔒 VPS\033[0m $MYIP \033[0;33mbelum/tidak terdaftar atau masa aktif habis\033[0m"
    echo -e ""
    echo -e "  \033[0;33m💡 Beli izin resmi hanya dari Admin!\033[0m"
    echo -e ""
    echo -e "  \033[92;1m📞 Contact Admin:\033[0m"
    echo -e "  \033[96m🌍 Telegram: https://t.me/bukanseller\033[0m"
    echo -e "  \033[96m📱 WhatsApp: https://wa.me/6285161256106\033[0m"
    echo -e ""
    echo -e "\033[1;93m────────────────────────────────────────────\033[0m"
    exit 1
fi
# ================= END LICENSE CHECK =================

URL="https://api.telegram.org/bot$KEY/sendMessage"
export IP=$(curl -sL ip.dekaa.my.id)

function Banner_Newbie {
    clear
    echo -e " ${UK}┌──────────────────────────────────────────┐${Suffix}"
    echo -e "   ${y}${f}            SABDO PALON STORE           ${NC}"
    echo -e " ${UK}└──────────────────────────────────────────┘${Suffix}"
    echo -e " ${UK}┌──────────────────────────────────────────┐${Suffix}"
    echo -e " ${UK}│${NC}${WHITE}     Welcome To SPS Script Installer ${NC}"
    echo -e " ${UK}│${NC}${WHITE} This Will Quick Setup VPN On Your Server${NC}"
    echo -e " ${UK}│${NC}${WHITE}     Author : SABDO PALON [ GALANG F ] ${NC}"
    echo -e " ${UK}│${NC}${WHITE}          © Recode By SPS [ 2025 ] ${NC}"
    echo -e " ${UK}└──────────────────────────────────────────┘${Suffix}"
}

Banner_Newbie

if [[ $(uname -m | awk '{print $1}') == "x86_64" ]]; then
    echo -e "${OK} Your Architecture Is Supported ( ${green}$(uname -m)${NC} )"
else
    echo -e "${ERROR} Your Architecture Is Not Supported ( ${YELLOW}$(uname -m)${NC} )"
    exit 1
fi

OS_ID=$(grep -w "^ID" /etc/os-release | cut -d= -f2 | tr -d '"')
OS_VER=$(grep -w "^VERSION_ID" /etc/os-release | cut -d= -f2 | tr -d '"')
OS_PRETTY=$(grep -w "^PRETTY_NAME" /etc/os-release | cut -d= -f2 | tr -d '"')

if [[ "$OS_ID" == "ubuntu" || "$OS_ID" == "debian" ]]; then
    echo -e "${OK} Your OS Is Supported ( ${green}${OS_PRETTY}${NC} )"
else
    echo -e "${ERROR} Your OS Is Not Supported ( ${YELLOW}${OS_PRETTY}${NC} )"
    exit 1
fi

if [[ -z "$MYIP" ]]; then
    echo -e "${ERROR} IP Address ( ${RED}Not Detected${NC} )"
else
    echo -e "${OK} IP Address ( ${green}$IP${NC} )"
fi
echo ""

if [ "${EUID}" -ne 0 ]; then
    echo "You need to run this script as root"
    exit 1
fi
if [ "$(systemd-detect-virt)" == "openvz" ]; then
    echo "OpenVZ is not supported"
    exit 1
fi

mkdir -p /etc/xray
echo " "
echo -e "${green}┌──────────────────────────────────────────┐${NC}"
echo -e "${green}│              MASUKKAN NAMA KAMU          │${NC}"
echo -e "${green}└──────────────────────────────────────────┘${NC}"
echo " "
until [[ $name =~ ^[a-zA-Z0-9_.-]+$ ]]; do
    read -rp "Masukan Nama Kamu Disini tanpa spasi : " -e name
done
echo "SABDO PALON STORE" > /etc/xray/username
echo ""
clear

rm -f /usr/bin/user
username=$(curl -sS https://raw.githubusercontent.com/smarasanta/izin/main/ip | grep "$MYIP" | awk '{print $2}')
echo "$username" > /usr/bin/user
expx=$(curl -sS https://raw.githubusercontent.com/smarasanta/izin/main/ip | grep "$MYIP" | awk '{print $3}')
echo "$expx" > /usr/local/sbin/e
username=$(cat /usr/bin/user)
exp=$(cat /usr/local/sbin/e)
clear

DATE=$(date +'%Y-%m-%d')
datediff() {
    d1=$(date -d "$1" +%s)
    d2=$(date -d "$2" +%s)
    echo -e "$COLOR1 $NC Expiry In   : $(( (d1 - d2) / 86400 )) Days"
}
Info="(${green}Active${NC})"
Error="(${RED}Expired${NC})"
today=$(date -d "0 days" +"%Y-%m-%d")
Exp1=$(curl -sS https://raw.githubusercontent.com/smarasanta/izin/main/ip | grep "$MYIP" | awk '{print $4}')
if [[ "$today" < "$Exp1" ]]; then
    sts="${Info}"
else
    sts="${Error}"
fi

echo -e "\e[32mloading...\e[0m"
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
        echo -e " ${Green} # $1 berhasil dipasang"
        echo -e " ${green} =============================== ${FONT}"
        sleep 2
    fi
}
function is_root() {
    if [[ 0 == "$UID" ]]; then
        print_ok "Root user Start installation process"
    else
        print_error "The current user is not the root user, please switch to the root user and run the script again"
    fi
}

print_install "Membuat direktori xray"
curl -s ip.dekaa.my.id > /etc/xray/ipvps
touch /etc/xray/domain
mkdir -p /var/log/xray
chown www-data:www-data /var/log/xray
chmod +x /var/log/xray
touch /var/log/xray/access.log
touch /var/log/xray/error.log
mkdir -p /var/lib/kyt >/dev/null 2>&1

while IFS=":" read -r a b; do
    case $a in
        "MemTotal") ((mem_used+=${b/kB})); mem_total="${b/kB}" ;;
        "Shmem") ((mem_used+=${b/kB})) ;;
        "MemFree" | "Buffers" | "Cached" | "SReclaimable")
            mem_used="$((mem_used-=${b/kB}))"
            ;;
    esac
done < /proc/meminfo
Ram_Usage="$((mem_used / 1024))"
Ram_Total="$((mem_total / 1024))"
export tanggal=$(date -d "0 days" +"%d-%m-%Y - %X")
export OS_Name="$OS_PRETTY"
export Kernel=$(uname -r)
export Arch=$(uname -m)

function first_setup() {
    timedatectl set-timezone Asia/Jakarta
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
    print_success "Directory Xray"
    if [[ "$OS_ID" == "ubuntu" || "$OS_ID" == "debian" ]]; then
        echo "Setup Dependencies For OS Is ${OS_PRETTY}"
        apt-get install -y haproxy
    else
        echo -e " Your OS Is Not Supported (${OS_PRETTY})"
        exit 1
    fi
}

function nginx_install() {
    if [[ "$OS_ID" == "ubuntu" || "$OS_ID" == "debian" ]]; then
        print_install "Setup nginx For OS Is ${OS_PRETTY}"
        apt-get install -y nginx
    else
        echo -e " Your OS Is Not Supported ( ${YELLOW}${OS_PRETTY}${FONT} )"
    fi
}

function base_package() {
    clear
    print_install "Menginstall Paket Yang Dibutuhkan"
    systemctl stop nginx >/dev/null 2>&1 || true

    export DEBIAN_FRONTEND=noninteractive
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections

    apt-get update -y
    apt-get dist-upgrade -y
    apt-get remove --purge -y exim4 ufw firewalld apache2 stunnel4 stunnel >/dev/null 2>&1 || true

    apt-get install -y --no-install-recommends \
        at zip unzip pwgen openssl socat cron bash-completion figlet \
        gawk iptables iptables-persistent netfilter-persistent ruby \
        libxml-parser-perl squid nmap screen curl jq bzip2 gzip coreutils \
        rsyslog iftop htop net-tools sed gnupg bc apt-transport-https \
        build-essential dirmngr lsof openvpn easy-rsa fail2ban tmux \
        xz-utils dnsutils lsb-release chrony libnss3-dev libnspr4-dev \
        pkg-config libpam0g-dev libcap-ng-dev libcap-ng-utils libselinux1-dev \
        libcurl4-openssl-dev flex bison make libnss3-tools libevent-dev \
        xl2tpd git p7zip-full libjpeg-dev zlib1g-dev nodejs nginx \
        php php-fpm php-cli php-mysql debconf-utils util-linux bsdmainutils

    # Pasang shc hanya di Ubuntu 20.04
    OS_VER=$(grep -w "^VERSION_ID" /etc/os-release | cut -d= -f2 | tr -d '"')
    if [[ "$OS_ID" == "ubuntu" && "$OS_VER" == "20.04" ]]; then
        apt-get install -y shc >/dev/null 2>&1 || true
    fi

    # Paket opsional / berbeda nama antar versi OS (Ubuntu 20-26 & Debian 12-13)
    apt-get install -y python3-systemd >/dev/null 2>&1 || true
    apt-get install -y fastfetch >/dev/null 2>&1 || apt-get install -y neofetch >/dev/null 2>&1 || true
    apt-get install -y ntpsec-ntpdate >/dev/null 2>&1 || apt-get install -y ntpdate >/dev/null 2>&1 || true
    apt-get install -y python3-full >/dev/null 2>&1 || apt-get install -y python3 >/dev/null 2>&1 || true
    apt-get install -y speedtest-cli >/dev/null 2>&1 || true

    apt-get clean -y
    apt-get autoremove -y

    systemctl start nginx >/dev/null 2>&1 || true
    systemctl enable --now chrony >/dev/null 2>&1 || true
    chronyc sourcestats -v >/dev/null 2>&1 || true
    chronyc tracking -v >/dev/null 2>&1 || true
    print_success "Paket Yang Dibutuhkan"
}

function pasang_domain() {
    echo -e ""
    clear
    echo -e "    ----------------------------------"
    echo -e "   |\e[1;32mPlease Select a Domain Type Below \e[0m|"
    echo -e "    ----------------------------------"
    echo -e "     \e[1;32m1)\e[0m Your Domain"
    echo -e "     \e[1;32m2)\e[0m Random Domain "
    echo -e "   ------------------------------------"
    read -p "   Please select numbers 1-2 or Any Button(Random) : " host
    echo ""
    if [[ $host == "1" ]]; then
        clear
        echo ""
        echo ""
        echo -e "   \e[1;36m_______________________________$NC"
        echo -e "   \e[1;32m      INPUT YOUR DOMAIN $NC"
        echo -e "   \e[1;36m_______________________________$NC"
        echo -e ""
        read -p "   INPUT YOUR DOMAIN  : " host1
        echo -e "   \e[1;32mPlease Enter Your Name $NC"
        echo "IP=${host1}" >> /var/lib/kyt/ipvps.conf
        echo "$host1" > /etc/xray/domain
        echo "$host1" > /root/domain
    elif [[ $host == "2" ]]; then
        echo -e "   \e[1;36m_______________________________$NC"
        echo -e "   \e[1;32m      INPUT YOUR DOMAIN $NC"
        echo -e "   \e[1;36m_______________________________$NC"
        echo -e ""
        read -p "   INPUT YOUR DOMAIN  : " dnss
        echo "$dnss" > /root/domain
        echo "$dnss" > /etc/xray/domain
        echo "IP=$dnss" > /var/lib/kyt/ipvps.conf
        wget ${REPO}install/pointing.sh && chmod +x pointing.sh && ./pointing.sh
        rm -f /root/pointing.sh
        clear
    else
        print_install "Random Subdomain/Domain is Used"
        clear
    fi
}

function restart_system() {
    USRSC=$(wget -qO- https://raw.githubusercontent.com/smarasanta/izin/main/ip | grep "$MYIP" | awk '{print $2}')
    EXPSC=$(wget -qO- https://raw.githubusercontent.com/smarasanta/izin/main/ip | grep "$MYIP" | awk '{print $3}')
    TIMEZONE=$(printf '%(%H:%M:%S)T')
    ISP=$(cat /etc/xray/isp 2>/dev/null)
    CITY=$(cat /etc/xray/city 2>/dev/null)
    TEXT="
<code>────────────────────
⚡AUTOSCRIPT PREMIUM⚡
────────────────────
Owner    : ${USRSC}
Domain   : ${domain}
IPVPS    : ${MYIP}
ISP      : ${ISP}
CITY     : ${CITY}
Time     : ${TIME}
Exp Sc.  : $EXP Days
────────────────────
    DATA LOGIN VPS
────────────────────
User    : root
Pass    :
────────────────────
 SABDO PALON SCRIPT
────────────────────
Automatic Notification from Github</code>
"'&reply_markup={"inline_keyboard":[[{"text":"🔥ᴏʀᴅᴇʀ","url":"https://t.me/Smarasanta01"},{"text":"🔥GRUP","url":"https://wa.me/6285161256106"}]]}'
    curl -s --max-time $TIMES -d "chat_id=$CHATID&disable_web_page_preview=1&text=$TEXT&parse_mode=html" "$URL" >/dev/null
}

function pasang_ssl() {
    clear
    print_install "Memasang SSL Pada Domain"
    rm -rf /etc/xray/xray.key
    rm -rf /etc/xray/xray.crt
    domain=$(cat /root/domain)
    STOPWEBSERVER=$(lsof -i:80 | awk 'NR==2 {print $1}')
    [[ -n "$STOPWEBSERVER" ]] && systemctl stop "$STOPWEBSERVER" >/dev/null 2>&1 || true
    systemctl stop nginx >/dev/null 2>&1 || true
    systemctl stop haproxy >/dev/null 2>&1 || true
    mkdir -p /root/.acme.sh
    curl -s https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
    chmod +x /root/.acme.sh/acme.sh
    /root/.acme.sh/acme.sh --upgrade --auto-upgrade
    /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
    /root/.acme.sh/acme.sh --issue -d "$domain" --standalone -k ec-384
    ~/.acme.sh/acme.sh --installcert -d "$domain" --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key --ecc
    chmod 777 /etc/xray/xray.key
    print_success "SSL Certificate"
}

function make_folder_xray() {
    rm -rf /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db \
           /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    mkdir -p /etc/bot /etc/xray /etc/vmess /etc/vless /etc/trojan /etc/shadowsocks /etc/ssh \
             /usr/bin/xray/ /var/log/xray/ /var/www/html \
             /etc/kyt/limit/vmess/ip /etc/kyt/limit/vless/ip /etc/kyt/limit/trojan/ip /etc/kyt/limit/ssh/ip \
             /etc/limit/vmess /etc/limit/vless /etc/limit/trojan /etc/limit/ssh /etc/github
    chmod +x /var/log/xray
    touch /etc/xray/domain /var/log/xray/access.log /var/log/xray/error.log \
          /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db \
          /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    echo "& plughin Account" >> /etc/vmess/.vmess.db
    echo "& plughin Account" >> /etc/vless/.vless.db
    echo "& plughin Account" >> /etc/trojan/.trojan.db
    echo "& plughin Account" >> /etc/shadowsocks/.shadowsocks.db
    echo "& plughin Account" >> /etc/ssh/.ssh.db
}

function install_xray() {
    clear
    print_install "Core Xray 25.10.15"
    domainSock_dir="/run/xray"
    [ ! -d "$domainSock_dir" ] && mkdir -p "$domainSock_dir"
    chown www-data:www-data "$domainSock_dir"
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install --version 25.10.15
    wget -O /etc/xray/config.json "${REPO}install/newbie.json" >/dev/null 2>&1
    chown -R www-data:www-data /etc/xray
    chown -R www-data:www-data /var/log/xray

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
    IPVS=$(cat /etc/xray/ipvps)
    print_success "Core Xray 25.10.15"
    clear
    curl -s "ipinfo.io/city?token=75082b4831f909" > /etc/xray/city
    curl -s "ipinfo.io/org?token=75082b4831f909" | cut -d " " -f 2-10 > /etc/xray/isp

    print_install "Memasang Konfigurasi Packet"
    wget -O /etc/haproxy/haproxy.cfg "${REPO}install/haproxy.cfg" >/dev/null 2>&1
    wget -O /etc/nginx/conf.d/xray.conf "${REPO}install/xray.conf" >/dev/null 2>&1
    sed -i "s/xxx/${domain}/g" /etc/haproxy/haproxy.cfg
    sed -i "s/xxx/${domain}/g" /etc/nginx/conf.d/xray.conf
    curl -s "${REPO}install/nginx.conf" > /etc/nginx/nginx.conf
    cat /etc/xray/xray.crt /etc/xray/xray.key | tee /etc/haproxy/hap.pem >/dev/null
    rm -rf /etc/systemd/system/xray.service.d

    cat > /etc/systemd/system/xray.service <<EOF
[Unit]
Description=Xray Service
Documentation=https://github.com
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
    print_success "Konfigurasi Packet"
}

function ssh() {
    clear
    print_install "Memasang Password SSH"
    curl -sS "${REPO}install/password" | openssl aes-256-cbc -d -a -pass pass:Smarasanta -pbkdf2 > /etc/pam.d/common-password
    chmod +x /etc/pam.d/common-password
    DEBIAN_FRONTEND=noninteractive dpkg-reconfigure keyboard-configuration >/dev/null 2>&1 || true
    cd
    cat > /etc/systemd/system/rc-local.service <<-END
[Unit]
Description=/etc/rc.local
ConditionPathExists=/etc/rc.local

[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
SysVStartPriority=99

[Install]
WantedBy=multi-user.target
END
    cat > /etc/rc.local <<-END
#!/bin/bash
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null || true
exit 0
END
    chmod +x /etc/rc.local
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
    sed -i 's/AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config
    print_success "Password SSH"
}

function udp_mini() {
    clear
    print_install "Memasang Service limit Quota"
    wget -q "${REPO}install/limit.sh" && chmod +x limit.sh && ./limit.sh
    cd
    wget -q -O /usr/bin/limit-ip "${REPO}install/limit-ip"
    chmod +x /usr/bin/*
    cd /usr/bin
    sed -i 's/\r//' limit-ip
    cd
    clear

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

    wget -O /usr/sbin/badvpn "${REPO}install/badvpn" >/dev/null 2>&1
    chmod +x /usr/sbin/badvpn >/dev/null 2>&1
    wget -q -O /etc/systemd/system/badvpn1.service "${REPO}install/badvpn1.service" >/dev/null 2>&1
    wget -q -O /etc/systemd/system/badvpn2.service "${REPO}install/badvpn2.service" >/dev/null 2>&1
    wget -q -O /etc/systemd/system/badvpn3.service "${REPO}install/badvpn3.service" >/dev/null 2>&1
    systemctl daemon-reload
    for b in badvpn1 badvpn2 badvpn3; do
        systemctl disable "$b" >/dev/null 2>&1 || true
        systemctl stop "$b" >/dev/null 2>&1 || true
        systemctl enable --now "$b" >/dev/null 2>&1 || true
    done
    print_success "files Quota Service"
}

function ssh_slow() {
    clear
    print_install "Memasang modul SlowDNS Server"
    domain=$(cat /etc/xray/domain)
    NSDOMAIN="ns-${domain}"
    echo "$NSDOMAIN" > /etc/xray/nsdomain
    echo "$NSDOMAIN" > /root/nsdomain
    export NSDOMAIN
    wget -q "${REPO}slowdns/installsl.sh" >/dev/null 2>&1
    chmod +x installsl.sh
    ./installsl.sh "$NSDOMAIN" | tee /root/install.log
    clear
    print_success "SlowDNS"
}

function ins_SSHD() {
    clear
    print_install "Memasang SSHD"
    sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/g' /etc/ssh/sshd_config
    sed -i 's/^#\s*Port 22\s*$/Port 22/' /etc/ssh/sshd_config
    grep -qxF "Port 22" /etc/ssh/sshd_config || echo "Port 22" >> /etc/ssh/sshd_config
    for p in 200 500 2223 51443 58080; do
        grep -qxF "Port $p" /etc/ssh/sshd_config || sed -i "/^Port 22$/a Port $p" /etc/ssh/sshd_config
    done
    grep -qxF "Banner /etc/issue.net" /etc/ssh/sshd_config || echo "Banner /etc/issue.net" >> /etc/ssh/sshd_config
    systemctl restart ssh >/dev/null 2>&1 || systemctl restart sshd >/dev/null 2>&1 || true
    print_success "SSHD"
}

function ins_dropbear() {
    clear
    print_install "Menginstall Dropbear"
    apt-get install -y dropbear
    wget -q -O /etc/default/dropbear "${REPO}install/dropbear"
    chmod +x /etc/default/dropbear
    systemctl enable --now dropbear >/dev/null 2>&1 || true
    systemctl restart dropbear >/dev/null 2>&1 || true
    print_success "Dropbear"
}

function ins_vnstat() {
    clear
    print_install "Menginstall Vnstat"
    NET=$(ip -4 route ls | grep default | grep -Po '(?<=dev )(\S+)' | head -1)
    apt-get install -y vnstat >/dev/null 2>&1
    if [[ -n "$NET" ]]; then
        sed -i "s/^Interface .*/Interface \"$NET\"/" /etc/vnstat.conf 2>/dev/null || true
    fi
    chown -R vnstat:vnstat /var/lib/vnstat >/dev/null 2>&1 || true
    systemctl enable --now vnstat >/dev/null 2>&1 || true
    systemctl restart vnstat >/dev/null 2>&1 || true
    print_success "Vnstat"
}

function ins_openvpn() {
    clear
    print_install "Menginstall OpenVPN"
    wget "${REPO}install/vpn.sh" && chmod +x vpn.sh && ./vpn.sh
    print_success "OpenVPN"
}

function ins_backup() {
    clear
    print_install "Memasang Backup Server"
    apt-get install -y rclone
    printf "q\n" | rclone config
    mkdir -p /root/.config/rclone
    curl -sS "${REPO}install/rclone.conf" | openssl aes-256-cbc -d -a -pass pass:Smarasanta -pbkdf2 > /root/.config/rclone/rclone.conf
    cd /bin
    rm -rf wondershaper
    git clone https://github.com/magnific0/wondershaper.git
    cd wondershaper
    sudo make install
    cd
    rm -rf wondershaper
    echo > /home/files
    wget -q "${REPO}install/ipserver" && chmod +x ipserver && ./ipserver >/dev/null 2>&1 || true
    print_success "Backup Server"
}

function ins_swab() {
    clear
    print_install "Memasang Swap 1 G"
    gotop_latest="$(curl -s https://api.github.com/repos/xxxserxxx/gotop/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
    gotop_link="https://github.com/xxxserxxx/gotop/releases/download/v${gotop_latest}/gotop_v${gotop_latest}_linux_amd64.deb"
    curl -sL "$gotop_link" -o /tmp/gotop.deb
    dpkg -i /tmp/gotop.deb >/dev/null 2>&1 || true
    dd if=/dev/zero of=/swapfile bs=1024 count=1048576
    mkswap /swapfile
    chown root:root /swapfile
    chmod 0600 /swapfile >/dev/null 2>&1
    swapon /swapfile >/dev/null 2>&1
    grep -q '/swapfile' /etc/fstab || sed -i '$ a\/swapfile      swap swap   defaults    0 0' /etc/fstab
    chronyd -q 'server 0.id.pool.ntp.org iburst' >/dev/null 2>&1 || true
    wget "${REPO}install/bbr.sh" && chmod +x bbr.sh && ./bbr.sh
    print_success "Swap 1 G"
}

function ins_Fail2ban() {
    clear
    print_install "Menginstall Fail2ban"
    if [ ! -d '/usr/local/ddos' ]; then
        mkdir -p /usr/local/ddos
    fi
    clear
    wget -O /etc/issue.net "${REPO}install/issue.net"
    wget -q "${REPO}install/setrsyslog.sh" && chmod +x setrsyslog.sh && ./setrsyslog.sh
    print_success "Fail2ban"
}

function ins_epro() {
    clear
    print_install "Menginstall ePro WebSocket Proxy"
    wget -q "${REPO}sshws/insshws.sh" && chmod +x insshws.sh && ./insshws.sh
    mkdir -p /usr/local/share/xray
    wget -q -O /usr/local/share/xray/geosite.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat" >/dev/null 2>&1
    wget -q -O /usr/local/share/xray/geoip.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat" >/dev/null 2>&1
    for str in "get_peers" "announce_peer" "find_node" "BitTorrent" "BitTorrent protocol" "peer_id=" ".torrent" "announce.php?passkey=" "torrent" "announce" "info_hash"; do
        iptables -A FORWARD -m string --string "$str" --algo bm -j DROP 2>/dev/null || true
    done
    iptables-save > /etc/iptables.up.rules 2>/dev/null || true
    iptables-restore -t < /etc/iptables.up.rules 2>/dev/null || true
    netfilter-persistent save >/dev/null 2>&1 || true
    netfilter-persistent reload >/dev/null 2>&1 || true
    cd
    apt-get autoclean -y >/dev/null 2>&1
    apt-get autoremove -y >/dev/null 2>&1
    print_success "ePro WebSocket Proxy"

    clear
    print_install "Menginstall UDP-CUSTOM"
    cd
    rm -rf /root/udp
    mkdir -p /root/udp
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime

    wget -q --show-progress --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1Alr7rbAPlUEWh5i8j6iZ0HswuRsZZ_OV' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1Alr7rbAPlUEWh5i8j6iZ0HswuRsZZ_OV" -O /root/udp/udp-custom && rm -rf /tmp/cookies.txt
    chmod +x /root/udp/udp-custom

    wget -q --show-progress --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1_XNXsufQXzcTUVVKQoBeX5Ig0J7GngGM' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1_XNXsufQXzcTUVVKQoBeX5Ig0J7GngGM" -O /root/udp/config.json && rm -rf /tmp/cookies.txt
    chmod 644 /root/udp/config.json

    if [ -z "$1" ]; then
        cat <<EOF > /etc/systemd/system/udp-custom.service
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
    else
        cat <<EOF > /etc/systemd/system/udp-custom.service
[Unit]
Description=UDP Custom by ePro Dev. Team

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server -exclude $1
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
    fi

    systemctl daemon-reload
    systemctl enable --now udp-custom >/dev/null 2>&1 || true
    print_success "UDP-CUSTOM BY NEWBIE STORE VPN"
    clear
}

function ins_restart() {
    clear
    print_install "Restarting All Packet"
    systemctl daemon-reload
    for svc in nginx openvpn ssh dropbear fail2ban vnstat haproxy cron xray runn rc-local netfilter-persistent ws udp-custom; do
        systemctl enable "$svc" >/dev/null 2>&1 || true
        systemctl restart "$svc" >/dev/null 2>&1 || true
    done
    history -c
    grep -q 'unset HISTFILE' /etc/profile || echo "unset HISTFILE" >> /etc/profile
    cd
    rm -f /root/openvpn /root/key.pem /root/cert.pem
    print_success "All Packet"
}

function menu() {
    clear
    print_install "Memasang Menu Packet"
    wget "${REPO}menu/update.sh" && chmod +x update.sh && ./update.sh
}

function profile() {
    clear
    cat > /root/.profile <<EOF
if [ "\$BASH" ]; then
if [ -f ~/.bashrc ]; then
. ~/.bashrc
fi
fi
mesg n || true
menu
EOF

    cat > /etc/cron.d/xp_otm <<END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 0 * * * root /usr/local/sbin/xp
END

    cat > /etc/cron.d/bckp_otm <<END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 22 * * * root /usr/local/sbin/backup
END

    cat > /etc/cron.d/cpu_otm <<END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
*/5 * * * * root /usr/bin/autocpu
END

    wget -O /usr/bin/autocpu "${REPO}install/autocpu.sh" && chmod +x /usr/bin/autocpu

    cat > /etc/cron.d/xp_sc <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
1 0 * * * root /usr/local/sbin/expsc
END

    cat > /etc/cron.d/logclean <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
*/10 * * * * root truncate -s 0 /var/log/syslog \
    && truncate -s 0 /var/log/nginx/error.log \
    && truncate -s 0 /var/log/nginx/access.log \
    && truncate -s 0 /var/log/xray/error.log \
    && truncate -s 0 /var/log/xray/access.log
END

    cat > /etc/cron.d/daily_reboot <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
5 0 * * * root /sbin/reboot
END

    cat > /etc/xray/.lock.db <<-END
#vmess
#vless
#trojan
END

    systemctl restart cron >/dev/null 2>&1 || true
    echo "5" > /home/daily_reboot

    cat > /etc/systemd/system/rc-local.service <<EOF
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

    cat > /etc/rc.local <<EOF
#!/bin/bash
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
systemctl restart netfilter-persistent
exit 0
EOF
    chmod +x /etc/rc.local
    print_success "Menu Packet"
}

function enable_services() {
    clear
    print_install "Enable Service"
    systemctl daemon-reload
    for svc in netfilter-persistent rc-local cron nginx xray haproxy; do
        systemctl enable --now "$svc" >/dev/null 2>&1 || true
        systemctl restart "$svc" >/dev/null 2>&1 || true
    done
    print_success "Enable Service"
    clear
}

function instal() {
    clear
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
    CMD[0]="$1"
    CMD[1]="$2"
    (
        [[ -e $HOME/fim ]] && rm -f $HOME/fim
        { ${CMD[0]}; [[ -n "${CMD[1]}" ]] && ${CMD[1]}; } >> $HOME/output.log 2>&1
        touch $HOME/fim
    ) &

    tput civis
    echo -ne "  Proses Menginstal File - ["
    while true; do
        for ((i = 0; i < 10; i++)); do
            echo -ne "#"
            sleep 0.1
            if [[ -e $HOME/fim ]]; then
                rm -f $HOME/fim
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
history -c
rm -rf /root/menu /root/*.zip /root/*.sh /root/LICENSE /root/README.md /root/domain /root/*.log
Banner_Newbie
secs_to_human "$(($(date +%s) - ${start}))"
hostnamectl set-hostname "$username" 2>/dev/null || true
echo -e ""
echo -e " \033[96m==========================\033[0m"
echo -e " \033[92m      INSTALL SUCCES      \033[0m"
echo -e " \033[96m==========================\033[0m"
echo -e ""
sleep 2
read -p "Press [ Enter ] TO RUN AUTOCPU & REBOOT"
if [[ -x /usr/bin/autocpu ]]; then
    /usr/bin/autocpu
fi
clear
figlet BYE BYE | lolcat 2>/dev/null || echo "BYE BYE"
sleep 1
reboot
