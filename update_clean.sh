#!/bin/bash

# ========================================
# HyperLand Update Script for Arch + AUR
# Стиль: HyperLand + Windows-style подсказки
# ========================================


# Определение рабочей среды
if [ -n "$XDG_CURRENT_DESKTOP" ]; then
    DESKTOP_NAME="$XDG_CURRENT_DESKTOP"
elif [ -n "$DESKTOP_SESSION" ]; then
    DESKTOP_NAME="$DESKTOP_SESSION"
else
    DESKTOP_NAME="Linux Environment"
fi

# Цвета
GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
CYAN="\e[36m"
RESET="\e[0m"

LOGFILE="$HOME/update_clean.log"

# Очистка предыдущего лога
> "$LOGFILE"

echo -e "${CYAN}╔════════════════════════════════════════╗"
echo -e "║       $DESKTOP_NAME Update Script      ║"
echo -e "╚════════════════════════════════════════╝${RESET}"
echo ""

# --- Предупреждение перед обновлением ---
read -p "Хотите выполнить полное обновление системы и AUR пакетов? (y/n): " answer
if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}⚠ Обновление отменено пользователем.${RESET}" | tee -a "$LOGFILE"
    exit 0
fi

echo -e "${GREEN}=== Запуск обновления: $(date) ===${RESET}" | tee -a "$LOGFILE"

# --- Обновление Pacman ---
echo -e "${CYAN}╔════════════════════════╗"
echo -e "║ 🔄 Обновление Pacman   ║"
echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"

if ! sudo pacman -Syu --noconfirm | tee -a "$LOGFILE"; then
    echo -e "${RED}╔════════════════════════╗"
    echo -e "║ 🔴 Ошибка обновления Pacman! ║"
    echo -e "╠════════════════════════╝"
    echo -e "║ Подсказка:"
    echo -e "║ - Проверьте интернет и репозитории"
    echo -e "║ - Убедитесь, что нет заблокированных пакетов"
    echo -e "║ Рекомендуемая команда: sudo pacman -Syyu"
    echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"
fi

# --- Очистка старых пакетов Pacman ---
echo -e "${CYAN}╔════════════════════════╗"
echo -e "║ 🧹 Очистка кэша Pacman ║"
echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"

sudo pacman -S --needed pacman-contrib
if ! sudo paccache -rk1 | tee -a "$LOGFILE"; then
    echo -e "${RED}╔════════════════════════╗"
    echo -e "║ 🔴 Ошибка очистки кэша Pacman ║"
    echo -e "╠════════════════════════╝"
    echo -e "║ Подсказка:"
    echo -e "║ - Проверьте, что установлен pacman-contrib и есть права root"
    echo -e "║ Команда: sudo pacman -S pacman-contrib && sudo paccache -rk1"
    echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"
fi

# --- Обновление AUR через yay ---
echo -e "${CYAN}╔════════════════════════╗"
echo -e "║ 🔄 Обновление AUR пакетов ║"
echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"

if ! yay -Syu --noconfirm | tee -a "$LOGFILE"; then
    echo -e "${RED}╔════════════════════════╗"
    echo -e "║ 🔴 Ошибка обновления AUR ║"
    echo -e "╠════════════════════════╝"
    echo -e "║ Подсказка:"
    echo -e "║ - Проверьте доступ к GitHub, SSH-ключи, конфликт версий"
    echo -e "║ Команда: yay -Syu"
    echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"
fi

# --- Очистка кэша AUR ---
echo -e "${CYAN}╔════════════════════════╗"
echo -e "║ 🧹 Очистка кэша AUR      ║"
echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"

if ! yay -Sc --noconfirm | tee -a "$LOGFILE"; then
    echo -e "${RED}╔════════════════════════╗"
    echo -e "║ 🔴 Ошибка очистки кэша AUR ║"
    echo -e "╠════════════════════════╝"
    echo -e "║ Подсказка:"
    echo -e "║ - Возможно, кэш занят другим процессом"
    echo -e "║ Команда: yay -Sc"
    echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"
fi

echo -e "${GREEN}╔════════════════════════╗"
echo -e "║ ✅ Обновление завершено ║"
echo -e "╚════════════════════════╝${RESET}" | tee -a "$LOGFILE"
echo ""

# --- Интерактивная перезагрузка ---
read -p "Хотите перезагрузить систему прямо сейчас? (y/n): " reboot_answer
if [[ "$reboot_answer" =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}Перезагрузка системы...${RESET}" | tee -a "$LOGFILE"
    sudo reboot
else
    echo -e "${YELLOW}Вы можете перезагрузить систему позже самостоятельно.${RESET}" | tee -a "$LOGFILE"
fi
