#!/usr/bin/env bash
AG=/usr/local/bin/udp-agent
G='\033[1;32m'; Y='\033[1;33m'; R='\033[1;31m'; N='\033[0m'
port() { ss -ulnp 2>/dev/null | grep -o 'udp-custom' >/dev/null && ss -ulnp | awk '/udp-custom/{print $4}' | head -1; }
banner() {
  clear
  printf "${G}=====================================${N}\n"
  printf "${G}        UDP CUSTOM  MENU             ${N}\n"
  printf "${G}=====================================${N}\n"
  st=$(systemctl is-active udp-custom 2>/dev/null)
  [ "$st" = active ] && printf " Service : ${G}%s${N}\n" "$st" || printf " Service : ${R}%s${N}\n" "$st"
  printf " Port    : %s\n" "$(port)"
  printf " Users   : %s\n" "$($AG list 2>/dev/null | wc -l)"
  printf "${G}-------------------------------------${N}\n"
}
menu() {
  while true; do
    banner
    echo " 1) Show accounts       2) Create account"
    echo " 3) Delete account      4) Block account"
    echo " 5) Unblock account     6) Renew / set expiry"
    echo " 7) Set device limit    8) Change password"
    echo " 9) Per-client usage   10) Restart service"
    echo "11) Firewall status     0) Exit"
    echo
    read -rp " Select option: " o
    case "$o" in
      1) clear; $AG list; read -rp "Enter to return" _ ;;
      2) read -rp " username: " u; read -rp " password: " p; read -rp " days [30]: " d; read -rp " devices [1]: " dv
         $AG create "$u" "$p" "${d:-30}" "${dv:-1}"; read -rp "Enter to return" _ ;;
      3) read -rp " username: " u; $AG delete "$u"; read -rp "Enter to return" _ ;;
      4) read -rp " username: " u; $AG block "$u"; read -rp "Enter to return" _ ;;
      5) read -rp " username: " u; $AG unblock "$u"; read -rp "Enter to return" _ ;;
      6) read -rp " username: " u; read -rp " days [30]: " d; $AG renew "$u" "${d:-30}"; read -rp "Enter to return" _ ;;
      7) read -rp " username: " u; read -rp " devices: " dv; $AG set-limit "$u" "$dv"; read -rp "Enter to return" _ ;;
      8) read -rp " username: " u; read -rsp " new password: " p; echo; $AG set-password "$u" "$p"; read -rp "Enter to return" _ ;;
      9) clear; /usr/local/bin/udp-usage report 2>/dev/null || /usr/local/bin/udp-usage; read -rp "Enter to return" _ ;;
     10) systemctl restart udp-custom; sleep 1; read -rp "Restarted. Enter to return" _ ;;
     11) clear; /opt/udp-setup/firewall.sh status 2>/dev/null || iptables -L INPUT -n | head -10; read -rp "Enter to return" _ ;;
      0) exit 0 ;;
    esac
  done
}
[ $# -gt 0 ] && exec $AG "$@"
menu
