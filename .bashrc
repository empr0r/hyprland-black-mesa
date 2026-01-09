#!/bin/bash

iatest=$(expr index "$-" i)

# Source global definitions
if [ -f /etc/bashrc ]; then
	 . /etc/bashrc
fi

# Enable bash programmable completion features in interactive shells
if [ -f /usr/share/bash-completion/bash_completion ]; then
	. /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
	. /etc/bash_completion
fi

# EXPORTS

# Disable the bell and make it visual
if [[ $iatest > 0 ]]; then bind "set bell-style visible"; fi

# Expand the history size
export HISTFILESIZE=10000
export HISTSIZE=500

# Don't put duplicate lines in the history and do not add lines that start with a space
export HISTCONTROL=erasedups:ignoredups:ignorespace

# Check the window size after each command and, if necessary, update the values of LINES and COLUMNS
shopt -s checkwinsize

# Causes bash to append to history instead of overwriting it so if you start a new terminal, you have old session history
shopt -s histappend
PROMPT_COMMAND='history -a'

# Allow ctrl-S for history navigation (with ctrl-R)
stty -ixon

# Ignore case on auto-completion
# Note: bind used instead of sticking these in .inputrc
if [[ $iatest > 0 ]]; then bind "set completion-ignore-case on"; fi

# Show auto-completion list automatically, without double tab
if [[ $iatest > 0 ]]; then bind "set show-all-if-ambiguous On"; fi

# Set the default editor
export EDITOR=nvim
export VISUAL=nvim
alias edit="\$EDITOR"
alias sedit="sudo \$EDITOR"

# To have colors for ls and all grep commands such as grep, egrep and zgrep
export CLICOLOR=1
export LS_COLORS='no=00:fi=00:di=00;34:ln=01;36:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:ex=01;32:*.tar=01;31:*.tgz=01;31:*.arj=01;31:*.taz=01;31:*.lzh=01;31:*.zip=01;31:*.z=01;31:*.Z=01;31:*.gz=01;31:*.bz2=01;31:*.deb=01;31:*.rpm=01;31:*.jar=01;31:*.jpg=01;35:*.jpeg=01;35:*.gif=01;35:*.bmp=01;35:*.pbm=01;35:*.pgm=01;35:*.ppm=01;35:*.tga=01;35:*.xbm=01;35:*.xpm=01;35:*.tif=01;35:*.tiff=01;35:*.png=01;35:*.mov=01;35:*.mpg=01;35:*.mpeg=01;35:*.avi=01;35:*.fli=01;35:*.gl=01;35:*.dl=01;35:*.xcf=01;35:*.xwd=01;35:*.ogg=01;35:*.mp3=01;35:*.wav=01;35:*.xml=00;31:'
#export GREP_OPTIONS='--color=auto' #deprecated
alias grep="/usr/bin/grep $GREP_OPTIONS"
unset GREP_OPTIONS

# Color for manpages in less makes manpages a little easier to read
export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;31m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[01;44;33m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[01;32m'

# ALIAS'S
# To temporarily bypass an alias, you preceed the command with a \
# EG: the ls command is aliased, but to use the normal ls command you would type \ls

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Edit this .bashrc file
alias ebrc="\$EDITOR ~/.bashrc"

# Show help for this .bashrc file
alias hlp='less ~/.bashrc_help'

# alias to show the date
alias da='date "+%Y-%m-%d %A %T %Z"'

# Alias's to modified commands
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -iv'
alias mkdir='mkdir -p'
alias ps='ps auxf'
alias ping='ping -c 10'
alias less='less -R'
alias cls='clear'
alias spac='sudo pacman'
alias multitail='multitail --no-repeat -c'
alias freshclam='sudo freshclam'
alias vi='vim'
alias svi='sudo vi'
alias vis='vim "+set si"'
alias neofetch='fastfetch'

# Change directory aliases
alias home='cd ~'
alias cd..='cd ..'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# cd into the old directory
alias bd='cd "$OLDPWD"'

# Remove a directory and all files
alias rmd='/bin/rm  --recursive --force --verbose '

# Alias's for multiple directory listing commands
alias la='ls -Alh' # show hidden files
alias ls='ls -aFh --color=always' # add colors and file type extensions
alias lx='ls -lXBh' # sort by extension
alias lk='ls -lSrh' # sort by size
alias lc='ls -lcrh' # sort by change time
alias lu='ls -lurh' # sort by access time
alias lr='ls -lRh' # recursive ls
alias lt='ls -ltrh' # sort by date
alias lm='ls -alh |more' # pipe through 'more'
alias lw='ls -xAh' # wide listing format
alias ll='ls -Fls' # long listing format
alias labc='ls -lap' #alphabetical sort
alias lf="ls -l | egrep -v '^d'" # files only
alias ldir="ls -l | egrep '^d'" # directories only

# alias chmod commands
alias mx='chmod a+x'
alias 000='chmod -R 000'
alias 644='chmod -R 644'
alias 666='chmod -R 666'
alias 755='chmod -R 755'
alias 777='chmod -R 777'

# Search command line history
alias h="history | grep "

# Search running processes
alias p="ps aux | grep "
alias topcpu="/bin/ps -eo pcpu,pid,user,args | sort -k 1 -r | head -10"

# Search files in the current folder
alias f="find . | grep "

# Count all files (recursively) in the current folder
alias countfiles="for t in files links directories; do echo \`find . -type \${t:0:1} | wc -l\` \$t; done 2> /dev/null"

# To see if a command is aliased, a file, or a built-in command
alias checkcommand="type -t"

# Show current network connections to the server
alias ipview="netstat -anpl | grep :80 | awk {'print \$5'} | cut -d\":\" -f1 | sort | uniq -c | sort -n | sed -e 's/^ *//' -e 's/ *\$//'"

# Show open ports
alias openports='netstat -nape --inet'

# Alias's for safe and forced reboots
alias rebootsafe='sudo shutdown -r now'
alias rebootforce='sudo shutdown -r -n now'

# Alias's to show disk space and space used in a folder
alias diskspace="du -S | sort -n -r |more"
alias folders='du -h --max-depth=1'
alias folderssort='find . -maxdepth 1 -type d -print0 | xargs -0 du -sk | sort -rn'
alias tree='tree -CAhF --dirsfirst'
alias treed='tree -CAFd'
alias mountedinfo='df -hT'

# Alias's for archives
alias mktar='tar -cvf'
alias mkbz2='tar -cvjf'
alias mkgz='tar -cvzf'
alias untar='tar -xvf'
alias unbz2='tar -xvjf'
alias ungz='tar -xvzf'

# Show all logs in /var/log
alias logs="sudo find /var/log -type f -exec file {} \; | grep 'text' | cut -d' ' -f1 | sed -e's/:$//g' | grep -v '[0-9]$' | xargs tail -f"

# SHA1
alias sha1='openssl sha1'

# SPECIAL FUNCTIONS

# Filesystem & Directory Management

# Copy file to directory and optionally go to the directory
cpg() {
    if [ "$#" -ne 2 ]; then
        echo "Usage: cpg [file] [directory]"
        return 1
    fi

    local file="$1"
    local dir="$2"

    if [ ! -f "$file" ]; then
        echo "Error: '$file' does not exist or is not a regular file."
        return 1
    fi

    cp "$file" "$dir"
    if [ $? -eq 0 ] && [ -d "$dir" ]; then
        cd "$dir" || echo "Warning: Failed to change directory to '$dir'."
    else
        echo "File copied, but '$dir' is not a directory."
    fi
}


# Create a directory and change to it
mkdirg() {
    if [ "$#" -ne 1 ]; then
        echo "Usage: mkdirg [directory]"
        return 1
    fi

    local dir="$1"

    # Create the directory and handle errors
    mkdir -p "$dir" || {
        echo "Error: Failed to create directory '$dir'."
        return 1
    }

    # Change to the directory and handle errors
    cd "$dir" || {
        echo "Error: Failed to change to directory '$dir'."
        return 1
    }
}


# Move a file to a directory and change to that directory
mvg() {
    if [ "$#" -ne 2 ]; then
        echo "Usage: mvg [file] [directory]"
        return 1
    fi

    local file="$1"
    local dir="$2"

    # Check if the directory exists
    if [ ! -d "$dir" ]; then
        echo "Error: Destination directory '$dir' does not exist."
        return 1
    fi

    # Move the file and handle errors
    mv "$file" "$dir" || {
        echo "Error: Failed to move '$file' to '$dir'."
        return 1
    }

    # Change to the directory and handle errors
    cd "$dir" || {
        echo "Error: Failed to change to directory '$dir'."
        return 1
    }
}


# Returns the last 2 fields of the working directory
pwdtail ()
{
	pwd|awk -F/ '{nlast = NF -1;print $nlast"/"$NF}'
}

# Moves up a specified number of directories
up() {
    if [ "$#" -ne 1 ]; then
        echo "Usage: up [number_of_directories]"
        return 1
    fi

    local limit="$1"
    local target_dir=""
    local current_dir="$(pwd)"

    # Validate the input
    if ! [[ "$limit" =~ ^[0-9]+$ ]]; then
        echo "Error: '$limit' is not a valid number."
        return 1
    fi

    if [ "$limit" -le 0 ]; then
        echo "Error: Number of directories must be greater than zero."
        return 1
    fi

    # Build the target directory path
    for ((i=0; i < limit; i++)); do
        target_dir="../$target_dir"
    done

    # Resolve the target directory and change to it
    cd "$current_dir/$target_dir" || {
        echo "Error: Failed to move up $limit directories."
        return 1
    }
}


# Networking

# Show current network information
netinfo() {
    if command -v ip &> /dev/null; then
        # Use ip command
        echo "--------------- Network Information ---------------"
        ip addr show | awk '/inet / {print $2}'
        echo ""
        ip addr show | awk '/broadcast / {print $4}'
        echo ""
        ip addr show | awk '/inet / {print $NF}'
        ip addr show | awk '/link\/ether/ {print $2}'
        echo "---------------------------------------------------"
    elif command -v ifconfig &> /dev/null; then
        # Fall back to ifconfig
        echo "--------------- Network Information ---------------"
        ifconfig | awk '/inet addr:/ {print $2}'
        echo ""
        ifconfig | awk '/Bcast:/ {print $3}'
        echo ""
        ifconfig | awk '/inet addr:/ {print $4}'
        ifconfig | awk '/ether/ {print $2}'
        echo "---------------------------------------------------"
    else
        echo "Network information not available."
    fi
}

# IP address lookup
alias whatip='whatsmyip'
alias whatmyip='whatsmyip'
alias whatismyip='whatsmyip'
function whatsmyip() {
    local internal_ip_eth
    local internal_ip_wifi
    local external_ip

    # Internal IP Lookup for Ethernet (eth0)
    if command -v ip &> /dev/null; then
        internal_ip_eth=$(ip addr show eth0 | awk '/inet / {print $2}' | cut -d'/' -f1)
    else
        internal_ip_eth=$(/sbin/ifconfig eth0 | grep "inet addr" | awk -F: '{print $2}' | awk '{print $1}')
    fi

    # Internal IP Lookup for Wi-Fi (wlan0 or equivalent)
    if command -v ip &> /dev/null; then
        internal_ip_wifi=$(ip addr show wlan0 | awk '/inet / {print $2}' | cut -d'/' -f1)
    else
        internal_ip_wifi=$(/sbin/ifconfig wlan0 | grep "inet addr" | awk -F: '{print $2}' | awk '{print $1}')
    fi

    echo "--------------- Network Information ---------------"

    if [ -n "$internal_ip_eth" ]; then
        echo "Ethernet (eth0) Internal IP: $internal_ip_eth"
    else
        echo "Ethernet (eth0) Internal IP: Not found"
    fi

    if [ -n "$internal_ip_wifi" ]; then
        echo "Wi-Fi (wlan0) Internal IP: $internal_ip_wifi"
    else
        echo "Wi-Fi (wlan0) Internal IP: Not found"
    fi

    # External IP Lookup
    external_ip=$(curl -s http://ifconfig.me/ip)

    if [ -n "$external_ip" ]; then
        echo "External IP: $external_ip"
    else
        echo "External IP: Not found"
    fi

    echo "---------------------------------------------------"
}

# System Information

# Edit the Apache configuration
apacheconfig () {
    # Define an array of potential file locations
    locations=(
        /etc/httpd/conf/httpd.conf
        /etc/apache2/apache2.conf
    )

    # Loop through locations and edit the first found file
    for file in "${locations[@]}"; do
        if [ -f "$file" ]; then
            sedit "$file"
            return 0
        fi
    done

    # If no file is found, search for possible locations
    echo "Error: Apache config file could not be found."
    echo "Searching for possible locations:"
    sudo updatedb && locate httpd.conf apache2.conf
}

# View Apache logs
apachelog() {
    local log_dir

    # Check for Apache configuration file locations
    if [ -f /etc/httpd/conf/httpd.conf ]; then
        log_dir="/var/log/httpd"
    elif [ -f /etc/apache2/apache2.conf ]; then
        log_dir="/var/log/apache2"
    else
        echo "Error: Apache configuration file not found."
        return 1
    fi

    # Ensure the log directory exists
    if [ ! -d "$log_dir" ]; then
        echo "Error: Log directory $log_dir does not exist."
        return 1
    fi

    # List log files and display them using multitail
    cd "$log_dir" || {
        echo "Error: Failed to change to directory $log_dir."
        return 1
    }

    echo "Viewing logs in $log_dir:"
    ls -xAh

    multitail --no-repeat -c -s 2 "$log_dir"/*.log || {
        echo "Error: Failed to run multitail on log files."
        return 1
    }
}

# Show the current distribution
distro() {
    local dtype="unknown"

    if [ -f /etc/os-release ]; then
        # freedesktop.org and systemd
        . /etc/os-release

        case "$ID" in
            alpine)
                dtype="alpine"
                ;;
            centos|ol)
                dtype="redhat"
                ;;
            debian)
                dtype="debian"
                ;;
            ubuntu|linuxmint|mx)
                dtype="$ID"
                ;;
            arch)
                dtype="arch"
                ;;
            gentoo)
                dtype="gentoo"
                ;;
            fedora)
                dtype="fedora"
                ;;
            opensuse-leap|opensuse|sles)
                dtype="suse"
                ;;
            slackware)
                dtype="slackware"
                ;;
            *)
                dtype="$ID"
                ;;
        esac
    elif [ -f /etc/void-release ]; then
        dtype="void"
    elif [ -f /etc/Solus-release ]; then
        dtype="solus"
    elif [ -f /etc/OpenBSD-release ]; then
        dtype="openbsd"
    elif [ -f /etc/debian_version ]; then
        dtype="debian"
    elif [ -f /etc/gentoo-release ]; then
        dtype="gentoo"
    elif [ -f /etc/slackware-version ]; then
        dtype="slackware"
    elif [ -f /etc/fedora-release ]; then
        dtype="fedora"
    fi

    echo "$dtype"
}

# Edit the MySQL configuration file
mysqlconfig () {
    # Define an array of potential file locations
    locations=(
        /etc/my.cnf
        /etc/mysql/my.cnf
        /usr/local/etc/my.cnf
        /usr/bin/mysql/my.cnf
        ~/my.cnf
        ~/.my.cnf
    )

    # Loop through locations and edit the first found file
    for file in "${locations[@]}"; do
        if [ -f "$file" ]; then
            sedit "$file"
            return 0
        fi
    done

    # If no file is found, search for possible locations
    echo "Error: my.cnf file could not be found."
    echo "Searching for possible locations:"
    sudo updatedb && locate my.cnf
}

# Edit the PHP configuration file
phpconfig () {
    # Define an array of potential file locations
    locations=(
        /etc/php.ini
        /etc/php/php.ini
        /etc/php5/php.ini
        /usr/bin/php5/bin/php.ini
        /etc/php5/apache2/php.ini
    )

    # Loop through locations and edit the first found file
    for file in "${locations[@]}"; do
        if [ -f "$file" ]; then
            sedit "$file"
            return 0
        fi
    done

    # If no file is found, search for possible locations
    echo "Error: php.ini file could not be found."
    echo "Searching for possible locations:"
    sudo updatedb && locate php.ini
}

ver() {
    # Define an associative array with file paths and commands
    declare -A files=(
        ["/etc/debian_version"]="cat /etc/debian_version"
        ["/etc/gentoo-release"]="cat /etc/gentoo-release"
        ["/etc/slackware-version"]="cat /etc/slackware-version"
        ["/etc/fedora-release"]="grep -oP 'release \\K[\\d.]+' /etc/fedora-release"
        ["/etc/Solus-release"]="head -n 1 /etc/Solus-release"
        ["/etc/OpenBSD-release"]="cat /etc/OpenBSD-release"
        ["/etc/void-release"]="cat /etc/void-release"
        ["/etc/redhat-release"]="grep -oP 'release \\K[\\d.]+' /etc/redhat-release"
        ["/proc/version"]="cat /proc/version"
        ["/etc/issue"]="head -n 1 /etc/issue"
    )

    # Loop through array and execute command for the first found file
    for file in "${!files[@]}"; do
        if [ -f "$file" ]; then
            eval "${files[$file]}"
            return 0
        fi
    done

    # If no known version file is found, return "unknown"
    echo "unknown"
}

# PC hardware report
alias whatpc='whatsmypc'
alias whatmypc='whatsmypc'
alias whatismypc='whatsmypc'
whatsmypc() {
    echo "System Information Report"

    # Get CPU information
    echo -e "\nCPU Information:"
    lscpu | grep -E 'Model name|Architecture|CPU(s)|Thread|Core|Socket'

    # Get GPU information
    echo -e "\nGPU Information:"
    lspci | grep -E 'VGA|3D'

    # Get Memory information
    echo -e "\nMemory Information:"
    free -h
    echo -e "\nDetailed Memory Information:"
    sudo dmidecode -t memory | grep -E 'Size:|Type:|Speed:'

    # Get Storage information
    echo -e "\nStorage Information:"
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT
    echo -e "\nDetailed Storage Information:"
    lsblk -o NAME,FSTYPE,LABEL,UUID,MOUNTPOINT,SIZE

    # Get Motherboard information
    echo -e "\nMotherboard Information:"
    sudo dmidecode -t baseboard | grep -E 'Manufacturer|Product Name|Version'

    # Get Network information
    echo -e "\nNetwork Information:"
    ip link show

    # Get Audio information
    echo -e "\nAudio Information:"
    lspci | grep -i audio

    echo -e "\nEnd of System Information Report"
}

# Text Processing & File Operations

# Copy file with a progress bar
cpp() {
    src="$1"
    dest="$2"

    # Ensure destination directory exists
    if [ ! -d "$dest" ]; then
        echo "Destination directory does not exist: $dest"
        return 1
    fi

    # Get the file size for progress calculation
    total_size=$(stat --format="%s" "$src")
    copied_size=0
    block_size=4096

    # Open source and destination files
    exec 3<"$src"
    exec 4>"$dest/$(basename "$src")"

    # Copy with progress display
    while true; do
        # Read a block from the source file
        read -u 3 -n $block_size data
        if [ $? -ne 0 ]; then
            break
        fi

        # Write the block to the destination file
        echo -n "$data" >&4

        # Update copied size
        copied_size=$((copied_size + block_size))

        # Calculate progress
        percent=$((copied_size * 100 / total_size))
        printf "\r%3d%% [%-50s]" $percent $(printf "%0.s=" $(seq 1 $((percent / 2))))

        if [ $copied_size -ge $total_size ]; then
            break
        fi
    done

    # Close file descriptors
    exec 3<&-
    exec 4<&-

    echo -e "\nCopy completed!"
}

# Extracts any archive(s) (if unp isn't installed)
extract () {
    for archive in "$@"; do
        if [ -f "$archive" ]; then
            case "$archive" in
                *.tar.bz2)   tar xvjf "$archive" || echo "Failed to extract '$archive'" ;;
                *.tar.gz)    tar xvzf "$archive" || echo "Failed to extract '$archive'" ;;
                *.bz2)       bunzip2 "$archive" || echo "Failed to extract '$archive'" ;;
                *.rar)       unrar x "$archive" || echo "Failed to extract '$archive'" ;;
                *.gz)        gunzip "$archive" || echo "Failed to extract '$archive'" ;;
                *.tar)       tar xvf "$archive" || echo "Failed to extract '$archive'" ;;
                *.tbz2)      tar xvjf "$archive" || echo "Failed to extract '$archive'" ;;
                *.tgz)       tar xvzf "$archive" || echo "Failed to extract '$archive'" ;;
                *.zip)       unzip "$archive" || echo "Failed to extract '$archive'" ;;
                *.Z)         uncompress "$archive" || echo "Failed to extract '$archive'" ;;
                *.7z)        7z x "$archive" || echo "Failed to extract '$archive'" ;;
                *)           echo "Don't know how to extract '$archive'..." ;;
            esac
        else
            echo "'$archive' is not a valid file!"
        fi
    done
}

# Searches for text in all files in the current folder
ftext ()
{
	# -i case-insensitive
	# -I ignore binary files
	# -H causes filename to be printed
	# -r recursive search
	# -n causes line number to be printed
	# optional: -F treat search term as a literal, not a regular expression
	# optional: -l only print filenames and not the matching lines ex. grep -irl "$1" *
	grep -iIHrn --color=always "$1" . | less -r
}

# Trim leading and trailing spaces (for scripts)
trim()
{
	local var=$@
	var="${var#"${var%%[![:space:]]*}"}"  # remove leading whitespace characters
	var="${var%"${var##*[![:space:]]}"}"  # remove trailing whitespace characters
	echo -n "$var"
}

# Encryption & Hashing

#encryption will add more later
cipher () {
    if [ $# -lt 2 ]; then
        echo "Usage: cipher [rot13|hash|md5|sha1|base64|aes|hex] [optional: -d] [string]"
        return 1
    fi

    command=$1
    shift
    decode=false
    iterations=10000

    # Check for the decode flag
    if [ "$1" == "-d" ]; then
        decode=true
        shift
    fi

    # Check for custom iteration count for AES (e.g., -i 50000)
    if [ "$1" == "-i" ]; then
        iterations=$2
        shift 2
    fi

    input="$*"

    case $command in
        rot13)
            if [ -z "$input" ]; then
                tr 'A-Za-z' 'N-ZA-Mn-za-m'
            else
                echo "$input" | tr 'A-Za-z' 'N-ZA-Mn-za-m'
            fi
            ;;
        hash)
            if [ -z "$input" ]; then
                echo "No string provided for hashing."
            else
                echo -n "$input" | sha256sum | awk '{print $1}'
            fi
            ;;
        md5)
            if [ -z "$input" ]; then
                echo "No string provided for MD5."
            else
                echo -n "$input" | md5sum | awk '{print $1}'
            fi
            ;;
        sha1)
            if [ -z "$input" ]; then
                echo "No string provided for SHA-1."
            else
                echo -n "$input" | sha1sum | awk '{print $1}'
            fi
            ;;
        base64)
            if $decode; then
                if [ -z "$input" ]; then
                    base64 -d
                else
                    echo "$input" | base64 -d
                    echo
                fi
            else
                if [ -z "$input" ]; then
                    base64
                else
                    echo -n "$input" | base64
                fi
            fi
            ;;
        aes)
            if [ -z "$input" ]; then
                echo "No string provided for AES."
            else
                # Prompt the user for the password
                read -s -p "Enter password: " password
                echo

                if $decode; then
                    # Decrypt the input if -d flag is present
                    echo "$input" | openssl enc -aes-256-cbc -pbkdf2 -d -base64 -iter "$iterations" -pass pass:"$password"
                    echo
                else
                    # Encrypt the input if no -d flag
                    echo -n "$input" | openssl enc -aes-256-cbc -pbkdf2 -base64 -iter "$iterations" -pass pass:"$password"
                fi
            fi
            ;;
        hex)
            if $decode; then
                if [ -z "$input" ]; then
                    xxd -r -p
                else
                    echo "$input" | xxd -r -p
                    echo
                fi
            else
                if [ -z "$input" ]; then
                    xxd -p
                else
                    echo -n "$input" | xxd -p
                fi
            fi
            ;;
        *)
            echo "Invalid option. Use rot13, hash, md5, sha1, base64, aes, or hex."
            return 1
            ;;
    esac
}

# Package Management

# Function to auto-detect the AUR helper and install an AUR package
aur() {
    # Package name from argument
    PACKAGE=$1

    # Check for paru first and use it if available
    if command -v paru > /dev/null; then
        paru -S --noconfirm "$PACKAGE"
    # Check for yay and use it if available
    elif command -v yay > /dev/null; then
        yay -S --noconfirm "$PACKAGE"
    # Check for trizen and use it if available
    elif command -v trizen > /dev/null; then
        trizen -S --noconfirm "$PACKAGE"
    # Check for pikaur and use it if available
    elif command -v pikaur > /dev/null; then
        pikaur -S --noconfirm "$PACKAGE"
    # Check for yaourt and use it if available
    elif command -v yaourt > /dev/null; then
        yaourt -S --noconfirm "$PACKAGE"
    else
        echo "No AUR helper found. Please install one."
        return 1
    fi
}


# Function to auto-detect the package manager and install a package
download() {
    # Package name from argument
    PACKAGE=$1

    # Detecting the package manager
    if command -v apt-get > /dev/null; then
        sudo apt-get install -y "$PACKAGE"
    elif command -v dnf > /dev/null; then
        sudo dnf install -y "$PACKAGE"
    elif command -v yum > /dev/null; then
        sudo yum install -y "$PACKAGE"
    elif command -v pacman > /dev/null; then
        sudo pacman -S --noconfirm "$PACKAGE"
    elif command -v zypper > /dev/null; then
        sudo zypper install -y "$PACKAGE"
    elif command -v xbps-install > /dev/null; then
        sudo xbps-install -Sy "$PACKAGE"
    elif command -v emerge > /dev/null; then
        sudo emerge "$PACKAGE"
    elif command -v nix-env > /dev/null; then
        nix-env -i "$PACKAGE"
    elif command -v guix > /dev/null; then
        guix package -i "$PACKAGE"
    elif command -v slapt-get > /dev/null; then
        sudo slapt-get --install "$PACKAGE"
    elif command -v slackpkg > /dev/null; then
        sudo slackpkg install "$PACKAGE"
    elif command -v pkg > /dev/null; then
        sudo pkg install "$PACKAGE"
    else
        echo "Package manager not found or not supported."
        return 1
    fi
}

# Function to auto-detect the package manager and update/upgrade system
update() {
    # Detecting the package manager and running the update/upgrade command
    if command -v apt-get > /dev/null; then
        sudo apt-get update && sudo apt-get upgrade -y
    elif command -v dnf > /dev/null; then
        sudo dnf upgrade --refresh -y
    elif command -v yum > /dev/null; then
        sudo yum update -y
    elif command -v pacman > /dev/null; then
        sudo pacman -Syyu --noconfirm
    elif command -v zypper > /dev/null; then
        sudo zypper refresh && sudo zypper update -y
    elif command -v xbps-install > /dev/null; then
        sudo xbps-install -Syu
    elif command -v emerge > /dev/null; then
        sudo emerge --sync && sudo emerge --update --deep --with-bdeps=y @world
    elif command -v nix-env > /dev/null; then
        nix-channel --update && nix-env -u '*'
    elif command -v guix > /dev/null; then
        guix pull && guix package -u
    elif command -v slapt-get > /dev/null; then
        sudo slapt-get --update && sudo slapt-get --upgrade
    elif command -v slackpkg > /dev/null; then
        sudo slackpkg update && sudo slackpkg upgrade-all
    elif command -v pkg > /dev/null; then
        sudo pkg update && sudo pkg upgrade
    else
        echo "Package manager not found or not supported."
        return 1
    fi
}

# Miscellaneous

# Automatically install the needed support files for this .bashrc file
install_bashrc_support() {
    local dtype pkgmgr packages aur_helper aur_install

    # Detect the distribution directly
    if [ -f /etc/os-release ]; then
        dtype=$(grep ^ID= /etc/os-release | cut -d'=' -f2 | tr -d '"')
    else
        echo "Error: Unable to detect the distribution."
        return 1
    fi

    packages="multitail tree"
    aur_helper="paru yay"

    case $dtype in
        "rhel" | "fedora" | "centos")
            pkgmgr="sudo yum install -y"
            ;;
        "suse" | "opensuse")
            pkgmgr="sudo zypper install -y"
            ;;
        "debian" | "ubuntu")
            pkgmgr="sudo apt-get install -y"
            ;;
        "gentoo")
            pkgmgr="sudo emerge"
            ;;
        "mandriva")
            pkgmgr="sudo urpmi"
            ;;
        "arch")
            echo "Arch Linux detected. Installing bashrc support and packages..."
            for helper in $aur_helper; do
                if command -v $helper &>/dev/null; then
                    aur_install="$helper -S --noconfirm multitail"
                    break
                fi
            done

            if [ -z "$aur_install" ]; then
                echo "Error: AUR helper (paru or yay) not found. AUR package installation skipped."
                return 1
            else
                $aur_install
                sudo pacman -S --noconfirm tree
            fi
            return 0
            ;;
        *)
            echo "Error: Unsupported or unknown distribution. Bashrc support installation failed."
            return 1
            ;;
    esac

    echo "$dtype based system detected. Installing bashrc support and packages..."
    $pkgmgr $packages
}



sfc() {
    # Function to check and repair the filesystem
    fsck_check() {
        lsblk
        read -p "Enter the partition (e.g., /dev/sdXn) to check with fsck: " partition
        sudo fsck -f "$partition"
    }

    # Function to verify the integrity of installed packages
    package_check() {
        if command -v pacman &> /dev/null; then
            sudo pacman -Qkk
        elif command -v dpkg &> /dev/null; then
            sudo debsums -s
        elif command -v emerge &> /dev/null; then
            qcheck -a
        elif command -v slackpkg &> /dev/null; then
            sudo slackpkg check-updates
        elif command -v rpm &> /dev/null && command -v dnf &> /dev/null; then
            sudo rpm -Va
        else
            echo "Unsupported package manager. Please add support for your system."
        fi
    }

    # Function to check and install AIDE if not already installed
    aide_check() {
        if ! command -v aide &> /dev/null; then
            echo "AIDE is not installed. Installing AIDE..."
            if command -v paru &> /dev/null; then
                paru -S --skipreview aide
            elif command -v yay &> /dev/null; then
                yay -S aide
            elif command -v apt &> /dev/null; then
                sudo apt update && sudo apt install aide
            elif command -v emerge &> /dev/null; then
                sudo emerge --ask aide
            elif command -v slackpkg &> /dev/null; then
                sudo slackpkg update && sudo slackpkg install aide
            elif command -v dnf &> /dev/null; then
                sudo dnf install aide
            else
                echo "Unsupported package manager. Please add support for your system."
                return
            fi
            sudo aide --init
            sudo mv /var/lib/aide/aide.db.new.gz /var/lib/aide/aide.db.gz
        else
            echo "AIDE is already installed."
            sudo aide --init
            sudo mv /var/lib/aide/aide.db.new.gz /var/lib/aide/aide.db.gz
        fi
        sudo aide --check
    }

    # Run all checks
    fsck_check
    read -p "Press Enter to continue to package integrity check..."
    package_check
    read -p "Press Enter to continue to AIDE check..."
    aide_check
}


# Optional

# Comment out if you don't want it

# Automatically do an ls after each cd
cd ()
{
	if [ -n "$1" ]; then
		builtin cd "$@" && ls
	else
		builtin cd ~ && ls
	fi
}

# Command Prompt Setup

alias cpu="grep 'cpu ' /proc/stat | awk '{usage=(\$2+\$4)*100/(\$2+\$4+\$5)} END {print usage}' | awk '{printf(\"%.1f\n\", \$1)}'"
function __setprompt
{
	local LAST_COMMAND=$? # Must come first!x
	    function parse_git_branch {
        git branch 2>/dev/null | grep '*' | sed 's/* //'
    }

	# Define colors
    local BLACK="\033[0;30m"
    local DARKGRAY="\033[38;5;239m"
    local WHITE="\033[1;37m"
    local LIGHTGRAY="\033[0;37m"

    local YELLOW="\033[0;33m"
    local BROWN="\033[0;33m"
    local LIGHTYELLOW="\033[1;33m"

    local RED="\033[0;31m"
    local LIGHTRED="\033[1;31m"

    local GREEN="\033[0;32m"
    local LIGHTGREEN="\033[1;32m"

    local BLUE="\033[0;34m"
    local LIGHTBLUE="\033[1;34m"

    local MAGENTA="\033[0;35m"
    local LIGHTMAGENTA="\033[1;35m"

    local CYAN="\033[0;36m"
    local LIGHTCYAN="\033[1;36m"

    local NOCOLOR="\033[0m"


	# Show error exit code if there is one
	if [[ $LAST_COMMAND != 0 ]]; then
		# PS1="\[${RED}\](\[${LIGHTRED}\]ERROR\[${RED}\])-(\[${LIGHTRED}\]Exit Code \[${WHITE}\]${LAST_COMMAND}\[${RED}\])-(\[${LIGHTRED}\]"
		PS1="\[${DARKGRAY}\](\[${LIGHTRED}\]ERROR\[${DARKGRAY}\])-(\[${RED}\]Exit Code \[${LIGHTRED}\]${LAST_COMMAND}\[${DARKGRAY}\])-(\[${RED}\]"

		 #elif [ $LAST_COMMAND == ]; then
			#PS1+=""
		if [[ $LAST_COMMAND == 1 ]]; then
			PS1+="General error"
		elif [ $LAST_COMMAND == 2 ]; then
			PS1+="Missing keyword, command, or permission problem"
		elif [ $LAST_COMMAND == 3 ]; then
			PS1+="Incorrect command line parameters"
		elif [ $LAST_COMMAND == 4 ]; then
			PS1+="System call failed"
		elif [ $LAST_COMMAND == 5 ]; then
			PS1+="Program is not executable"
		elif [ $LAST_COMMAND == 6 ]; then
			PS1+="No such device or address"
		elif [ $LAST_COMMAND == 7 ]; then
			PS1+="Argument list too long"
		elif [ $LAST_COMMAND == 8 ]; then
			PS1+="Executable format error"
		elif [ $LAST_COMMAND == 9 ]; then
			PS1+="Bad file descriptor"
		elif [ $LAST_COMMAND == 10 ]; then
			PS1+="No child processes"
		elif [ $LAST_COMMAND == 11 ]; then
			PS1+="Resource temporarily unavailable"
		elif [ $LAST_COMMAND == 12 ]; then
			PS1+="Insufficient memory"
		elif [ $LAST_COMMAND == 13 ]; then
			PS1+="Permission denied"
		elif [ $LAST_COMMAND == 14 ]; then
			PS1+="Bad address"
		elif [ $LAST_COMMAND == 15 ]; then
			PS1+="Block device required"
		elif [ $LAST_COMMAND == 16 ]; then
			PS1+="Device or resource busy"
		elif [ $LAST_COMMAND == 17 ]; then
			PS1+="File already exists"
		elif [ $LAST_COMMAND == 18 ]; then
			PS1+="Cross-device link not allowed"
		elif [ $LAST_COMMAND == 19 ]; then
			PS1+="No such device available"
		elif [ $LAST_COMMAND == 20 ]; then
			PS1+="Not a directory"
		elif [ $LAST_COMMAND == 21 ]; then
			PS1+="Is a directory"
		elif [ $LAST_COMMAND == 22 ]; then
			PS1+="Invalid argument"
		elif [ $LAST_COMMAND == 23 ]; then
			PS1+="Too many open files in system"
		elif [ $LAST_COMMAND == 24 ]; then
			PS1+="Too many open files"
		elif [ $LAST_COMMAND == 25 ]; then
			PS1+="Inappropriate ioctl for device"
		elif [ $LAST_COMMAND == 26 ]; then
			PS1+="Text file busy"
		elif [ $LAST_COMMAND == 27 ]; then
			PS1+="File too large"
		elif [ $LAST_COMMAND == 28 ]; then
			PS1+="No space left on device"
		elif [ $LAST_COMMAND == 29 ]; then
			PS1+="Illegal seek operation"
		elif [ $LAST_COMMAND == 30 ]; then
			PS1+="Read-only file system"
		elif [ $LAST_COMMAND == 31 ]; then
			PS1+="Too many links"
		elif [ $LAST_COMMAND == 32 ]; then
			PS1+="Broken pipe"
		elif [ $LAST_COMMAND == 33 ]; then
			PS1+="Math argument out of domain"
		elif [ $LAST_COMMAND == 34 ]; then
			PS1+="Math result not representable"
		elif [ $LAST_COMMAND == 35 ]; then
			PS1+="Resource deadlock avoided"
		elif [ $LAST_COMMAND == 36 ]; then
			PS1+="File name too long"
		elif [ $LAST_COMMAND == 37 ]; then
			PS1+="No locks available"
		elif [ $LAST_COMMAND == 38 ]; then
			PS1+="Function not implemented"
		elif [ $LAST_COMMAND == 39 ]; then
			PS1+="Directory not empty"
		elif [ $LAST_COMMAND == 40 ]; then
			PS1+="Too many symbolic links"
		elif [ $LAST_COMMAND == 41 ]; then
			PS1+="Operation would block"
		elif [ $LAST_COMMAND == 42 ]; then
			PS1+="No message of desired type"
		elif [ $LAST_COMMAND == 43 ]; then
			PS1+="Identifier removed"
		elif [ $LAST_COMMAND == 44 ]; then
			PS1+="Channel number out of range"
		elif [ $LAST_COMMAND == 45 ]; then
			PS1+="Level 2 not synchronized"
		elif [ $LAST_COMMAND == 46 ]; then
			PS1+="Level 3 halted"
		elif [ $LAST_COMMAND == 47 ]; then
			PS1+="Level 3 reset"
		elif [ $LAST_COMMAND == 48 ]; then
			PS1+="Link number out of range"
		elif [ $LAST_COMMAND == 49 ]; then
			PS1+="Protocol driver not attached"
		elif [ $LAST_COMMAND == 50 ]; then
			PS1+="No CSI structure available"
		elif [ $LAST_COMMAND == 51 ]; then
			PS1+="Level 2 halted"
		elif [ $LAST_COMMAND == 52 ]; then
			PS1+="Invalid exchange"
		elif [ $LAST_COMMAND == 53 ]; then
			PS1+="Invalid request descriptor"
		elif [ $LAST_COMMAND == 54 ]; then
			PS1+="Exchange full"
		elif [ $LAST_COMMAND == 55 ]; then
			PS1+="No anode"
		elif [ $LAST_COMMAND == 56 ]; then
			PS1+="Invalid request code"
		elif [ $LAST_COMMAND == 57 ]; then
			PS1+="Invalid slot"
		elif [ $LAST_COMMAND == 58 ]; then
			PS1+="Bad font file format"
		elif [ $LAST_COMMAND == 59 ]; then
			PS1+="Device not a stream"
		elif [ $LAST_COMMAND == 60 ]; then
			PS1+="No data available"
		elif [ $LAST_COMMAND == 61 ]; then
			PS1+="Timer expired"
		elif [ $LAST_COMMAND == 62 ]; then
			PS1+="Out of streams resources"
		elif [ $LAST_COMMAND == 63 ]; then
			PS1+="Machine not on the network"
		elif [ $LAST_COMMAND == 64 ]; then
			PS1+="Package not installed"
		elif [ $LAST_COMMAND == 65 ]; then
			PS1+="Object is remote"
		elif [ $LAST_COMMAND == 66 ]; then
			PS1+="Link has been severed"
		elif [ $LAST_COMMAND == 67 ]; then
			PS1+="Advertise error"
		elif [ $LAST_COMMAND == 68 ]; then
			PS1+="Srmount error"
		elif [ $LAST_COMMAND == 69 ]; then
			PS1+="Communication error on send"
		elif [ $LAST_COMMAND == 70 ]; then
			PS1+="Protocol error"
		elif [ $LAST_COMMAND == 71 ]; then
			PS1+="Multihop attempted"
		elif [ $LAST_COMMAND == 72 ]; then
			PS1+="RFS specific error"
		elif [ $LAST_COMMAND == 73 ]; then
			PS1+="Bad message"
		elif [ $LAST_COMMAND == 74 ]; then
			PS1+="Value too large for defined data type"
		elif [ $LAST_COMMAND == 75 ]; then
			PS1+="Name not unique on network"
		elif [ $LAST_COMMAND == 76 ]; then
			PS1+="File descriptor in bad state"
		elif [ $LAST_COMMAND == 77 ]; then
			PS1+="Remote address changed"
		elif [ $LAST_COMMAND == 78 ]; then
			PS1+="Cannot access a needed shared library"
		elif [ $LAST_COMMAND == 79 ]; then
			PS1+="Given log file is inaccessible"
		elif [ $LAST_COMMAND == 80 ]; then
			PS1+="Bad message queue identifier"
		elif [ $LAST_COMMAND == 81 ]; then
			PS1+="Identifier removed from system"
		elif [ $LAST_COMMAND == 82 ]; then
			PS1+="No message available on the queue"
		elif [ $LAST_COMMAND == 83 ]; then
			PS1+="Device not a stream"
		elif [ $LAST_COMMAND == 84 ]; then
			PS1+="Bad message format"
		elif [ $LAST_COMMAND == 85 ]; then
			PS1+="Invalid ioctl for device"
		elif [ $LAST_COMMAND == 86 ]; then
			PS1+="Timer expired"
		elif [ $LAST_COMMAND == 87 ]; then
			PS1+="Out of streams resources"
		elif [ $LAST_COMMAND == 88 ]; then
			PS1+="Link has been severed"
		elif [ $LAST_COMMAND == 89 ]; then
			PS1+="Advertise error"
		elif [ $LAST_COMMAND == 90 ]; then
			PS1+="Srmount error"
		elif [ $LAST_COMMAND == 91 ]; then
			PS1+="Communication error on send"
		elif [ $LAST_COMMAND == 92 ]; then
			PS1+="Protocol error"
		elif [ $LAST_COMMAND == 93 ]; then
			PS1+="Multihop attempted"
		elif [ $LAST_COMMAND == 94 ]; then
			PS1+="RFS specific error"
		elif [ $LAST_COMMAND == 95 ]; then
			PS1+="Bad message"
		elif [ $LAST_COMMAND == 96 ]; then
			PS1+="Value too large for defined data type"
		elif [ $LAST_COMMAND == 97 ]; then
			 PS1+="Name not unique on network"
		elif [ $LAST_COMMAND == 98 ]; then
			PS1+="File descriptor in bad state"
		elif [ $LAST_COMMAND == 99 ]; then
			PS1+="Remote address changed"
		elif [ $LAST_COMMAND == 100 ]; then
			PS1+="Network is down"
		elif [ $LAST_COMMAND == 101 ]; then
			PS1+="Network unreachable"
		elif [ $LAST_COMMAND == 102 ]; then
			PS1+="Connection refused"
		elif [ $LAST_COMMAND == 103 ]; then
			PS1+="Connection reset by peer"
		elif [ $LAST_COMMAND == 104 ]; then
			PS1+="No buffer space available"
		elif [ $LAST_COMMAND == 105 ]; then
			PS1+="Transport endpoint is already connected"
		elif [ $LAST_COMMAND == 106 ]; then
			PS1+="Transport endpoint is not connected"
		elif [ $LAST_COMMAND == 107 ]; then
			PS1+="Cannot send after transport endpoint shutdown"
		elif [ $LAST_COMMAND == 108 ]; then
			PS1+="Too many references: cannot splice"
		elif [ $LAST_COMMAND == 109 ]; then
			PS1+="Connection timed out"
		elif [ $LAST_COMMAND == 110 ]; then
			PS1+="Connection refused"
		elif [ $LAST_COMMAND == 111 ]; then
			PS1+="Host is down"
		elif [ $LAST_COMMAND == 112 ]; then
			PS1+="No route to host"
		elif [ $LAST_COMMAND == 113 ]; then
			PS1+="Operation already in progress"
		elif [ $LAST_COMMAND == 114 ]; then
			PS1+="Operation now in progress"
		elif [ $LAST_COMMAND == 115 ]; then
			PS1+="Stale file handle"
		elif [ $LAST_COMMAND == 116 ]; then
			PS1+="Structure needs cleaning"
		elif [ $LAST_COMMAND == 117 ]; then
			PS1+="Not a XENIX named type file"
		elif [ $LAST_COMMAND == 118 ]; then
			PS1+="No XENIX semaphores available"
		elif [ $LAST_COMMAND == 119 ]; then
			PS1+="Is a named type file"
		elif [ $LAST_COMMAND == 126 ]; then
			PS1+="Permission problem or command not executable"
		elif [ $LAST_COMMAND == 127 ]; then
			PS1+="Command not found"
		elif [ $LAST_COMMAND == 128 ]; then
			PS1+="Invalid argument to exit"
		elif [ $LAST_COMMAND == 129 ]; then
			PS1+="Fatal error signal 1"
		elif [ $LAST_COMMAND == 130 ]; then
			PS1+="Script terminated by Control-C"
		elif [ $LAST_COMMAND == 131 ]; then
			PS1+="Fatal error signal 3"
		elif [ $LAST_COMMAND == 132 ]; then
			PS1+="Fatal error signal 4"
		elif [ $LAST_COMMAND == 133 ]; then
			PS1+="Fatal error signal 5"
		elif [ $LAST_COMMAND == 134 ]; then
			PS1+="Fatal error signal 6"
		elif [ $LAST_COMMAND == 135 ]; then
			PS1+="Fatal error signal 7"
		elif [ $LAST_COMMAND == 136 ]; then
			PS1+="Fatal error signal 8"
		elif [ $LAST_COMMAND == 137 ]; then
			PS1+="Fatal error signal 9"
		elif [ $LAST_COMMAND -gt 255 ]; then
			PS1+="Exit status out of range"
		else
			PS1+="$LAST_COMMAND Unknown error code"
		fi
		PS1+="\[${DARKGRAY}\])\[${NOCOLOR}\]\n"
	else
		PS1=""
	fi

	# Date
	PS1+="\[${DARKGRAY}\](\[${CYAN}\]\$(date +%a) $(date +%b-'%-d')" # Date
	PS1+="${BLUE} $(date +'%-I':%M:%S%P)\[${DARKGRAY}\])-" # Time

	# CPU
	PS1+="(\[${MAGENTA}\]CPU $(cpu)%"

	# Jobs
	PS1+="\[${DARKGRAY}\]:\[${MAGENTA}\]\j"

	# Network Connections (for a server - comment out for non-server)
	#PS1+="\[${DARKGRAY}\]:\[${MAGENTA}\]Net $(awk 'END {print NR}' /proc/net/tcp)"

	PS1+="\[${DARKGRAY}\])-"

	# User and server
	local SSH_IP=`echo $SSH_CLIENT | awk '{ print $1 }'`
	local SSH2_IP=`echo $SSH2_CLIENT | awk '{ print $1 }'`
	if [ $SSH2_IP ] || [ $SSH_IP ] ; then
		PS1+="(\[${RED}\]\u@\h"
	else
		PS1+="(\[${RED}\]\u"
	fi

	local GIT_BRANCH=$(parse_git_branch)
    if [ -n "$GIT_BRANCH" ]; then
        PS1+="\[${DARKGRAY}\]:\[${LIGHTCYAN}\]$GIT_BRANCH"
    fi

	# Current directory
	PS1+="\[${DARKGRAY}\]:\[${BROWN}\]\W\[${DARKGRAY}\])-"

	# Total size of files in current directory
	PS1+="(\[${GREEN}\]$(/bin/ls -lah | /bin/grep -m 1 total | /bin/sed 's/total //')\[${DARKGRAY}\]:"

	# Number of files
	PS1+="\[${GREEN}\]\$(/bin/ls -A -1 | /usr/bin/wc -l)\[${DARKGRAY}\])"

	# Skip to the next line
	PS1+="\n"

	if [[ $EUID -ne 0 ]]; then
		PS1+="\[${GREEN}\]>\[${NOCOLOR}\] " # Normal user
	else
		PS1+="\[${RED}\]>\[${NOCOLOR}\] " # Root user
	fi

	# PS2 is used to continue a command using the \ character
	PS2="\[${DARKGRAY}\]>\[${NOCOLOR}\] "

	# PS3 is used to enter a number choice in a script
	PS3='Please enter a number from above list: '

	# PS4 is used for tracing a script in debug mode
	PS4='\[${DARKGRAY}\]+\[${NOCOLOR}\] '
}
PROMPT_COMMAND='__setprompt'
