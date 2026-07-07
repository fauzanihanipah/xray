#!/bin/bash
SCRIPT_DIR="/etc/vpn-script"
source "$SCRIPT_DIR/lib.sh"

LINE="━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

sshws_menu() {
  clear
  local domain st
  domain=$(get_domain)
  systemctl is-active --quiet sshws \
    && st="${GREEN}● RUNNING${NC}" || st="${RED}● STOPPED${NC}"

  echo -e "${CYAN}$LINE${NC}"
  echo -e "${WHITE}           ⚡  SSH WEBSOCKET MANAGEMENT  ⚡${NC}"
  echo -e "${CYAN}$LINE${NC}"
  echo -e "  ${YELLOW}Status       ${NC}: $st"
  echo -e "  ${YELLOW}Path         ${NC}: ${WHITE}/sshws${NC}"
  echo -e "  ${YELLOW}TLS          ${NC}: ${WHITE}${domain}:443${NC}"
  echo -e "  ${YELLOW}Non-TLS      ${NC}: ${WHITE}${domain}:80${NC}"
  echo -e "  ${YELLOW}Backend SSH  ${NC}: ${WHITE}127.0.0.1:442 (Dropbear)${NC}"
  echo -e "  ${YELLOW}Internal     ${NC}: ${WHITE}127.0.0.1:10005${NC}"
  echo -e "${CYAN}$LINE${NC}"
  echo -e "  ${GREEN}[1]${NC}  Start SSHWS"
  echo -e "  ${RED}[2]${NC}  Stop SSHWS"
  echo -e "  ${YELLOW}[3]${NC}  Restart SSHWS"
  echo -e "  ${WHITE}[4]${NC}  Lihat Log SSHWS"
  echo -e "  ${WHITE}[5]${NC}  Tampilkan Payload"
  echo -e "  ${DIM}[0]${NC}  Kembali ke Menu Utama"
  echo -e "${CYAN}$LINE${NC}"
  echo -ne "  ${WHITE}Pilih [0-5]${NC}: "
  read -r choice

  case "$choice" in
    1)
      systemctl start sshws 2>/dev/null && echo -e "\n  ${GREEN}[✓] SSHWS berhasil distart${NC}" || echo -e "\n  ${RED}[!] Gagal start SSHWS${NC}"
      sleep 2; sshws_menu ;;
    2)
      systemctl stop sshws 2>/dev/null && echo -e "\n  ${YELLOW}[✓] SSHWS dihentikan${NC}" || echo -e "\n  ${RED}[!] Gagal stop SSHWS${NC}"
      sleep 2; sshws_menu ;;
    3)
      systemctl restart sshws 2>/dev/null && echo -e "\n  ${GREEN}[✓] SSHWS direstart${NC}" || echo -e "\n  ${RED}[!] Gagal restart SSHWS${NC}"
      sleep 2; sshws_menu ;;
    4)
      echo -e "\n  ${CYAN}$LINE${NC}"
      journalctl -u sshws -n 30 --no-pager 2>/dev/null | sed 's/^/  /' || echo -e "  ${YELLOW}Tidak ada log tersedia${NC}"
      echo -e "  ${CYAN}$LINE${NC}"
      echo -ne "\n  ${DIM}Tekan Enter...${NC}"; read -r; sshws_menu ;;
    5)
      echo -e "\n  ${CYAN}$LINE${NC}"
      echo -e "  ${WHITE}Payload HTTP Custom / HTTP Injector:${NC}"
      echo -e "  GET /sshws HTTP/1.1[crlf]Host: ${domain}[crlf]Upgrade: websocket[crlf][crlf]"
      echo -e "  ${CYAN}$LINE${NC}"
      echo -ne "\n  ${DIM}Tekan Enter...${NC}"; read -r; sshws_menu ;;
    0) bash $SCRIPT_DIR/menu.sh ;;
    *) echo -e "  ${RED}[!] Pilihan tidak valid${NC}"; sleep 1; sshws_menu ;;
  esac
}

sshws_menu
