"---------------------------------------------------------------------------
"plugin設定
" vimの機能を有効化する
set nocompatible
" ファイル形式別pluginを有効化する
" pythonファイルを編集時にタブが自動でexpandされるため、使用しない
"filetype plugin on

"---------------------------------------------------------------------------
"表示
" カラーテーマ
colorscheme elflord
" 現在行数の表示
set number
" 相対行数の表示
set relativenumber
" 行番号の色
highlight LineNr ctermfg=darkyellow
" コマンドラインの画面の行数
set cmdheight=1
" 保存されていないファイルがあるときでも別のファイルを開けるようにする
set hidden
" シンタックスハイライト
syntax on
" vimの行番号・相対行番号の表示関連
let s:numberDisplayMode=v:true
" vimの行番号・相対行番号を表示
function! Number()
	set number
	set relativenumber
	let s:numberDisplayMode=v:true
endfunction
" vimの行番号・相対行番号を非表示
function! NoNumber()
	set nonumber
	set norelativenumber
	let s:numberDisplayMode=v:false
endfunction
" ターミナルマルチプレクサでのコピー用
" vimの行番号・相対行番号の表示・非表示切替え
" タブの表示
set list listchars=tab:►\ ,eol:↲
" tab文字,EOL文字の表示・非表示切替え
function! ToggleNumberDisplayMode()
	if s:numberDisplayMode
		:call NoNumber()
		:set list listchars=tab:\ \ 
	else
		:call Number()
		:set list listchars=tab:\|\ ,eol:↲
	endif
endfunction
nnoremap <C-n> :call ToggleNumberDisplayMode()<CR>
" カーソル
"  カーソルラインの表示
set cursorline
"  カーソル形状の設定
"   挿入モード時に非点滅の縦棒タイプのカーソル
let &t_SI .= "\e[6 q"
"   ノーマルモード時に非点滅のブロックタイプのカーソル
let &t_EI .= "\e[5 q"
"   置換モード時に非点滅の下線タイプのカーソル
let &t_SR .= "\e[4 q"

"---------------------------------------------------------------------------
"検索
" 検索ワードの最初の文字を入力した時点で検索を開始する
set incsearch
" 大文字と小文字を区別しない
set ignorecase
" 検索ワードに大文字が入ると、ignorecaseを無効とする
set smartcase

"---------------------------------------------------------------------------
"タブ・インデント
" タブを表示するときの幅
set tabstop=4
" タブを挿入するときの幅
set shiftwidth=4
" タブをタブとして扱う(スペースに展開しない)
set noexpandtab
" 
set softtabstop=0
" ファイル種類ごとの個別設定
augroup fileTypeIndent
  autocmd!
  autocmd BufNewFile,BufRead *.py setlocal autoindent expandtab
augroup END

"---------------------------------------------------------------------------
"viminfoファイルの保存先
if has('linux')
	set viminfo='100,<50,s10,h,rA:,rB:,n~/.viminfo
elseif has('win32')
	"set viminfo='100,<50,s10,h,rA:,rB:,nC:¥¥Program¥ Files¥¥vim74-kaoriya-win32¥¥viminfo
	set viminfo='100,<50,s10,h,rA:,rB:,nD:¥¥
endif

"---------------------------------------------------------------------------
"swap fileの設定
" swapfileの更新設定
" 更新文字数 default=200
set updatecount=200
"set updatecount=0
"　更新頻度ミリ秒 default=4000
set updatetime=4000
" swapfileの生成
set swapfile
"set noswapfile
" 保存先 default :set directory=.c:¥tmp,c:¥temp
" 保存先がデフォルトではファイルの変更を許可しない場合、そのファイルのセキュリ
" ティ設定を変更し、編集可能にする必要がある。
" これはswapfileだけでなく、backupファイル、viminfoファイルにも言える。
" ファイルアドレスに空白が入るときは¥でエスケープする
"set directory=C:¥¥Program¥ Files¥¥vim74-kaoriya-win32
"set directory=G:¥¥Desktop
if has('linux')
	set directory=~/.vim
elseif has('win32')
	set directory=$VIM¥¥vimfiles¥¥swap
endif

"---------------------------------------------------------------------------
"SHELL
" Linuxの場合
if has('linux')
"     bashに設定
	set shell=/bin/bash
" Windowsの場合
elseif has('win32')
	"""コマンドプロンプト用設定
	"set shell=cmd
	"""Powershell用設定
	"set shell=powershell
	"""bash用設定
	set shell=C:¥¥WINDOWS¥¥System32¥¥bash.exe
	"set shelltype=
	"set shellpipe=
	"set shellslash=
	"set shellredir=
	set shellquote=
	set shellxescape=
	set shellxquote=
	set shellcmdflag=-c
	if has('kaoriya')
		set ambiwidth=auto
	endif
endif

"---------------------------------------------------------------------------
"バックアップの設定
set nobackup

"---------------------------------------------------------------------------
set timeoutlen=1000
set ttimeoutlen=0
"キーバインド
"  zxcv配列の代替キー インクリメント、デクリメントのショートカット
nnoremap <A-a> <C-a>
nnoremap <A-s> <C-s>
nnoremap <A-z> <C-z>
nnoremap <A-x> <C-x>
nnoremap <A-c> <C-c>
nnoremap <A-v> <C-v>

"  bashキーバインドの再現
inoremap <C-h> <BS>
inoremap <C-k> <C-o>d$
"inoremap <C-u> <C-o>d0
"inoremap <C-s> <ESC>/
" the following conflict with C-r register paste command.
"inoremap <C-r> <ESC>? 
inoremap <C-d> <DEL>
inoremap <C-f> <Right>
inoremap <C-b> <Left>
" Cancel for code completion.
"inoremap <C-n> <Down>
"inoremap <C-p> <Up>
inoremap <C-y> <C-o>p
inoremap <C-i> <Tab>
inoremap <C-a> <Home>
inoremap <C-e> <End>
" CUIの性質として、Shift + Enterが検出できないようである。
"inoremap <S-Enter> <Enter><Up>

cnoremap <C-h> <BS>
cnoremap <C-d> <DEL>
cnoremap <C-a> <Home>
cnoremap <C-e> <End>
cnoremap <C-f> <Right>
cnoremap <C-b> <Left>
cnoremap <C-y> <C-o>p

"Dキーと同様の機能
nnoremap Y y$

"---------------------------------------------------------------------------
"キー設定関連
"  IME設定
set iminsert=0
set imsearch=0
"set imcmdline
"  normalモードの行頭時のhキーと行末時のlキーの折り返しキーバインド
set whichwrap=<,>,~,b,s,h,l
" IME状態管理
if executable('fcitx-remote')
	" IMEの初期状態を保存する
	autocmd BufEnter * :let w:ime_state = system('fcitx-remote')
	autocmd BufReadPost * :let w:ime_state = system('fcitx-remote')
	"autocmd BufNewFile * :let w:ime_state = system('fcitx-remote')
	" Escapeする前にIMEの状態を保存する
	autocmd InsertLeave * silent call IMEStatusPreserve()
	function! IMEStatusPreserve()
		let w:ime_state = system('fcitx-remote')
		if w:ime_state == 2
			silent !fcitx-remote -c
		endif
	endfunction
	" Insertする際にIMEの状態を復元する
	autocmd InsertEnter * silent call IMEStatusRestore()
	function! IMEStatusRestore()
		if w:ime_state == 2
			silent !fcitx-remote -o
		endif
	endfunction
endif

"  設定更新
nnoremap     <F1> :help 
nnoremap   <S-F1> :tabnew<CR>:help 
nnoremap   <C-F1> :helpgrep 
nnoremap <C-S-F1> :tabnew<CR>:helpgrep 
nnoremap     <F5> :source $VIM/gvimrc<CR>
nnoremap <C-S-F5> :tabnew D:¥¥myData¥¥Documents¥¥tools¥¥vim74-kaoriya-win64¥¥gvimrc<CR>

"  マクロのshortcut
nnoremap <C-@> @@

"  xやsではregisterにyankしない
nnoremap x "_x
vnoremap x "_x
nnoremap s "_s
vnoremap s "_s

"  検索中の単語をハイライトする
set hlsearch

"  カーソル下の単語をハイライトする
nnoremap <silent>  <C-h> "+yiw:let @/ = '¥<' . @+ . '¥>'<CR>:set hlsearch<CR>
nnoremap <silent> g<C-h> "+yiW:let @/ =        @+       <CR>:set hlsearch<CR>

"  空行の挿入
nnoremap   <S-CR> mto<ESC>`t
nnoremap <C-S-CR> mtO<ESC>`t

"  行を移動
nnoremap <S-C-k> ddkP
nnoremap <S-C-j> ddp

"  複数行を移動
vnoremap <S-C-k> "txk"tP`[V`]
vnoremap <S-C-j> "tx"tp`[V`]

"  ハイライト解除
"nnoremap <ESC><ESC> <ESC>:noh<CR>:redir END<CR>
"nnoremap <silent> <ESC><ESC> :nohlsearch<CR><C-l>
nnoremap <silent> <Leader><Leader> :nohlsearch<CR><C-l>

" vimライクなキーバインド
"nunmap <C-f>

" tabのshortcut
nnoremap <C-Tab> gt
nnoremap <C-S-Tab> gT
nnoremap <A-t>m :tabs<CR>
nnoremap <A-t><C-m> :tabs<CR>
nnoremap <A-t>j ;tabnext<CR>
nnoremap <A-t><C-j> ;tabnext<CR>
nnoremap <A-t>k ;tabprevious<CR>
nnoremap <A-t><C-k> ;tabprevious<CR>
nnoremap <A-t>gg ;tabfirst<CR>
nnoremap <A-t><C-g><C-g> ;tabfirst<CR>
nnoremap <A-t>G ;tablast<CR>
nnoremap <A-t><C-G> ;tablast<CR>
nnoremap <A-t>c ;tabclose<CR>
nnoremap <A-t><C-c> ;tabclose<CR>
nnoremap <A-t>o ;tabonly<CR>
nnoremap <A-t><C-o> ;tabonly<CR>
nnoremap <A-t>d ;tabdo
nnoremap <A-t><C-d> ;tabdo

" bufferのshortcut
nnoremap <A-b>m :ls<CR>
nnoremap <A-b><C-m> :ls<CR>
nnoremap <A-b>j :bnext<CR>
nnoremap <A-b><C-j> :bnext<CR>
nnoremap <A-b>k :bprevious<CR>
nnoremap <A-b><C-k> :bprevious<CR>
nnoremap <A-b>gg :bfirst<CR>
nnoremap <A-b><C-g><C-g> :bfirst<CR>
nnoremap <A-b>G :blast<CR>
nnoremap <A-b><C-G> :blast<CR>
nnoremap <A-b>c :bdelete 
nnoremap <A-b><C-c> :bdelete 
nnoremap <A-b>o :buffer 
nnoremap <A-b><C-o> :buffer 
nnoremap <A-b>d :bufdo
nnoremap <A-b><C-d> :bufdo

" quickfixのshortcut
nnoremap <A-q>m :cwindow<CR>
nnoremap <A-q><C-m> :cwindow<CR>
nnoremap <A-q>j :cnext<CR>
nnoremap <A-q><C-j> :cnext<CR>
nnoremap <A-q>k :cprevious<CR>
nnoremap <A-q><C-k> :cprevious<CR>
nnoremap <A-q>gg :cfirst<CR>
nnoremap <A-q><C-g><C-g> :cfirst<CR>
nnoremap <A-q>G :clast<CR>
nnoremap <A-q><C-G> :clast<CR>
nnoremap <A-q>h :colder<CR>
nnoremap <A-q><C-h> :colder<CR>
nnoremap <A-q>l :cnewer<CR>
nnoremap <A-q><C-l> :cnewer<CR>
nnoremap <A-q>Tab :cnfile<CR>
nnoremap <A-q><C-Tab> :cnfile<CR>
nnoremap <A-q><S-Tab> :cpfile<CR>
nnoremap <A-q><S-C-Tab> :cpfile<CR>
nnoremap <A-q>e :cexpr 
nnoremap <A-q><C-e> :cexpr 
nnoremap <A-q>d :cdo
nnoremap <A-q><C-d> :cdo
nnoremap <A-q>f :cdo
nnoremap <A-q><C-f> :cdo

" locationのshortcut
nnoremap <A-l>m :lwindow<CR>
nnoremap <A-l><C-m> :lwindow<CR>
nnoremap <A-l>j :lnext<CR>
nnoremap <A-l><C-j> :lnext<CR>
nnoremap <A-l>k :lprevious<CR>
nnoremap <A-l><C-k> :lprevious<CR>
nnoremap <A-l>gg :lfirst<CR>
nnoremap <A-l><C-g><C-g> :lfirst<CR>
nnoremap <A-l>G :llast<CR>
nnoremap <A-l><C-G> :llast<CR>
nnoremap <A-l>Tab :lnfile<CR>
nnoremap <A-l><C-Tab> :lnfile<CR>
nnoremap <A-l><S-Tab> :lpfile<CR>
nnoremap <A-l><S-C-Tab> :lpfile<CR>
nnoremap <A-l>e :lexpr 
nnoremap <A-l><C-e> :lexpr 
nnoremap <A-l>d :ldo
nnoremap <A-l><C-d> :ldo
nnoremap <A-l>f :ldo
nnoremap <A-l><C-f> :ldo

"---------------------------------------------------------------------------
"動作設定
" 開いたファイルが、無名か空の場合、挿入モードで開始
if expand("%") == ''
	startinsert
endif
autocmd BufReadPost * if line('$') == 1 && getline(1) == '' | startinsert | endif

" 保存する際、末尾にEOLを自動で加えない
"set noeol
"set nofixeol
" 仕様上、crontabを保存する際に、末尾にEOLが必要のため、設定を除外する
"if expand('%:t') != 'crontab'
"	autocmd BufRead * setlocal binary
"	autocmd BufRead * setlocal noeol
"endif

" youtube動画URLリスト化
function! ListiseURLsFromYoutube()
    %s#https#\r&#g
    v/https/d
    v/ytimg/d
    %s#^https://i.ytimg.com/vi/##
    %s#/hqdefault.*$##
    %s#^#https://www.youtube.com/watch?v=#
endfunction

" tver動画URLリスト化
function! ListiseURLsFromTVer()
    v/\/episodes\//d
    %s#^.*<a href="\/episodes\/##
    %s#">.*$##
    %s#^#https://tver.jp/episodes/#
endfunction

" Abema動画URLリスト化
function! ListiseURLsFromAbema()
    %s#<a href#\r&#g
    v#com-content-list-ContentListEpisodeItem__link#d
    %s#^<a href="##
    %s#".*$##
    %s#^#https://abema.tv#
endfunction

" Windowsパスでコピーしたfile path一覧の両側にある"記号を削除
function! TruncateQuoationMarks()
	s/\v^"|"$//g
endfunction

" ビジュアルモードで選択している箇所の文字コードを一覧表示
function! DisplayVisualCharCodes()
    " 開始位置と終了位置を取得
    let l:start = getpos("'<")
    let l:end   = getpos("'>")

    if l:start[1] != l:end[1]
        echo "単一行内で範囲選択してください。"
        return
    endif

    " 選択している文字列を取得
    let l:selectedText = getline(l:start[1])[l:start[2] - 1 : l:end[2] - 1]

    " 1文字ごとに処理
    let l:output = []
    for l:char in split(l:selectedText, '\zs')
        " 文字コードを取得(ASCII/Unicode code point)
        let l:charVal = char2nr(l:char)
        call add(l:output, printf("<%s> %3d,  16進数 %x,  8進数 %03o", l:char, l:charVal, l:charVal, l:charVal))
    endfor

    " 改行コードを取得
    let l:format = &fileformat
    if l:format == 'unix'
        let l:returnCode = "\n"
    elseif l:format == 'dos'
        let l:returnCode = "\r\n"
    elseif l:format == 'mac'
        let l:returnCode = "\r"
    else
        echo "不明なファイルフォーマットです: " . l:format
        let l:returnCode = "\n"
    endif

    " 要素を改行コードを介して接続し、コマンドラインに結果を表示
    echo join(l:output,l:returnCode)
endfunction

" マッピングの例: ビジュアルモードで <Leader>c を押すと実行されます
" (Leaderキーは通常 \)
vmap <Leader>a :<C-u>call DisplayVisualCharCodes()<CR>

" 単語を文字で囲む
nnoremap <Leader>s" ciw""<Esc>P
nnoremap <Leader>s' ciw''<Esc>P
nnoremap <Leader>s` ciw``<Esc>P
nnoremap <Leader>s( ciw()<Esc>P
nnoremap <Leader>s{ ciw{}<Esc>P
nnoremap <Leader>s[ ciw[]<Esc>P
nnoremap <Leader>s< ciw<><Esc>P
