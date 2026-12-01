# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# insert timestamp to each line in history.
export HISTTIMEFORMAT="%Y/%m/%d %H:%M:%S "

# share multiple terminal bash historys
PROMPT_COMMAND="${PROMPT_COMMAND} history -a; history -c; history -r;"

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias dir='dir --color=auto'
    alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# user define
if [[ -t 0 ]]; then
  stty stop undef
  stty start undef
fi
# EOF is alerted 3 times.
export IGNOREEOF=3

export EDITOR=vi
#export PAGER=view
#fbterm -- uim-fep

### when it init, run tmux.
SESSION_NAME=main

#:() {
if [[ -z "$TMUX" && -z "$STY" ]] && type tmux >/dev/null 2>&1; then
  option=""
  if tmux has-session -t ${SESSION_NAME}; then
    option="attach -t ${SESSION_NAME}"
  else
    option="new -s ${SESSION_NAME}"
  fi  
  tmux $option && exit
fi
#}

### handmade command
export SELECTED_MAX=0

function select-file () {
	MAX=$(ls -1 | wc -l)
	ls -1FL --color=never | nl
	read -p "select file(1-$MAX): " i
	if (( i < 1 || $MAX < i )); then
		echo "specified invalid number"
		return
	fi
	SELECTED_MAX=$(( SELECTED_MAX + 1 ))
	export SELECTED_FILE${SELECTED_MAX}=$(ls -1 --color=never | sed -n "${i}p")
	# get it in full path
	if [ $# = 1 ] && [ $1 = '-f' ];then
		export SELECTED_FILE${SELECTED_MAX}=$(eval echo $PWD/'$'SELECTED_FILE${SELECTED_MAX})
	fi
}

function list-select () {
	for i in $(seq $SELECTED_MAX);do
		eval echo $i: '$'SELECTED_FILE${i}
		# double expansion needs to single quotations for $
	done
}

# preview command for fzv
function preview() {
	filepath="${1%[*/=>@|]}"
	if [ -d "$filepath" ]; then
		ls -a --file-type --color=always -1 "$filepath"
	elif file "$filepath" | grep -q 'text'; then
		less "$filepath"
	else
		printf "[30;47m%s[0m\n" "$(file "$filepath")"
	fi
}
# export for using in fzv
export -f preview

# fuzzy file finder
function fzv() {
	if ! which fzf > /dev/null; then
		echo 'command fzf not found'
		return
	fi
	local next
	if [ -z "$1" ]; then
		next="$(pwd)"
		lsoption='-A'
	elif [ -d "$1" ]; then
		next="$1"
		lsoption='-A'
		cd "$next"
	elif [ '-m' == "${1}" ]; then
		# mouse mode
		next="$(pwd)"
		lsoption='-a'
	else
		echo 'specified argment was not directory path'
		return
	fi
	while :; do
		next=$( ls "${lsoption}" --file-type --color=always |
				fzf --ansi --reverse --header="$(realpath "$next")" --header-first --prompt "  > " --preview 'preview {}' --preview-window=right:60% \
					--bind "ctrl-k:become(echo ..)" --bind "ctrl-j:accept" --bind "ctrl-s:jump-accept" --bind "ctrl-f:page-down" --bind "ctrl-b:page-up" |
				sed -E 's#[*=>@|]$##')
		if [ -z "$next" ]; then
			return
		elif [ "$next" == './' ] || [ ! -d "$next" ]; then
			break
		fi
		cd "$next"
	done
	FZV=$(realpath "$next")
	#echo "$FZV" | xsel -i -b
	if file "$FZV" | grep -q 'text'; then
		vim "$FZV"
	else
		xdg-open "$FZV"
		if [ $? -ne 0 ]; then
			echo "Could not open $(file "$FZV")"
		fi
	fi
}
bind -x '"\C-x\C-x": fzv'

# fuzzy history execute
function fzhistory() {
	command=$(history | fzf --tac | tr -s ' ' | cut -d ' ' -f 5-)
	echo "> $command"
	$command
}

# fuzzy process killer
function fzpkill() {
	# extract column number of PID
	columnPid=$(ps $1 | head -n 1 | tr -s ' ' '\n' |
				for i in $(seq 20); do
					read header
					[ "PID" == "$header" ] && echo $i && break
				done)
	ps $1 | fzf -m --reverse | tr -s ' ' | cut -d ' ' -f $columnPid | xargs kill
}
 
bind '"\C-xs":"select-file
"'
bind '"\C-xf":"select-file -f
"'
bind '"\C-xl":"list-select
"'
# Following an assignment to bind-x to use prompting cause hang up. Don't use.
#bind -x '"\C-xS":"select-file"'

# instant path edit
bind '"\C-x/":"\C-x\C-r\C-r/"'
bind '"\C-x&":"\C-a\C-s&\C-k"'
#bind '"\C-x&":"\C-x\C-r\C-r&"'
#bind '"\C-x\C-v": vi-editing-mode'
#bind '"\C-x\C-m": emacs-editing-mode'

# brackeing
bind '"\C-x\x27":"\x27\eb\x27\ef"'	# \x27='(single quote)
bind '"\C-x$\x27":"\x27\eb$\x27\ef"'	# \x27='(single quote)
bind '"\C-x\"":"\"\eb\"\ef"'
bind '"\C-x$\"":"\"\eb$\"\ef"'
bind '"\C-x}":"}\eb{\ef"'
bind '"\C-x$}":"}\eb${\ef"'
bind '"\C-x)":")\eb(\ef"'
bind '"\C-x$)":")\eb$(\ef"'
bind '"\C-x]":" ]\eb[ \ef"'  # spaces need for squaring bracket a condition expression.
bind '"\C-x]]":" ]]\eb[[ \ef"'  # spaces need for squaring bracket a condition expression.

# call pager/editor
bind '"\C-xp":" | less -R
"'
bind '"\C-xv":" +%p +q!"'

bind -x '"\ej":ls -ACF'
#bind -x '"\e[B":ls -ACF'
bind -x '"\ed":date "+%Y/%m/%d"'
bind -x '"\et":date "+%H:%M:%S"'

#PS1='${debian_chroot:+($debian_chroot)}\[\e[30;47m\]\u\[\e[37;45m\]@\h\[\e[37;44m\]:\w\[\e[0m\] '
case $HOSTNAME in
	[aAnN]* ) bgHost=40  ;;
	[bBoO]* ) bgHost=41  ;;
	[cCpP]* ) bgHost=42  ;;
	[dDqQ]* ) bgHost=43  ;;
	[eErR]* ) bgHost=44  ;;
	[fFsS]* ) bgHost=45  ;;
	[gGtT]* ) bgHost=46  ;;
	[hHuU]* ) bgHost=100 ;;
	[iIvV]* ) bgHost=101 ;;
	[jJwW]* ) bgHost=102 ;;
	[kKxX]* ) bgHost=104 ;;
	[lLyY]* ) bgHost=105 ;;
	[mMzZ]* ) bgHost=106 ;;
	*		) bgHost=    ;;
esac
PS1="${debian_chroot:+($debian_chroot)}\[\e[30;47m\]\u\[\e[37;${bgHost}m\]@\h\[\e[37;44m\]:\w\[\e[0m\] "
PS2=$(echo $PS1 | sed -e "s/\${*}//g" | sed -e "s/\\e.+m//g")\>

# script for network
## get ip version 6 full address
function ipv6full {
	sed 's/::/:x:/' | tr ':' ' ' | awk '{for(i=1;i<=NF;i++){print 8-NF,$i}}' | awk '/x/{for(i=0;i<=$1;i++){print 0}}!/x/{print $2}' | sed 's/^/000/' | sed 's/^0*\(....\)/\1/' | xargs | tr ' ' ':'
}

## get global ip address beyond NAT
mygip () {
	resolvers=(resolver1.opendns.com resolver2.opendns.com resolver3.opendns.com resolver4.opendns.com)
	result=""
	for resolver in "${resolvers}"; do
		result=$(dig +short myip.opendns.com @"${resolver}")
		if [ -n "$result" ]; then
			echo "$result"
			return
		fi
	done
	echo "cannot find resolver."
	return 1
}

# convenient for scripting
## log setting
#exec 2> "/var/log/mdpreview/$(basename $0).$(date +%Y%m%d_%H%M%S).$$"

# user define alias
if which xmllint > /dev/null; then
	alias xpath="xmllint --html --xpath 2>/dev/null"
fi

# record shell manipulating
function record () {
	recordPath=~/script/record.$(date +"%Y%m%d_%H%M%S").log 
	temp=$(mktemp -p ~)
	tail -F $temp | awk '{ print strftime("%Y/%m/%d %H:%M:%S") " " $0 } {fflush() }' >> ${recordPath}&
	recordPid=$!
	echo $recordPid
	script -fq $temp
	kill $recordPid
	rm $temp
}

# display terminal colors
function listColors () {
	echo "FG\BG  40  41  42  43  44  45  46  47 100 101 102 103 104 105 106 107"
	for i in $(seq 0 7); do 
		echo -n "   3${i}"
		for j in $(seq 0 7); do
			echo -e -n "\e[3${i};4${j}m ###\e[0m"
		done
		for j in $(seq 0 7); do
			echo -e -n "\e[3${i};10${j}m ###\e[0m"
		done
		echo
	done
	for i in $(seq 0 7); do 
		echo -n "   9${i}"
		for j in $(seq 0 7); do
			echo -e -n "\e[9${i};4${j}m ###\e[0m"
		done
		for j in $(seq 0 7); do
			echo -e -n "\e[9${i};10${j}m ###\e[0m"
		done
		echo
	done
}

# colorize string
function colorize() {
	ESC=$(printf '\033')
	sed "s/^/${ESC}[${1}m/" | sed "s/$/${ESC}[m/"
}

# colorize command output
function color {
	#       error: red           normal: green
	$@ 2> >(colorize "91;107") | colorize "92"
}

# extract log data between datetimes
function interDatetime (){
	# 時刻を含むログデータファイル $1
	inputFile=$1
	# ファイルの各行の時刻テキストを抽出するsedコマンド $2
	# 処理結果は、dateコマンドに入力可能であるもの。
	sedCommand=$2
	# 開始日時 $3
	startTime=$(date -d "$3" +%s) 
	[ $? -ne 0 ] && return 3
	# 終了日時 $4
	endTime=$(date -d "$4" +%s) 
	[ $? -ne 0 ] && return 4
	cat $inputFile |
	sed -E "$sedCommand" | date -f- +%s | paste - $inputFile  |
	while read timeId others; do 
		if [ $startTime -le $timeId -a $timeId -le $endTime ]; then
			echo $others
		fi
	done
}

# CLIでvimコマンドを利用するための関数
function vipe (){
  COMMAND=$(echo "$@")
  # コロン':'でESC入力を代替する場合はコメントを外す。^[はCtrl+vしてESC押して入力
  # COMMAND=$(echo "$*" |sed -e 's/:/^[/g')
  vim - -es +":norm gg" +":norm $COMMAND" +:%p +:q! |sed '1d'
}

# 短縮URLを元のURLに展開する関数
function urlunzip (){
	if command -v curl > /dev/null; then
		curl -s -i $1 -L | awk -F': ' '/location:/{print $2}' | tail -n 1
	elif command -v wget > /dev/null; then
		wget -q -S $1 -O /dev/null |& awk -F ': ' '/Location/{print $2}' | tail -n 1
	else
		echo 'curl and wget are not installed in this system.' 2> /dev/stderr
	fi
}

# スクリプト実行時に行数表示
function verboseScript (){
	# initialize
	local options arg
	options=''
	arg=''

	# parse options and arg
	while [ $# -gt 0 ]; do
		if echo "$1" | grep -qP '^-'; then
			# collect options
			options="$options $1"
		else
			# set argment
			[ -n "$arg" ] && echo '[01;31mThis function use only one argment.[0m' >&2 2>/dev/null && return 1
			arg="$1"
		fi
		shift
	done

	# validation that file exist and isn't empty
	[ -e "$arg" ] || { echo '[01;31mSpecified file does not exist.[0m' >&2 2>/dev/null && return 2; }
	[ $(wc -l "$arg" | cut -d ' ' -f 1) -gt 0 ] || { echo '[01;31mSpecified file is empty.[0m' >&2 2>/dev/null && return 3; }

	# check #! (sheban)
	if head -n 1 "$arg" | grep -qE '^#!'; then
		bodyStartLine=2
	else
		bodyStartLine=1
	fi

	# execute script in debug mode
	cat "$arg" | sed -E "${bodyStartLine}itrap ""'"'echo "$((LINENO-1)):\$ $BASH_COMMAND"'"'"' DEBUG' | bash $options
}

# 漢数字変換
function kansuuji (){
	synopsis='SYNOPSIS:\n
	kansuuji NaturalNumber\n
	echo NaturalNumber | kansuuji'
	if [ $# -gt 1 ]; then
		echo -e $synopsis
		return 1
	elif [ $# -eq 1 ]; then
		arg=$1
	elif [ $# -eq 0 ]; then
		if [ ! -p /dev/stdin ]; then
			echo -e $synopsis
			return 2
		fi
		arg=$(cat /dev/stdin)
	fi
	# validate argment
	if ! echo ${arg} | grep -qP '^0$|^[1-9]\d*$' ;then
		echo 'argment must be a NaturalNumber'
		return 3
	fi
	if [ $arg -eq 0 ];then
		echo '零'
		return 0
	fi
	# transform number to kansuuji
	echo "$arg" |
	sed 'y/0123456789/〇一二三四五六七八九/' |
	grep --color=none -o . |
	tac |
	paste - <(echo {十,百,千,万,十,百,千,億,十,百,千} | fmt -1 | cat <(echo) -) |
	grep -vE ^$'\t' |
	tac |
	sed -zE 's/(\t|\n)//g'|
	perl -lpe 's/一(?!($|万|億))//g;s/〇(千|百|十)//g;s/〇//g;s/(?<=億)万//g'
}

# regular expression list (PCRE)
REGEX_IPV4='(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)'
REGEX_IPV6='(([0-9a-fA-F]{1,4}:){7,7}[0-9a-fA-F]{1,4}|([0-9a-fA-F]{1,4}:){1,7}:|([0-9a-fA-F]{1,4}:){1,6}:[0-9a-fA-F]{1,4}|([0-9a-fA-F]{1,4}:){1,5}(:[0-9a-fA-F]{1,4}){1,2}|([0-9a-fA-F]{1,4}:){1,4}(:[0-9a-fA-F]{1,4}){1,3}|([0-9a-fA-F]{1,4}:){1,3}(:[0-9a-fA-F]{1,4}){1,4}|([0-9a-fA-F]{1,4}:){1,2}(:[0-9a-fA-F]{1,4}){1,5}|[0-9a-fA-F]{1,4}:((:[0-9a-fA-F]{1,4}){1,6})|:((:[0-9a-fA-F]{1,4}){1,7}|:)|fe80:(:[0-9a-fA-F]{0,4}){0,4}%[0-9a-zA-Z]{1,}|::(ffff(:0{1,4}){0,1}:){0,1}((25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])\.){3,3}(25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])|([0-9a-fA-F]{1,4}:){1,4}:((25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])\.){3,3}(25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9]))'
REGEX_URL='((https?|ftp|file):\/\/)?([\da-z-]+\.)+([a-z]{2,6})([\/\w \.-]*)*\/?'
REGEX_TIME='([01]?[0-9]|2[0-3]):[0-5][0-9]'
REGEX_DATE='([0-9][0-9][0-9][0-9])([ /\-])(0?[1-9]|1[012])\2(0?[1-9]|[12][0-9]|3[01])'
REGEX_DATETIME='([0-9][0-9][0-9][0-9])([ /\-])(0?[1-9]|1[012])\2(0?[1-9]|[12][0-9]|3[01])([ -])([0-1]?[0-9]|2[0-3]):[0-5]?[0-9]:[0-5]?[0-9]'


# 同じコマンドを繰り返すメタコマンド
function rep () {
	if [ $# -lt 2 ]; then
		cat <<EOF
rep <repeat_times> <command...>
EOF
		return 1
	fi
	repeatTimes=$1
	shift 1
	command="$*"
	i=0
	while [ $i -lt $repeatTimes ]; do
		$command
		if [ $? -ne 0 ]; then
			return 1
		fi
		i=$(( i + 1 ))
	done
}

# 使用していないファイルディスクリプタの取得
function getUnusedFd () {
	comm --nocheck-order -1 -3 <(ls /proc/$$/fd) <(seq 254)  | head -n 1
}

# 多重起動検知コマンド
# EXIT STATUS
# 0 多重起動なし
# 1 多重起動あり
function checkMultiExec () {
	local lines line pid2ppids pid2ppid check pid ppid cmd shell

	commandString=${0##*/}

	fd=$(getUnusedFd)
	exec {fd}< <(ps axo pid,ppid,args | grep ${commandString})
	while read -u ${fd} line; do
		if [ -z "$lines" ]; then
			lines="$line"
		else
			lines="$lines"$'\n'"$line"
		fi
		pid2ppid=$(echo $line | awk '{print $1 "->" $2}')
		pid2ppids="$pid2ppids $pid2ppid"
	done

	exec {fd}< <(echo "$lines")
	while read -u ${fd} pid ppid args; do
		args="${args%% *}"
		cmd="${args##*/}"
		for shell in $(awk '/^[^#]/{print $1}' /etc/shells); do
			if [ "$cmd" != "${shell##*/}" ]; then
				continue
			fi
			check="continue_searching_my_parent"
			while [ "$check" = "continue_searching_my_parent" ]; do
				if [ $pid -eq $$ ]; then
					check="found_my_parent"
					break
				else
					check="found_multi_exec"
					for pid2ppid in $pid2ppids; do
						if [ ${pid2ppid%%->*} -eq $pid ]; then
							check="continue_searching_my_parent"
							pid=${pid2ppid##*->}
							break
						fi
					done
				fi
			done
			if [ "$check" != "found_my_parent" ]; then
				return 1
			fi
		done
	done

	return 0
}

# GNU Source Highlightがある場合、defaultで使用
if which source-highlight >/dev/null; then
	export LESSOPEN='| /usr/share/source-highlight/src-hilite-lesspipe.sh %s'
	export LESS=' -X -R '
fi

# 簡易統計分析
function statistics () {
	if ! awk --version | head -n 1 | grep -q -i 'GNU'; then
		echo 'use GNU Awk' >/dev/stderr
		exit 1
	fi
	awk 'NR==1{
			min=$1
			max=$1
		} {
			if(max<$1) max=$1
			if(min>$1) min=$1
			sum+=$1
			data[NR]=$1
			frequency[$1]++
		}END{
			# 最大値
			print "max", max
			# 最小値
			print "min", min
			# 総和
			print "sum", sum
			# 平均値
			average=sum/NR
			print "average", average
			# 中央値
			asort(data)
			if(NR%2==0){
				print "median", (data[NR/2] + data[(NR/2)+1])/2
			}else{
				print "median", data[(NR+1)/2]
			}
			# 最頻値 
			asort(frequency, keys)
			maxFrequency=keys[length(keys)]
			first=1
			for(i in frequency){
				if(maxFrequency==frequency[i]){
					if(first){
						mode=i
						first=0
						continue
					}
					mode=mode","i
				}
			}
			print "mode",mode
			print "max frequency",maxFrequency
			# 分散
			for(i in data) s+=(data[i]-average)^2
			print "variance", s/(NR-1)
			# 標準偏差
			print "standard deviation", sqrt(s/(NR-1))
		}'
}

function ipv4address2int () {
	if ! echo $1 | grep -qP "$REGEX_IPV4"; then
		echo 'specify ip version 4 address'
		return 1
	fi
	echo $1 | tr . ' ' | (
		read x3 x2 x1 x0
		echo "$x3*256^3 + $x2*256^2 + $x1*256^1 + $x0*256^0" | bc
	)
}

function int2ipv4address () {
	if ! echo $1 | grep -qP "\d+"; then
		echo 'specify integer number'
		return 1
	fi
	temp=$1
	x3=$(echo "$temp/256^3" | bc)
	temp=$(echo "$temp%256^3" | bc)
	x2=$(echo "$temp/256^2" | bc)
	temp=$(echo "$temp%256^2" | bc)
	x1=$(echo "$temp/256^1" | bc)
	temp=$(echo "$temp%256^1" | bc)
	x0=$(echo "$temp/256^0" | bc)
	echo "$x3.$x2.$x1.$x0"
}

function gcd () {
	local d
	d="$(git rev-parse --show-toplevel 2>/dev/null)"
	if [ -d "$d" ]; then
		cd "$d"
	fi
}

# fzfでお気に入りコマンドを選択し、コマンドラインのカーソル位置に挿入する関数
function fzfavorite() {
	local selectedCommand="$(cat ~/myenv/favorites | 
							 fzf --reverse --bind "ctrl-s:jump-accept" --bind "ctrl-f:page-down" --bind "ctrl-b:page-up")"
	
	# 選択されていない場合、終了
	[ -z "$selectedCommand" ] && return

	# 現在のコマンドライン文字列に結合して挿入
	READLINE_LINE="${READLINE_LINE:0:$READLINE_POINT}${selectedCommand}${READLINE_LINE:$READLINE_POINT}"
	READLINE_POINT=$((READLINE_POINT + ${#selectedCommand}))
}
bind -x '"\C-x\C-f": fzfavorite'

function findPath() {
	local promptString="$(echo -e "${PS1@P}" | tr -cd $'[:print:]\x1b')"
	local inputString="${READLINE_LINE:0:READLINE_POINT}"
	#echo "i=${inputString} $(echo -n "$inputString" | xxd )"
	#local inputDisplayString="$(echo $inputString | sed -E 's/^(.* )[^ ]*$/\1/')"
	local inputDisplayString="$(echo -n "$inputString" | grep -oP '^.* ')"
	if [ -z "$inputDisplayString" ]; then
		local inputQueryString="$(echo -n "$inputString" | grep -oP '^[^ ]*')"
	else
		local inputQueryString="$(echo -n "$inputString" | grep -oP '(?<= )[^ ]*$')"
	fi
	#echo "d=${inputDisplayString} q=${inputQueryString} $(echo -n "$inputQueryString" | xxd )"
	local selected="$(find . -print0 | fzf +m --read0 --print0 --height 40% --layout=reverse --prompt "$(echo -e "${promptString}${inputDisplayString}")" --query="${inputQueryString}" | strings)"

	# 選択されていない場合、終了
	[ -z "$selected" ] && return

	# 現在のコマンドライン文字列に結合して挿入
	READLINE_LINE="${READLINE_LINE:0:$READLINE_POINT - ${#inputQueryString}}${selected}"
	READLINE_POINT=$((READLINE_POINT - ${#inputQueryString} + ${#selected}))
}
bind -x '"\C-x\C-p": findPath'

function relpath() {
	local target="$1"
	if [ ${#*} -eq 2 ]; then
		local start="$2"
	else
		local start="$(pwd -L)"
	fi

	relativeRank=$(diff <(realpath -s "${target}" | tr / '\n' | grep -v '^$') <(realpath -s "${start}" | tr / '\n' | grep -v '^$') | \
					grep '^>' | wc -l)
	startRank=$(realpath -s "${start}" | tr / '\n' | grep -v '^$' | wc -l)
	targetRank=$(realpath -s "${target}" | tr / '\n' | grep -v '^$' | wc -l)
	commonRank=$(( startRank - relativeRank ))
	targetDiffRank=$(( targetRank - commonRank ))
	local resultPath=''
	for ((i=0; i<$relativeRank; i++)); do
		resultPath="../$resultPath"
	done
	resultPath="${resultPath%/}"
	while read d; do
		resultPath="$resultPath/${d}"
	done < <(realpath -s "${target}" | tr / '\n' | grep -v '^$' | tail -${targetDiffRank})
	echo "$resultPath"
	return 0
}

function sw() {
	workPath="$(realpath ~/task/#work)"
	relativePath="$(relpath . "$workPath")"
	pushd "${workPath}" || return 1
	ln -s "$relativePath" -t .
	popd || return 1
}
