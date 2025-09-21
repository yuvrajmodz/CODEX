#!/bin/bash
clear
# dx color
r='\033[1;91m'
p='\033[1;95m'
y='\033[1;93m'
g='\033[1;92m'
n='\033[1;0m'
b='\033[1;94m'
c='\033[1;96m'

# dx Symbol
X='\033[1;92m[\033[1;00m⎯꯭̽𓆩\033[1;92m]\033[1;96m'
D='\033[1;92m[\033[1;00m〄\033[1;92m]\033[1;93m'
E='\033[1;92m[\033[1;00m×\033[1;92m]\033[1;91m'
A='\033[1;92m[\033[1;00m+\033[1;92m]\033[1;92m'
C='\033[1;92m[\033[1;00m</>\033[1;92m]\033[92m'
lm='\033[96m▱▱▱▱▱▱▱▱▱▱▱▱\033[0m〄\033[96m▱▱▱▱▱▱▱▱▱▱▱▱\033[1;00m'
dm='\033[93m▱▱▱▱▱▱▱▱▱▱▱▱\033[0m〄\033[93m▱▱▱▱▱▱▱▱▱▱▱▱\033[1;00m'

# dx icon
OS="\uf6a6"
HOST="\uf6c3"
KER="\uf83c"
UPT="\uf49b"
PKGS="\uf8d6"
SH="\ue7a2"
TERMINAL="\uf489"
CHIP="\uf2db"
CPUI="\ue266"
HOMES="\uf015"

# Detect OS and set variables accordingly
IS_TERMUX=false
IS_UBUNTU=false
PACKAGE_MANAGER=""
INSTALL_CMD=""
UPDATE_CMD=""
UPGRADE_CMD=""

if [ -d "/data/data/com.termux/files/usr/" ]; then
    IS_TERMUX=true
    MODEL=$(getprop ro.product.model 2>/dev/null || echo "Unknown")
    VENDOR=$(getprop ro.product.manufacturer 2>/dev/null || echo "Android")
    devicename="${VENDOR} ${MODEL}"
    PACKAGE_MANAGER="pkg"
    INSTALL_CMD="pkg install"
    UPDATE_CMD="apt update"
    UPGRADE_CMD="apt upgrade -y"
elif [ -f "/etc/lsb-release" ] || [ -f "/etc/debian_version" ]; then
    IS_UBUNTU=true
    MODEL=$(uname -m)
    VENDOR=$(lsb_release -si 2>/dev/null || echo "Linux")
    devicename="${VENDOR} ${MODEL}"
    PACKAGE_MANAGER="apt"
    INSTALL_CMD="sudo apt install"
    UPDATE_CMD="sudo apt update"
    UPGRADE_CMD="sudo apt upgrade -y"
else
    # Try to detect other Linux distributions
    if command -v apt &> /dev/null; then
        IS_UBUNTU=true
        MODEL=$(uname -m)
        VENDOR=$(uname -s)
        devicename="${VENDOR} ${MODEL}"
        PACKAGE_MANAGER="apt"
        INSTALL_CMD="sudo apt install"
        UPDATE_CMD="sudo apt update"
        UPGRADE_CMD="sudo apt upgrade -y"
    elif command -v yum &> /dev/null; then
        IS_UBUNTU=true
        MODEL=$(uname -m)
        VENDOR="RedHat/CentOS"
        devicename="${VENDOR} ${MODEL}"
        PACKAGE_MANAGER="yum"
        INSTALL_CMD="sudo yum install"
        UPDATE_CMD="sudo yum update"
        UPGRADE_CMD="sudo yum upgrade -y"
    elif command -v pacman &> /dev/null; then
        IS_UBUNTU=true
        MODEL=$(uname -m)
        VENDOR="Arch Linux"
        devicename="${VENDOR} ${MODEL}"
        PACKAGE_MANAGER="pacman"
        INSTALL_CMD="sudo pacman -S"
        UPDATE_CMD="sudo pacman -Sy"
        UPGRADE_CMD="sudo pacman -Syu"
    fi
fi

THRESHOLD=100
random_number=$(( RANDOM % 2 ))

exit_script() {
    clear
    echo
    echo
    echo -e ""
    echo -e "${c}              (\_/)"
    echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
    echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"              
    echo -e "\n ${g}[${n}${KER}${g}] ${c}Exiting ${g}Codex Banner \033[1;36m"
    echo
    cd "$HOME"
    rm -rf CODEX
    exit 0
}

trap exit_script SIGINT SIGTSTP

check_disk_usage() {
    local threshold=${1:-$THRESHOLD}
    local total_size
    local used_size
    local disk_usage

    total_size=$(df -h "$HOME" | awk 'NR==2 {print $2}')
    used_size=$(df -h "$HOME" | awk 'NR==2 {print $3}')
    disk_usage=$(df "$HOME" | awk 'NR==2 {print $5}' | sed 's/%//g')

    if [ "$disk_usage" -ge "$threshold" ]; then
        echo -e "${g}[${n}\uf0a0${g}] ${r}WARN: ${y}Disk Full ${g}${disk_usage}% ${c}| ${c}U${g}${used_size} ${c}of ${c}T${g}${total_size}"
    else
        echo -e "${y}Disk usage: ${g}${disk_usage}% ${c}| ${g}${used_size}"
    fi
}

data=$(check_disk_usage)

sp() {
    IFS=''
    sentence=$1
    second=${2:-0.05}
    for (( i=0; i<${#sentence}; i++ )); do
        char=${sentence:$i:1}
        echo -n "$char"
        sleep $second
    done
    echo
}

mkdir -p .Codex-simu

tr() {
    # Check if curl is installed
    if command -v curl &>/dev/null; then
        echo ""
    else
        if $IS_TERMUX; then
            pkg install curl -y &>/dev/null 2>&1
        else
            sudo apt install curl -y &>/dev/null 2>&1 || yum install curl -y &>/dev/null 2>&1 || pacman -S curl --noconfirm &>/dev/null 2>&1
        fi
    fi
    
    # Check ncurses-utils or equivalent
    if $IS_TERMUX; then
        if ! command -v tput &>/dev/null; then
            pkg install ncurses-utils -y >/dev/null 2>&1
        fi
    else
        if ! command -v tput &>/dev/null; then
            sudo apt install ncurses-utils -y >/dev/null 2>&1 || sudo yum install ncurses -y >/dev/null 2>&1 || sudo pacman -S ncurses --noconfirm >/dev/null 2>&1
        fi
    fi
}

help() {
    clear
    echo
    echo -e " ${p}■ \e[4m${g}Use Button\e[4m ${p}▪︎${n}"
    echo
    echo -e " ${y}Use Arrow Keys${n}"
    echo
    echo -e " UP          ↑"
    echo -e " DOWN        ↓"
    echo
    echo -e " ${g}Select option Click Enter button"
    echo
    echo -e " ${b}■ \e[4m${c}If you understand, click the Enter Button\e[4m ${b}▪︎${n}"
    read -p ""
}

help

spin() {
    echo
    local delay=0.40
    local spinner=('█■■■■' '■█■■■' '■■█■■' '■■■█■' '■■■■█')

    show_spinner() {
        local pid=$!
        while ps -p $pid > /dev/null; do
            for i in "${spinner[@]}"; do
                tput civis
                echo -ne "\033[1;96m\r [+] Installing $1 please wait \e[33m[\033[1;92m$i\033[1;93m]\033[1;0m   "
                sleep $delay
                printf "\b\b\b\b\b\b\b\b"
            done
        done
        printf "   \b\b\b\b\b"
        tput cnorm
        printf "\e[1;93m [Done $1]\e[0m\n"
        echo
        sleep 1
    }

    # Update system
    $UPDATE_CMD >/dev/null 2>&1
    $UPGRADE_CMD >/dev/null 2>&1

    # Define packages for different systems
    if $IS_TERMUX; then
        packages=("git" "python" "ncurses-utils" "jq" "figlet" "termux-api" "lsd" "zsh" "ruby" "exa")
    else
        packages=("git" "python3" "ncurses-utils" "jq" "figlet" "zsh" "ruby")
        # Add pip3 for Ubuntu/Linux
        if ! command -v pip3 &>/dev/null; then
            packages+=("python3-pip")
        fi
    fi

    # Install each package with spinner
    for package in "${packages[@]}"; do
        $INSTALL_CMD "$package" -y >/dev/null 2>&1 &
        show_spinner "$package"
    done

    # Install lolcat via pip
    if $IS_TERMUX; then
        pip install lolcat >/dev/null 2>&1
    else
        pip3 install lolcat >/dev/null 2>&1 || sudo pip3 install lolcat >/dev/null 2>&1
    fi

    # Handle chat script installation
    if $IS_TERMUX; then
        rm -rf /data/data/com.termux/files/usr/bin/chat >/dev/null 2>&1
        if [ -f "$HOME/CODEX/files/chat.sh" ]; then
            mv $HOME/CODEX/files/chat.sh /data/data/com.termux/files/usr/bin/chat
            chmod +x /data/data/com.termux/files/usr/bin/chat
        fi
    else
        sudo rm -rf /usr/local/bin/chat >/dev/null 2>&1
        if [ -f "$HOME/CODEX/files/chat.sh" ]; then
            sudo mv $HOME/CODEX/files/chat.sh /usr/local/bin/chat
            sudo chmod +x /usr/local/bin/chat
        fi
    fi

    # Handle report file
    if [ -f "$HOME/CODEX/files/report" ]; then
        mv $HOME/CODEX/files/report $HOME/.Codex-simu
    fi

    # Install Oh My Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh >/dev/null 2>&1
    fi

    # Remove default motd for Termux only
    if $IS_TERMUX; then
        rm -rf /data/data/com.termux/files/usr/etc/motd
    fi

    # Change shell to zsh
    if command -v zsh &>/dev/null; then
        if $IS_TERMUX; then
            chsh -s zsh
        else
            sudo chsh -s $(which zsh) $USER
        fi
    fi

    # Setup zsh config
    rm -rf ~/.zshrc >/dev/null 2>&1
    if [ -f "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" ]; then
        cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc
    fi

    # Install zsh plugins
    git clone https://github.com/zsh-users/zsh-autosuggestions $HOME/.oh-my-zsh/plugins/zsh-autosuggestions >/dev/null 2>&1
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting >/dev/null 2>&1

    # Install lolcat via gem
    if command -v gem &>/dev/null; then
        echo "y" | gem install lolcat > /dev/null 2>&1
    fi
}

setup() {
    if $IS_TERMUX; then
        # Termux specific setup
        ds="$HOME/.termux"
        dx="$ds/font.ttf"
        simu="$ds/colors.properties"
        
        mkdir -p "$ds"
        
        if [ ! -f "$dx" ] && [ -f "$HOME/CODEX/files/font.ttf" ]; then
            cp $HOME/CODEX/files/font.ttf "$ds"
        fi

        if [ ! -f "$simu" ] && [ -f "$HOME/CODEX/files/colors.properties" ]; then
            cp $HOME/CODEX/files/colors.properties "$ds"
        fi
        
        # Install figlet font
        if [ -f "$HOME/CODEX/files/ASCII-Shadow.flf" ]; then
            cp $HOME/CODEX/files/ASCII-Shadow.flf $PREFIX/share/figlet/
        fi
        
        # Install remove command
        if [ -f "$HOME/CODEX/files/remove" ]; then
            mv $HOME/CODEX/files/remove /data/data/com.termux/files/usr/bin/
            chmod +x /data/data/com.termux/files/usr/bin/remove
        fi
        
        termux-reload-settings
    else
        # Ubuntu/Linux specific setup
        ds="$HOME/.config/codex"
        mkdir -p "$ds"
        
        if [ -f "$HOME/CODEX/files/font.ttf" ]; then
            cp $HOME/CODEX/files/font.ttf "$ds"
        fi

        if [ -f "$HOME/CODEX/files/colors.properties" ]; then
            cp $HOME/CODEX/files/colors.properties "$ds"
        fi
        
        # Install figlet font
        figlet_dir="/usr/share/figlet"
        if [ -d "$figlet_dir" ] && [ -f "$HOME/CODEX/files/ASCII-Shadow.flf" ]; then
            sudo cp $HOME/CODEX/files/ASCII-Shadow.flf "$figlet_dir/"
        fi
        
        # Install remove command
        if [ -f "$HOME/CODEX/files/remove" ]; then
            sudo mv $HOME/CODEX/files/remove /usr/local/bin/
            sudo chmod +x /usr/local/bin/remove
        fi
    fi
}

dxnetcheck() {
    clear
    echo
    echo -e "               ${g}╔═══════════════╗"
    echo -e "               ${g}║ ${n}</>  ${c}DARK-X${g}   ║"
    echo -e "               ${g}╚═══════════════╝"
    echo -e "  ${g}╔════════════════════════════════════════════╗"
    echo -e "  ${g}║  ${C} ${y}Checking Your Internet Connection¡${g}  ║"
    echo -e "  ${g}╚════════════════════════════════════════════╝${n}"
    
    while true; do
        curl --silent --head --fail https://github.com > /dev/null
        if [ "$?" != 0 ]; then
            echo -e "              ${g}╔══════════════════╗"
            echo -e "              ${g}║${C} ${r}No Internet ${g}║"
            echo -e "              ${g}╚══════════════════╝"
            sleep 2.5
        else
            break
        fi
    done
    clear
}

donotchange() {
    clear
    echo
    echo
    echo -e ""
    echo -e "${c}              (\_/)"
    echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
    echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
    echo
    echo -e " ${A} ${c}Please Enter Your ${g}Banner Name${c}"
    echo

    while true; do
        read -p "[+]──[Enter Your Name]────► " name
        echo

        if [[ ${#name} -ge 1 && ${#name} -le 8 ]]; then
            break
        else
            echo -e " ${E} ${r}Name must be between ${g}1 and 8${r} characters. ${y}Please try again.${c}"
            echo
        fi
    done

    # Set directories based on OS
    if $IS_TERMUX; then
        D1="$HOME/.termux"
    else
        D1="$HOME/.config/codex"
    fi
    
    mkdir -p "$D1"
    
    USERNAME_FILE="$D1/usernames.txt"
    VERSION="$D1/dx.txt"
    INPUT_FILE="$HOME/CODEX/files/.zshrc"
    THEME_INPUT="$HOME/CODEX/files/.codex.zsh-theme"
    OUTPUT_ZSHRC="$HOME/.zshrc"
    OUTPUT_THEME="$HOME/.oh-my-zsh/themes/codex.zsh-theme"
    TEMP_FILE="$HOME/temp.zshrc"

    # Create theme directory if it doesn't exist
    mkdir -p "$HOME/.oh-my-zsh/themes"

    # Replace SIMU with user name
    if [ -f "$INPUT_FILE" ]; then
        sed "s/SIMU/$name/g" "$INPUT_FILE" > "$TEMP_FILE"
    fi
    
    if [ -f "$THEME_INPUT" ]; then
        sed "s/SIMU/$name/g" "$THEME_INPUT" > "$OUTPUT_THEME"
    fi
    
    echo "$name" > "$USERNAME_FILE"
    echo "version 1 1.5" > "$VERSION"

    if [[ $? -eq 0 ]]; then
        if [ -f "$TEMP_FILE" ]; then
            mv "$TEMP_FILE" "$OUTPUT_ZSHRC"
        fi
        clear
        echo
        echo
        echo -e "		        ${g}Hey ${y}$name"
        echo -e "${c}              (\_/)"
        echo -e "              (${y}^ω^${c})     ${g}I'm Dx-Simu${c}"
        echo -e "             ⊂(___)づ  ⋅˚₊‧ ଳ ‧₊˚ ⋅"
        echo
        echo -e " ${A} ${c}Your Banner created ${g}Successfully¡${c}"
        echo
        sleep 3
    else
        echo
        echo -e " ${E} ${r}Error occurred while processing the file."
        sleep 1
        rm -f "$TEMP_FILE"
    fi

    echo
    clear
}

banner() {
    echo
    echo
    echo -e "   ${y}░█████╗░░█████╗░██████╗░███████╗██╗░░██╗"
    echo -e "   ${y}██╔══██╗██╔══██╗██╔══██╗██╔════╝╚██╗██╔╝"
    echo -e "   ${y}██║░░╚═╝██║░░██║██║░░██║█████╗░░░╚███╔╝░"
    echo -e "   ${c}██║░░██╗██║░░██║██║░░██║██╔══╝░░░██╔██╗░"
    echo -e "   ${c}╚█████╔╝╚█████╔╝██████╔╝███████╗██╔╝╚██╗"
    echo -e "   ${c}░╚════╝░░╚════╝░╚═════╝░╚══════╝╚═╝░░╚═╝${n}"
    echo -e "${y}               +-+-+-+-+-+-+-+-+"
    echo -e "${c}               |D|S|-|C|O|D|E|X|"
    echo -e "${y}               +-+-+-+-+-+-+-+-+${n}"
    echo
    if [ $random_number -eq 0 ]; then
        echo -e "${b}╭════════════════════════⊷"
        echo -e "${b}┃ ${g}[${n}ム${g}] ᴛɢ: ${y}t.me/Termuxcodex"
        echo -e "${b}╰════════════════════════⊷"
    else
        echo -e "${b}╭══════════════════════════⊷"
        echo -e "${b}┃ ${g}[${n}ム${g}] ᴛɢ: ${y}t.me/alphacodex369"
        echo -e "${b}╰══════════════════════════⊷"
    fi
    echo
    echo -e "${b}╭══ ${g}〄 ${y}ᴄᴏᴅᴇx ${g}〄"
    echo -e "${b}┃❁ ${g}ᴄʀᴇᴀᴛᴏʀ: ${y}ᴅx-ᴄᴏᴅᴇx"
    echo -e "${b}┃❁ ${g}ᴅᴇᴠɪᴄᴇ: ${y}${devicename}"
    echo -e "${b}╰┈➤ ${g}Hey ${y}Dear"
    echo
}

termux() {
    spin
}

setupx() {
    if $IS_TERMUX || $IS_UBUNTU; then
        tr
        dxnetcheck
        
        banner
        if $IS_TERMUX; then
            echo -e " ${C} ${y}Detected Termux on Android¡"
        else
            echo -e " ${C} ${y}Detected Linux System¡"
        fi
        echo -e " ${lm}"
        echo -e " ${A} ${g}Updating Package..¡"
        echo -e " ${dm}"
        echo -e " ${A} ${g}Wait a few minutes.${n}"
        echo -e " ${lm}"
        termux
        
        if [ -d "$HOME/CODEX" ]; then
            sleep 2
            clear
            banner
            echo -e " ${A} ${p}Updating Completed...!¡"
            echo -e " ${dm}"
            clear
            banner
            echo -e " ${C} ${c}Package Setup Your Terminal..${n}"
            echo
            echo -e " ${A} ${g}Wait a few minutes.${n}"
            setup
            donotchange
            clear
            banner
            if $IS_TERMUX; then
                echo -e " ${C} ${c}Type ${g}exit ${c} then ${g}enter ${c}Now Open Your Termux¡¡ ${g}[${n}${HOMES}${g}]${n}"
            else
                echo -e " ${C} ${c}Please restart your terminal or run ${g}source ~/.zshrc ${c}to apply changes¡¡ ${g}[${n}${HOMES}${g}]${n}"
            fi
            echo
            sleep 3
            cd "$HOME"
            rm -rf CODEX
            exit 0
        else
            clear
            banner
            echo -e " ${E} ${r}Tools Not Exits Your Terminal.."
            echo
            echo
            sleep 3
            exit
        fi
    else
        echo -e " ${E} ${r}Sorry, this operating system is not supported ${p}| ${g}[${n}${HOST}${g}] ${SHELL}${n}"
        echo 
        echo -e " ${A} ${g}Supported systems: Termux (Android), Ubuntu/Debian, CentOS/RHEL, Arch Linux${n}"
        echo
        sleep 3
        exit
    fi
}

banner2() {
    echo
    echo
    echo -e "   ${y}░█████╗░░█████╗░██████╗░███████╗██╗░░██╗"
    echo -e "   ${y}██╔══██╗██╔══██╗██╔══██╗██╔════╝╚██╗██╔╝"
    echo -e "   ${y}██║░░╚═╝██║░░██║██║░░██║█████╗░░░╚███╔╝░"
    echo -e "   ${c}██║░░██╗██║░░██║██║░░██║██╔══╝░░░██╔██╗░"
    echo -e "   ${c}╚█████╔╝╚█████╔╝██████╔╝███████╗██╔╝╚██╗"
    echo -e "   ${c}░╚════╝░░╚════╝░╚═════╝░╚══════╝╚═╝░░╚═╝${n}"
    echo -e "${y}               +-+-+-+-+-+-+-+-+"
    echo -e "${c}               |D|S|-|C|O|D|E|X|"
    echo -e "${y}               +-+-+-+-+-+-+-+-+${n}"
    echo
    if [ $random_number -eq 0 ]; then
        echo -e "${b}╭════════════════════════⊷"
        echo -e "${b}┃ ${g}[${n}ム${g}] ᴛɢ: ${y}t.me/Termuxcodex"
        echo -e "${b}╰════════════════════════⊷"
    else
        echo -e "${b}╭══════════════════════════⊷"
        echo -e "${b}┃ ${g}[${n}ム${g}] ᴛɢ: ${y}t.me/alphacodex369"
        echo -e "${b}╰══════════════════════════⊷"
    fi
    echo
    echo -e "${b}╭══ ${g}〄 ${y}ᴄᴏᴅᴇx ${g}〄"
    echo -e "${b}┃❁ ${g}ᴄʀᴇᴀᴛᴏʀ: ${y}ᴅx-ᴄᴏᴅᴇx"
    echo -e "${b}╰┈➤ ${g}Hey ${y}Dear"
    echo
    echo -e "${c}╭════════════════════════════════════════════════⊷"
    echo -e "${c}┃ ${p}❏ ${g}Choose what you want to use. then Click Enter${n}"
    echo -e "${c}╰════════════════════════════════════════════════⊷"
}

# Main menu logic
options=("Free Usage" "Premium")
selected=0

display_menu() {
    clear
    banner2
    echo
    echo -e " ${g}■ \e[4m${p}Select An Option\e[0m ${g}▪︎${n}"
    echo
    for i in "${!options[@]}"; do
        if [ $i -eq $selected ]; then
            echo -e " ${g}〄> ${c}${options[$i]} ${g}<〄${n}"
        else
            echo -e "     ${options[$i]}"
        fi
    done
}

# Main loop
while true; do
    display_menu

    read -rsn1 input

    if [[ "$input" == $'\e' ]]; then
        read -rsn2 -t 0.1 input
        case "$input" in
            '[A') # Up arrow
                ((selected--))
                if [ $selected -lt 0 ]; then
                    selected=$((${#options[@]} - 1))
                fi
                ;;
            '[B') # Down arrow
                ((selected++))
                if [ $selected -ge ${#options[@]} ]; then
                    selected=0
                fi
                ;;
            *) 
                display_menu
                ;;
        esac
    elif [[ "$input" == "" ]]; then # Enter key
        case ${options[$selected]} in
            "Free Usage")
                echo -e "\n ${g}[${n}${HOMES}${g}] ${c}Continue Free..!${n}"
                sleep 1
                setupx
                ;;
            "Premium")
                echo -e "\n ${g}[${n}${HOST}${g}] ${c}Wait for opening Telegram..!${n}"
                sleep 1
                if command -v xdg-open &>/dev/null; then
                    xdg-open "https://t.me/Codexownerbot"
                elif command -v open &>/dev/null; then
                    open "https://t.me/Codexownerbot"
                else
                    echo -e " ${A} ${c}Please open: ${g}https://t.me/Codexownerbot${n}"
                fi
                cd "$HOME"
                rm -rf CODEX
                exit 0
                ;;
        esac
    fi
done