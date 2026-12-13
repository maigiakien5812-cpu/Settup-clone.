#!/data/data/com.termux/files/usr/bin/bash
# setuptest.sh: bản thử, chạy y như setup.sh nhưng lấy key khác: dùng lại key còn hạn (máy/GitHub), không thì đọc key ngầm qua cổng gỡ lỗi của Chrome. Không thay setup.sh.
GH_USER="maigiakien5812-cpu"
GH_REPO="Settup-clone."
GH_TAG="apk"
TARGET_SW=750
BASE_URL="https://github.com/${GH_USER}/${GH_REPO}/releases/download/${GH_TAG}"
WORK="/sdcard/Download/clone_apks"
LOG="$WORK/setup.log"
BANANA_KEY="ef4d29d899ff8d487914fd0f"
CONFIG_NAME="config kaitun banana.txt"
TOP=64            # cạnh trên của hàng cửa sổ trên (px). Muốn thấp hơn thì tăng, cao hơn thì giảm

# ===== GIAO DIỆN =====
shopt -s extglob
UI_W=$(tput cols 2>/dev/null); [[ "$UI_W" =~ ^[0-9]+$ ]] || UI_W=48
(( UI_W > 60 )) && UI_W=60; (( UI_W < 34 )) && UI_W=34
RST=$'\033[0m'; BOLD=$'\033[1m'; CL=$'\r\033[K'
C_VIO=$'\033[38;2;167;139;250m'; C_BLU=$'\033[38;2;96;165;250m'; C_CYN=$'\033[38;2;34;211;238m'
GRN=$'\033[38;2;52;211;153m'; YLW=$'\033[38;2;251;191;36m'; RED=$'\033[38;2;251;113;133m'
GRY=$'\033[38;2;148;163;184m'; WHT=$'\033[38;2;226;232;240m'
[[ -t 1 ]] || CL=''
fix_tty() { { stty sane </dev/tty; } 2>/dev/null; }
say()  { fix_tty; printf '%s %s✓%s %s\n' "$CL" "$GRN" "$RST" "$*"; }
warn() { printf '%s %s!%s %s%s%s\n' "$CL" "$YLW" "$RST" "$YLW" "$*" "$RST"; }
err()  { printf '%s %s✗%s %s%s%s\n' "$CL" "$RED" "$RST" "$RED" "$*" "$RST"; }
info() { printf '%s %s›%s %s%s%s\n' "$CL" "$C_CYN" "$RST" "$GRY" "$*" "$RST"; }
okm()  { printf '%s%s%s\n' "$GRN" "${1:-OK}" "$RST"; }
badm() { printf '%s%s%s\n' "$RED" "$1" "$RST"; }
prompt() { printf '%s %s❯%s %s%s%s%s: ' "$CL" "$C_CYN" "$RST" "$BOLD" "$1" "$RST" "${2:+ ${GRY}($2)$RST}"; }
rpt() { local s; (( $2 > 0 )) || return 0; printf -v s '%*s' "$2" ''; printf '%s' "${s// /$1}"; }
SPIN_F=(◐ ◓ ◑ ◒); SPIN_I=0
spin()   { SPIN_I=$(( (SPIN_I + 1) % 4 )); printf '%s %s%s%s %s%s%s' "$CL" "$C_CYN" "${SPIN_F[$SPIN_I]}" "$RST" "$GRY" "$*" "$RST"; }
unspin() { printf '%s' "$CL"; }

grad() {   # grad "chữ" r1 g1 b1 r2 g2 b2  (chữ chuyển màu từ trái sang phải)
  local t="$1" n=${#1} i d=$(( ${#1} > 1 ? ${#1} - 1 : 1 ))
  for ((i=0; i<n; i++)); do
    printf '\033[38;2;%d;%d;%dm%s' $(( $2 + ($5 - $2) * i / d )) $(( $3 + ($6 - $3) * i / d )) $(( $4 + ($7 - $4) * i / d )) "${t:i:1}"
  done
  printf '%s' "$RST"
}

card_top() {
  if [[ -z "$1" ]]; then printf '%s╭%s╮%s\n' "$C_BLU" "$(rpt ─ $((UI_W - 2)))" "$RST"; return; fi
  local t=" $1 "
  printf '%s╭─%s%s%s%s%s%s╮%s\n' "$C_BLU" "$BOLD$WHT" "$t" "$RST" "$C_BLU" "" "$(rpt ─ $((UI_W - 3 - ${#t})))" "$RST"
}
card_row() {
  local p=${1//$'\033'\[*([0-9;])m/} pad
  pad=$(( UI_W - 4 - ${#p} )); (( pad < 0 )) && pad=0
  printf '%s│%s %s%*s %s│%s\n' "$C_BLU" "$RST" "$1" "$pad" '' "$C_BLU" "$RST"
}
card_kv() {   # card_kv "icon" "màu" "nhãn" "giá trị"
  local gap=$(( UI_W - 4 - 2 - ${#3} - ${#4} )); (( gap < 1 )) && gap=1
  card_row "$2$1$RST $3$(printf '%*s' "$gap" '')$BOLD$2$4$RST"
}
card_bot() { printf '%s╰%s╯%s\n' "$C_BLU" "$(rpt ─ $((UI_W - 2)))" "$RST"; }

banner() {
  local a1='█▀▀ █   █▀█ █▄ █ █▀▀' a2='█▄▄ █▄▄ █▄█ █ ▀█ ██▄' b1='█▀▀ █▀▀ ▀█▀ █ █ █▀█' b2='▄▄█ ██▄  █  █▄█ █▀▀'
  echo; card_top ""; card_row ""
  if (( UI_W - 4 >= 42 )); then
    card_center "$(grad "$a1   $b1" 167 139 250 34 211 238)"
    card_center "$(grad "$a2   $b2" 167 139 250 34 211 238)"
  else
    card_center "$(grad "$a1" 167 139 250 96 165 250)"; card_center "$(grad "$a2" 167 139 250 96 165 250)"
    card_center "$(grad "$b1" 96 165 250 34 211 238)"; card_center "$(grad "$b2" 96 165 250 34 211 238)"
  fi
  card_row ""
  card_center "${GRY}Roblox · Delta · ArceusX${RST}"
  card_center "${GRY}Tự lấy key · Xếp 4 góc${RST}"
  card_bot
}

STEP_N=0; STEP_T=1
step() {   # step "Tiêu đề": tiêu đề + thanh tiến trình các bước
  STEP_N=$((STEP_N + 1))
  (( STEP_N > STEP_T )) && STEP_T=$STEP_N
  local w=$((UI_W - 2)) f c="$STEP_N/$STEP_T" t="$1" gap
  f=$(( w * STEP_N / STEP_T )); gap=$(( UI_W - 4 - ${#t} - ${#c} )); (( gap < 1 )) && gap=1
  printf '\n %s▌%s %s%s%s%*s%s%s%s\n' "$C_VIO" "$RST" "$BOLD$WHT" "$t" "$RST" "$gap" '' "$C_CYN" "$c" "$RST"
  printf ' %s%s%s%s%s\n' "$C_VIO" "$(rpt ━ $f)" "$GRY" "$(rpt ─ $((w - f)))" "$RST"
}

card_center() {
  local p=${1//$'\033'\[*([0-9;])m/} inner=$(( UI_W - 4 )) l
  l=$(( (inner - ${#p}) / 2 )); (( l < 0 )) && l=0
  card_row "$(printf '%*s' "$l" '')$1"
}
mini() { printf '\n %s %s%s\n' "$(grad "◆ CLONE SETUP" 167 139 250 34 211 238)" "$GRY" "$1$RST"; }
chip() { printf '\033[48;2;167;139;250m\033[38;2;15;23;42m\033[1m %s %s' "$1" "$RST"; }

msg_row() {   # "Nhãn: giá trị" -> một dòng trong thẻ, màu theo trạng thái
  local lab=${1%%: *} val=${1#*: } c=$GRN ic='●'
  case "$val" in *lỗi*|*thiếu*|*chưa\ lấy*) c=$RED; ic='✗';; *bỏ\ qua*|*chưa*|*thủ\ công*) c=$YLW; ic='○';; esac
  card_kv "$ic" "$c" "$lab" "$val"
}
game_name() {
  local g; for g in "${GAMES[@]}"; do [[ "${g#*|}" == "$1" ]] && { printf '%s' "${g%|*}"; return; }; done
  printf '%s' "$1"
}
summary_card() {
  local ok=${#OK_LIST[@]} c=$GRN gm="${GAME_ID:-}"
  (( ok < TOTAL )) && c=$YLW; (( ok == 0 )) && c=$RED
  echo; card_top "HOÀN TẤT"
  card_kv "●" "$c" "Clone cài thành công" "$ok/$TOTAL"
  msg_row "$QB_MSG"; msg_row "$DELTA_MSG"; msg_row "$LOGIN_DELTA_MSG"
  (( ARCEUS_QT_COUNT + ARCEUS_VNG_COUNT > 0 )) && msg_row "Login ArceusX: thủ công"
  [[ -n "${KEY_MSG:-}" ]] && msg_row "$KEY_MSG"
  local r n=0
  for r in "${ACC_ROWS[@]}"; do
    (( ++n > 6 )) && { card_kv "◆" "$C_VIO" "..." "+$(( ${#ACC_ROWS[@]} - 6 )) acc nữa"; break; }
    card_kv "◆" "$C_VIO" "${r%%|*}" "${r#*|}"
  done
  if [[ -n "$gm" ]]; then card_kv "▶" "$C_CYN" "Game" "$(game_name "$gm")"; fi
  card_bot
  ((${#FAIL_LIST[@]})) && warn "Lỗi: ${FAIL_LIST[*]}"
  printf ' %sLog: %s%s\n\n' "$GRY" "$LOG" "$RST"
}
rsu() { "$SU" -c "$1" </dev/null 2>&1; }
cleanup() { termux-wake-unlock >/dev/null 2>&1 || true; }
trap cleanup EXIT INT TERM

install_apk() {
  local file="$1" label="$2" out size pkg session
  pkg=$(aapt dump badging "$file" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -1)
  [ -n "$pkg" ] && rsu "pm uninstall --user 0 $pkg" >/dev/null 2>&1
  
  rsu "settings put global verifier_verify_adb_installs 0" >/dev/null 2>&1
  rsu "settings put global package_verifier_enable 0" >/dev/null 2>&1

  size=$(stat -c%s "$file" 2>/dev/null)
  session=$(rsu "pm install-create -r -g -d -t -S $size" | grep -oE '\[[0-9]+\]' | tr -d '[]')
  if [ -n "$session" ]; then
    "$SU" -c "pm install-write -S $size $session base.apk" < "$file" >/dev/null 2>&1
    out=$(rsu "pm install-commit $session")
    if grep -q 'Success' <<< "$out"; then return 0; fi
  fi

  rsu "cp '$file' '/data/local/tmp/tmp_$label.apk' && chown 1000:1000 '/data/local/tmp/tmp_$label.apk'"
  out=$(rsu "pm install -r -g -d -t --user 0 '/data/local/tmp/tmp_$label.apk'")
  rsu "rm -f '/data/local/tmp/tmp_$label.apk'"
  if grep -q 'Success' <<< "$out"; then return 0; fi
  
  printf '\n %s✗%s Lỗi cài đặt: %s\n' "$RED" "$RST" "$out"
  return 1
}

setup_termux_packages() {
  info "Đang kiểm tra thư viện..."
  local missing=() p
  for p in curl wget git python nano tsu aapt aria2 unzip; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
  if ((${#missing[@]})); then
    export DEBIAN_FRONTEND=noninteractive
    info "Cài thêm: ${missing[*]} (chờ chút)"
    pkg install -y "${missing[@]}" >>"$LOG" 2>&1
  fi
  say "Thư viện đã sẵn sàng"
}

make_delta_config() {
  local stage="$WORK/delta_stage" base lua_file="$WORK/delta_stage/$CONFIG_NAME"
  rm -rf "$stage"; mkdir -p "$stage"
  echo 'repeat wait() until game:IsLoaded() and game.Players.LocalPlayer' > "$lua_file"
  echo "getgenv().Key = \"${BANANA_KEY}\"" >> "$lua_file"
  echo 'getgenv().__BANANA_SCRIPT_ROUTE = "kaigod"' >> "$lua_file"
  echo 'Config = {' >> "$lua_file"
  echo '    Team = "Pirates", FastTween = true, AutoHop = true, HopWhenIdle = true,' >> "$lua_file"
  echo '    FpsBoost = true, FpsCap = 25, BlockAcc = true, BlackScreen = false,' >> "$lua_file"
  echo '    CursedDualKatana = false, SoulGuitar = false, FarmBoneForx2EXP = false,' >> "$lua_file"
  echo '    WebhookEnabled = false, WebhookUrl = "", WebhookIntervalMinutes = 5' >> "$lua_file"
  echo '}' >> "$lua_file"
  echo 'return loadstring(game:HttpGet("https://banana-hub.xyz/loader/banana.lua"))()' >> "$lua_file"
  for base in /storage/emulated/0 /sdcard; do
    rsu "mkdir -p '$base/Delta/Autoexecute' && cp '$lua_file' '$base/Delta/Autoexecute/$CONFIG_NAME'" >>"$LOG"
    if rsu "test -f '$base/Delta/Autoexecute/$CONFIG_NAME' && echo OK" | grep -q OK; then rm -rf "$stage"; return 0; fi
  done
  rm -rf "$stage"; return 1
}

find_arceus_autoexec() {
  local paths=("/storage/emulated/0/Arceus X/Workspace/autoexec" "/storage/emulated/0/ArceusX/Workspace/autoexec" "/storage/emulated/0/Arceus X/autoexec" "/storage/emulated/0/ArceusX/autoexec" "/sdcard/Arceus X/Workspace/autoexec" "/sdcard/ArceusX/Workspace/autoexec")
  local found=$(find /storage/emulated/0 /sdcard -maxdepth 4 -type d -iname "autoexec" 2>/dev/null | grep -i "arceus" | head -1)
  if [ -n "$found" ]; then echo "$found"; return 0; fi
  for p in "${paths[@]}"; do if [ -d "$p" ]; then echo "$p"; return 0; fi; done
  if rsu "pm list packages" | grep -qi "arceus"; then
      local def_dir="/storage/emulated/0/Arceus X/Workspace/autoexec"; rsu "mkdir -p '$def_dir'"; echo "$def_dir"; return 0
  fi
  return 1
}

add_custom_scripts() {
  local i base src arceus_path=$(find_arceus_autoexec)
  for ((i=1; i<=${SCRIPT_N:-0}; i++)); do
    src="$SAVE/custom_$i.txt"; [[ -s "$src" ]] || continue
    local saved=0
    for base in /storage/emulated/0 /sdcard; do
      if rsu "mkdir -p '$base/Delta/Autoexecute' && cp '$src' '$base/Delta/Autoexecute/custom_$i.txt' && echo OK" | grep -q OK; then say "Lưu Delta: custom_$i.txt"; saved=1; break; fi
    done
    if [[ -n "$arceus_path" ]] && rsu "cp '$src' '$arceus_path/custom_$i.txt' && echo OK" | grep -q OK; then say "Lưu ArceusX: custom_$i.txt"; saved=1; fi
    (( saved )) || warn "Không lưu được script $i."
  done
}

ask_count() {
  local prompt="$1" value
  while true; do
    prompt "$prompt" "Enter = bỏ qua"; IFS= read -r value </dev/tty || value=""
    if [[ -z "$value" ]]; then REPLY_COUNT=0; return; fi
    if [[ "$value" =~ ^[0-9]+$ ]] && (( value <= 30 )); then REPLY_COUNT=$((10#$value)); return; fi
    warn "Nhập 0-30."
  done
}

download_one() {
  local id="$1" file="$2" url="$3" filename="$4"
  local retry=0
  
  while [ $retry -lt 5 ]; do
    rm -f "$file"
    
    # Tải cơ bản không check API, tránh treo
    aria2c -x 4 -s 4 -k 1M --console-log-level=error --file-allocation=none -o "$(basename "$file")" -d "$(dirname "$file")" "$url" >>"$LOG" 2>&1
    
    if [ $? -eq 0 ] && [ -s "$file" ]; then
      if unzip -t "$file" >/dev/null 2>&1; then
        return 0
      fi
    fi
    retry=$((retry+1))
    sleep 2
  done
  return 1
}

declare -gA NAME_OF=()     # cookie -> tên tài khoản Roblox
check_cookie_alive() {
  local out code nm
  out=$(curl -s -w $'\n%{http_code}' -H "Cookie: .ROBLOSECURITY=$1" -H "User-Agent: Mozilla/5.0" --connect-timeout 10 --max-time 15 "https://users.roblox.com/v1/users/authenticated")
  code=${out##*$'\n'}
  [[ "$code" == "200" ]] || return 1
  nm=$(grep -oE '"name" *: *"[^"]*"' <<< "$out" | head -1 | sed -E 's/.*: *"([^"]*)"/\1/')
  [[ -n "$nm" ]] && NAME_OF["$1"]=$nm
  return 0
}

_rows() { local n=$(( ($1 + $2 - 1) / $2 )); (( n < 1 )) && n=1; echo "$n"; }

hide_pasted() {               # xóa phần vừa dán khỏi màn hình: $1 = số dòng terminal đã dùng
  local rows=$1 lines; lines=$(tput lines 2>/dev/null || echo 30)
  if (( rows <= lines - 3 )); then printf '\e[%dA\e[J' "$rows"
  else printf '\e[2J\e[3J\e[H'; banner; fi
}

read_cookies_interactive() {
  local line c empty_count=0 raw_input="" cols rows=0 n=0
  local all=(); VALID_COOKIES=()
  cols=$(tput cols 2>/dev/null || echo 60); (( cols < 20 )) && cols=60
  echo; info "Cookie: dán vào (Enter 1 lần bỏ qua, 3 lần chạy)"; prompt "Dán cookie"
  IFS= read -r line </dev/tty || line=""
  line=$(printf '%s' "$line" | tr -d '\r')
  if [ -z "$line" ]; then return 1; fi
  rows=$(( rows + $(_rows $(( ${#line} + 16 )) "$cols") )); n=1
  raw_input+="$line"$'\n'
  while IFS= read -r line || [ -n "$line" ]; do
    line=$(printf '%s' "$line" | tr -d '\r')
    if [ -z "$line" ]; then empty_count=$((empty_count+1)); rows=$((rows + 1)); [ "$empty_count" -ge 3 ] && break
    else empty_count=0; rows=$(( rows + $(_rows "${#line}" "$cols") )); n=$((n + 1)); fi
    raw_input+="$line"$'\n'
  done </dev/tty
  hide_pasted $((rows + 1))
  info "Cookie: đã nhận $n dòng · nội dung đã ẩn"
  raw_input=$(printf '%s' "$raw_input" | sed 's/_|WARNING/\n_|WARNING/g')
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    c=$(printf '%s' "$line" | tr -cd 'A-Za-z0-9_|.:+/=-')
    if [ "${#c}" -ge 100 ]; then all+=("$c"); say "Đã nhận cookie ${#all[@]}"; fi
  done <<< "$raw_input"
  if [ ${#all[@]} -eq 0 ]; then warn "Không có cookie."; return 1; fi
  info "Kiểm tra cookie sống/chết"
  local ci=0
  for ck in "${all[@]}"; do
    printf ' %s·%s cookie %d  ' "$GRY" "$RST" "$((++ci))"
    if check_cookie_alive "$ck"; then okm "SỐNG${NAME_OF[$ck]:+ · ${NAME_OF[$ck]}}"; VALID_COOKIES+=("$ck"); else badm "CHẾT"; fi
  done
  local dead=$(( ${#all[@]} - ${#VALID_COOKIES[@]} )) ans=""
  if (( dead > 0 )); then
    warn "Có $dead/${#all[@]} cookie chết."
    prompt "Đổi toàn bộ cookie" "y = dán lại tất cả · Enter = dùng cái còn sống"
    IFS= read -r ans </dev/tty || ans=""
    if [[ "$ans" =~ ^[Yy] ]]; then read_cookies_interactive; return; fi
  fi
  return 0
}

inject_cookie_db() {
  local pkg="$1" cookie="$2" i="$3"
  local dir="/data/data/$pkg" db="${DB_MAP[$i]:-}" tmp="$WORK/cookies_$i.db" res uid gid
  if [ -z "$db" ] || ! rsu "[ -f '$db' ] && echo yes" | grep -q yes; then db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r'); fi
  if [ -z "$db" ] || ! rsu "[ -f '$db' ] && echo yes" | grep -q yes; then return 2; fi
  rsu "am force-stop '$pkg'" >/dev/null; sleep 1; rsu "rm -f '$db-journal' '$db-wal' '$db-shm'" >/dev/null
  rm -f "$tmp"; rsu "cp '$db' '$tmp' && chown $(id -u):$(id -g) '$tmp' && chmod 600 '$tmp'" >>"$LOG"
  res=$(python -c "
import sqlite3, sys, time
con = sqlite3.connect(sys.argv[1]); cur = con.cursor()
cols = cur.execute('PRAGMA table_info(cookies)').fetchall()
if not cols: print('NOTABLE'); sys.exit(0)
now = int((time.time() + 11644473600) * 1000000)
known = {'creation_utc': now, 'host_key': '.roblox.com', 'name': '.ROBLOSECURITY', 'value': sys.argv[2], 'encrypted_value': b'', 'path': '/', 'expires_utc': now + 31536000000000, 'is_secure': 1, 'is_httponly': 1, 'last_access_utc': now, 'has_expires': 1, 'is_persistent': 1, 'priority': 1, 'samesite': -1, 'source_scheme': 2, 'source_port': 443, 'last_update_utc': now, 'top_frame_site_key': '', 'source_type': 0, 'has_cross_site_ancestor': 0}
names, vals = [], []
for cid, n, t, notnull, dflt, pk in cols:
    if n in known: names.append(n); vals.append(known[n])
    elif notnull and dflt is None: names.append(n); vals.append(0 if 'INT' in (t or '').upper() else '')
cur.execute('DELETE FROM cookies WHERE name = \".ROBLOSECURITY\"')
cur.execute('INSERT INTO cookies (%s) VALUES (%s)' % (','.join(names), ','.join('?' * len(names))), vals)
con.commit(); row = cur.execute('SELECT value FROM cookies WHERE name = \".ROBLOSECURITY\"').fetchone()
print('OK' if row and row[0] == sys.argv[2] else 'FAIL'); con.close()
" "$tmp" "$cookie" </dev/null 2>>"$LOG")
  if [ "$res" != "OK" ]; then rm -f "$tmp"; return 1; fi
  uid=$(rsu "stat -c %u '$dir'" | grep -oE '[0-9]+' | head -1); gid=$(rsu "stat -c %g '$dir'" | grep -oE '[0-9]+' | head -1)
  [ -z "$uid" ] && uid="10000"; [ -z "$gid" ] && gid="10000"
  rsu "rm -f '$db'" >>"$LOG"; rsu "cp '$tmp' '$db'" >>"$LOG"; rsu "chown $uid:$gid '$db' && chmod 600 '$db'" >>"$LOG"
  rsu "restorecon '$db'" >/dev/null; rm -f "$tmp"; return 0
}

inject_cookies_for_delta() {
  local clones=() id ck idx=0 count_ok=0 count_fail=0 pkg
  for id in "${OK_LIST[@]}"; do [[ "${TYPE_MAP[$id]:-}" == "delta" ]] && clones+=("$id"); done
  if (( ${#clones[@]} == 0 )); then return; fi
  if (( ${#VALID_COOKIES[@]} == 0 )); then warn "Không có cookie, bỏ qua đăng nhập."; return; fi
  for id in "${clones[@]}"; do
    if (( idx >= ${#VALID_COOKIES[@]} )); then warn "Clone $id: Hết cookie."; count_fail=$((count_fail+1)); continue; fi
    pkg="${PKG_MAP[$id]:-}"; ck="${VALID_COOKIES[$idx]}"; idx=$((idx+1))
    printf ' %s›%s Clone %s · ghi cookie  ' "$C_CYN" "$RST" "$id"
    inject_cookie_db "$pkg" "$ck" "$id"; rc=$?
    case $rc in 0) okm; count_ok=$((count_ok+1));; 2) badm "không thấy DB"; count_fail=$((count_fail+1));; *) badm "lỗi ghi"; count_fail=$((count_fail+1));; esac
  done
  LOGIN_DELTA_MSG="Login Delta: $count_ok/${#clones[@]} clone"
}

SAVE="$HOME/setup-clone"
ANSWERS="$SAVE/traloi.conf"
COOKIE_FILE="$SAVE/cookies.txt"

auto_yes() {   # apt/pkg tự đồng ý, không dừng lại hỏi
  export DEBIAN_FRONTEND=noninteractive
  [[ -d "${PREFIX:-}/etc/apt/apt.conf.d" ]] && printf '%s\n' 'APT::Get::Assume-Yes "true";' 'Dpkg::Options { "--force-confdef"; "--force-confold"; };' > "$PREFIX/etc/apt/apt.conf.d/99auto-yes"
}

collect_scripts() {
  local line empty raw
  SCRIPT_N=0
  while true; do
    echo; info "Script tùy chỉnh: dán vào (Enter 1 lần bỏ qua, 3 lần lưu)"; prompt "Dán script"
    IFS= read -r line </dev/tty || line=""
    line=${line//$'\r'/}
    [[ -z "$line" ]] && break
    raw="$line"$'\n'; empty=0
    while IFS= read -r line || [[ -n "$line" ]]; do
      line=${line//$'\r'/}
      if [[ -z "$line" ]]; then empty=$((empty+1)); (( empty >= 3 )) && break; else empty=0; fi
      raw+="$line"$'\n'
    done </dev/tty
    SCRIPT_N=$((SCRIPT_N+1))
    printf '%s' "$raw" > "$SAVE/custom_$SCRIPT_N.txt"
  done
}

ask_cookies() {
  if read_cookies_interactive; then
    printf '%s\n' "${VALID_COOKIES[@]}" > "$COOKIE_FILE"
  else
    VALID_COOKIES=("$@")                      # giữ lại cookie cũ còn sống
    : > "$COOKIE_FILE"
    (( $# )) && printf '%s\n' "$@" > "$COOKIE_FILE"
  fi
  chmod 600 "$COOKIE_FILE"
}

load_cookies() {
  local ck alive=() total=0
  while IFS= read -r ck; do
    [[ -z "$ck" ]] && continue
    total=$((total+1))
    check_cookie_alive "$ck" && alive+=("$ck")
  done < "$COOKIE_FILE"
  VALID_COOKIES=("${alive[@]}")
  if (( ${#alive[@]} < total )); then
    local ans=""
    warn "Có $((total - ${#alive[@]}))/$total cookie đã chết."
    prompt "Đổi toàn bộ cookie" "y = dán lại tất cả · Enter = dùng cái còn sống"
    IFS= read -r ans </dev/tty || ans=""
    if [[ "$ans" =~ ^[Yy] ]]; then ask_cookies "${alive[@]}"        # dán mới: thay hết; Enter ngay: giữ cái còn sống
    else
      : > "$COOKIE_FILE"; (( ${#alive[@]} )) && printf '%s\n' "${alive[@]}" > "$COOKIE_FILE"; chmod 600 "$COOKIE_FILE"
    fi
  fi
}

# danh sách game: thêm game mới thì thêm 1 dòng "Tên|ID"
GAMES=(
  "Blox Fruits|2753915549"
  "Grow a Garden|126884695634066"
  "99 Nights in the Forest|79546208627805"
  "Steal a Brainrot|109983668079237"
  "Fisch|16732694052"
  "Pet Simulator 99|8737899170"
)

ask_game() {
  local v i
  echo; card_top "CHỌN GAME · vào sau khi nhập key"
  for i in "${!GAMES[@]}"; do card_row "$(chip $((i+1))) ${WHT}${GAMES[$i]%|*}${RST}"; done
  card_row "${GRY}Enter = tự nhập ID hoặc dán link game${RST}"
  card_bot
  while true; do
    prompt "Chọn số"; IFS= read -r v </dev/tty || v=""
    v=${v//[$'\r ']/}
    if [[ -z "$v" ]]; then
      prompt "Nhập ID hoặc link game" "Enter = không vào game"; IFS= read -r v </dev/tty || v=""
      v=${v//[$'\r ']/}
      [[ -z "$v" ]] && { GAME_ID=""; return; }
    elif [[ "$v" =~ ^[0-9]{1,2}$ ]]; then
      (( 10#$v >= 1 && 10#$v <= ${#GAMES[@]} )) && { GAME_ID=${GAMES[$((10#$v - 1))]#*|}; say "Đã chọn: ${GAMES[$((10#$v - 1))]%|*}"; return; }
    fi
    [[ "$v" =~ games/([0-9]+) ]] && v=${BASH_REMATCH[1]}     # dán cả link cũng được
    [[ "$v" =~ ^[0-9]{4,}$ ]] && { GAME_ID=$v; return; }
    warn "Chọn số 1-${#GAMES[@]}, hoặc Enter để nhập ID."
  done
}

set_game() {                 # bash setuptest.sh game [ID] : chọn game rồi cho tất cả tab vào
  mkdir -p "$SAVE"; local GAME_ID=""
  if [[ "$1" =~ ^[0-9]{4,}$ ]]; then GAME_ID=$1; else ask_game; fi
  [[ -n "$GAME_ID" ]] || return 1
  [[ -f "$ANSWERS" ]] || { PICKED_GAME=$GAME_ID; return 0; }
  sed -i '/^GAME_ID=/d' "$ANSWERS"; echo "GAME_ID=$GAME_ID" >> "$ANSWERS"
}

collect_answers() {
  mkdir -p "$SAVE"
  stty sane </dev/tty 2>/dev/null          # su có thể để terminal bị kẹt, gõ không ăn
  VALID_COOKIES=()
  if [[ -z "${REASK:-}" && -f "$ANSWERS" ]]; then
    source "$ANSWERS"
    grep -q '^GAME_ID=' "$ANSWERS" || { ask_game; echo "GAME_ID=$GAME_ID" >> "$ANSWERS"; }
    say "Dùng câu trả lời đã lưu (muốn đổi: bash ~/setup-clone/setuptest.sh hoi)"
  else
    while true; do
      echo; ask_count "Số lượng Delta"; DELTA_COUNT=$REPLY_COUNT
      ask_count "Số lượng ArceusX (QT)"; ARCEUS_QT_COUNT=$REPLY_COUNT
      ask_count "Số lượng ArceusX (VNG)"; ARCEUS_VNG_COUNT=$REPLY_COUNT
      (( DELTA_COUNT + ARCEUS_QT_COUNT + ARCEUS_VNG_COUNT > 0 )) && break
      warn "Phải chọn ít nhất 1 APK."
    done
    echo; prompt "Cài Banana vào Delta AutoExecute" "y = đồng ý · Enter = bỏ qua"; IFS= read -r BANANA </dev/tty || BANANA=""
    [[ "$BANANA" =~ ^[Yy]$ ]] && BANANA=y || BANANA=n
    collect_scripts
    ask_game
    (( DELTA_COUNT > 0 )) && ask_cookies
    # ghi sau cùng: đang hỏi dở mà thoát thì lần sau hỏi lại từ đầu
    printf '%s\n' "DELTA_COUNT=$DELTA_COUNT" "ARCEUS_QT_COUNT=$ARCEUS_QT_COUNT" "ARCEUS_VNG_COUNT=$ARCEUS_VNG_COUNT" "BANANA=$BANANA" "SCRIPT_N=$SCRIPT_N" "GAME_ID=$GAME_ID" > "$ANSWERS"
    return
  fi
  if (( DELTA_COUNT > 0 )); then
    if [[ -f "$COOKIE_FILE" ]]; then load_cookies; else ask_cookies; fi
  fi
}

init_apps_data() {
  local id pkg db act wait_time
  OLD_ROT=$(rsu "settings get system user_rotation" | tr -d '\r\n'); OLD_ACCEL=$(rsu "settings get system accelerometer_rotation" | tr -d '\r\n')
  [[ -z "$OLD_ROT" || "$OLD_ROT" == "null" ]] && OLD_ROT=0; [[ -z "$OLD_ACCEL" || "$OLD_ACCEL" == "null" ]] && OLD_ACCEL=1
  rsu "settings put system accelerometer_rotation 0" >/dev/null; rsu "settings put system user_rotation 0" >/dev/null
  for id in "${OK_LIST[@]}"; do
    pkg="${PKG_MAP[$id]:-}"; [[ -z "$pkg" ]] && continue
    db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r')
    if [[ -n "$db" ]]; then say "Clone $id ($pkg): Đã có data."; DB_MAP[$id]="$db"; continue; fi
    printf ' %s›%s Clone %s (%s) · tạo data  ' "$C_CYN" "$RST" "$id" "${TYPE_MAP[$id]}"
    act=$(rsu "cmd package resolve-activity --brief '$pkg' 2>/dev/null | tail -n 1" | tr -d '\r')
    if [[ "$act" == *"/"* ]]; then rsu "am start -n '$act'" >/dev/null; else rsu "monkey -p '$pkg' -c android.intent.category.LAUNCHER 1" >/dev/null; fi
    wait_time=0; while (( wait_time < 15 )); do sleep 1; wait_time=$((wait_time+1)); db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r'); [[ -n "$db" ]] && break; done
    rsu "am force-stop '$pkg'" >/dev/null; sleep 1; rsu "am start -n com.termux/.app.TermuxActivity" >/dev/null
    if [[ -n "$db" ]]; then DB_MAP[$id]="$db"; okm; echo "Data clone $id: $db" >> "$LOG"; else badm "chưa thấy Cookies"; fi
  done
  rsu "settings put system user_rotation '$OLD_ROT'" >/dev/null; rsu "settings put system accelerometer_rotation '$OLD_ACCEL'" >/dev/null
}

# ===== NGÔN NGỮ MÁY: tool dò nút theo ảnh tiếng Anh nên phải để máy ở English =====
is_en() { [[ "$1" == en || "$1" == en-* || "$1" == en_* ]]; }
lang_now() {
  local c l
  c=$(rsu "am get-config" | head -3)
  l=$(grep -oE '(^|[ -])[a-z]{2,3}-r[A-Z]{2}' <<< "$c" | head -1 | grep -oE '[a-z]{2,3}-r[A-Z]{2}')
  if [[ -n "$l" ]]; then printf '%s' "${l/-r/-}"; return; fi
  l=$(rsu "settings get system system_locales" | tr -d '\r\n'); [[ "$l" == null ]] && l=""
  [[ -z "$l" ]] && l=$(rsu "getprop persist.sys.locale" | tr -d '\r\n')
  [[ -z "$l" ]] && l=$(rsu "getprop ro.product.locale" | tr -d '\r\n')
  printf '%s' "${l%%,*}"
}
write_ui_lang() {             # script đọc màn hình Cài đặt, quyết định bấm gì tiếp
  mkdir -p "$KDIR"
  cat > "$KDIR/ui_lang.py" <<'ULEOF'
import sys, re, unicodedata
import xml.etree.ElementTree as ET

def norm(s):
    s = (s or "").replace("đ", "d").replace("Đ", "D")
    return unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower().strip()

nodes, W, H = [], 0, 0
for n in ET.parse(sys.argv[1]).getroot().iter("node"):
    b = re.findall(r"\d+", n.get("bounds") or "")
    if len(b) != 4: continue
    l, t, r, bt = map(int, b)
    W, H = max(W, r), max(H, bt)
    txt = (n.get("text") or n.get("content-desc") or "").strip()
    if txt: nodes.append((norm(txt), txt, (l + r) // 2, (t + bt) // 2))

if len(sys.argv) > 3 and sys.argv[3] == "texts":
    print(" | ".join(x[1] for x in nodes[:14])); sys.exit(0)

def first(pred):
    for x in nodes:
        if pred(x[0]): return x

def tap(x): print("TAP %d %d %s" % (x[2], x[3], x[1].replace("\n", " ")[:40])); sys.exit(0)

# 1) hộp thoại hỏi đổi ngôn ngữ hệ thống: bấm nút "Thay đổi thành English / Change to English"
x = first(lambda s: re.match(r"^(thay doi (thanh|sang)|change to|doi sang|switch to)", s) and re.search(r"(english|tieng anh)", s))
if x: tap(x)
# 2) chọn vùng
x = first(lambda s: s in ("united states", "hoa ky", "united states of america"))
if x: tap(x)
# 3) dòng ngôn ngữ English trong danh sách thêm ngôn ngữ
x = first(lambda s: s in ("english", "tieng anh"))
if x: tap(x)
# 4) nút thêm ngôn ngữ (chỉ bấm 1 lần: trang sau cũng có tiêu đề cùng chữ)
added = len(sys.argv) > 2 and sys.argv[2] == "1"
x = first(lambda s: re.search(r"(them (mot )?ngon ngu|add (a )?language)", s))
if x and not added:
    print("TAPADD %d %d %s" % (x[2], x[3], x[1].replace("\n", " ")[:40])); sys.exit(0)
# 5) English đã có trong danh sách nhưng chưa đứng đầu: cần kéo tay
if first(lambda s: re.match(r"^(english|tieng anh) \(", s)):
    print("MANUAL English da co trong danh sach, can keo len dau"); sys.exit(0)
# 6) không thấy gì: cuộn xuống thử
print("SWIPE %d %d %d %d" % (W // 2, int(H * 0.75), W // 2, int(H * 0.30)))
ULEOF
}

english_via_ui() {            # mở Cài đặt > Ngôn ngữ, tự bấm thêm English (Hoa Kỳ) làm ngôn ngữ chính
  mkdir -p "$WORK"
  if ! command -v python >/dev/null 2>&1; then say "Cài python để tự đổi ngôn ngữ..."; pkg install -y python >>"$LOG" 2>&1; fi
  command -v python >/dev/null 2>&1 || { warn "Không có python nên không tự đổi ngôn ngữ được."; return 1; }
  write_ui_lang
  local i act x1 y1 x2 y2 swipes=0 added=0 retried=0 xml="$WORK/ui_lang.xml"
  rsu "am start -a android.settings.LOCALE_SETTINGS" >/dev/null; sleep 3
  for i in {1..28}; do
    is_en "$(lang_now)" && break
    rm -f "$xml"; rsu "uiautomator dump '$xml'" >/dev/null
    [[ -s "$xml" ]] || { sleep 1; rsu "uiautomator dump '$xml'" >/dev/null; }
    act=$(python "$KDIR/ui_lang.py" "$xml" "$added" 2>>"$LOG")
    echo "english[$i] ${act:-<rỗng>}" >> "$LOG"
    case "$act" in
      TAPADD*) added=1; read -r _ x1 y1 _ <<< "$act"; rsu "input tap $x1 $y1" >/dev/null; swipes=0; sleep 2 ;;
      TAP*)    read -r _ x1 y1 _ <<< "$act"; rsu "input tap $x1 $y1" >/dev/null; swipes=0; sleep 2 ;;
      SWIPE*)  if (( swipes >= 6 )); then (( retried || ! added )) && break; retried=1; added=0; swipes=0; continue; fi
               swipes=$((swipes + 1)); read -r _ x1 y1 x2 y2 <<< "$act"
               rsu "input swipe $x1 $y1 $x2 $y2 350" >/dev/null; sleep 1 ;;
      MANUAL*) warn "${act#MANUAL }"; break ;;
      *)       sleep 1 ;;
    esac
  done
  LANG_SEEN=$(python "$KDIR/ui_lang.py" "$xml" 0 texts 2>/dev/null)
  rsu "screencap -p /sdcard/Download/lang.png" >/dev/null
  rsu "am force-stop com.android.settings" >/dev/null
}

ensure_english() {
  local cur p a
  cur=$(lang_now)
  if is_en "$cur"; then say "Ngôn ngữ máy: English ($cur)"; return 0; fi
  info "Ngôn ngữ máy đang là ${cur:-không rõ}, đổi sang English..."
  mkdir -p "$SAVE"; echo "${cur:-unknown}" > "$SAVE/ngonngu_cu.txt"
  english_via_ui
  cur=$(lang_now)
  if ! is_en "$cur"; then
    warn "Chưa tự đổi được. Vào Cài đặt > Hệ thống > Ngôn ngữ, thêm English (United States) rồi kéo lên đầu danh sách."
    [[ -n "${LANG_SEEN:-}" ]] && warn "Màn hình lúc tool dừng: ${LANG_SEEN:0:230}"
    warn "Ảnh màn hình: /sdcard/Download/lang.png (gửi cho người sửa tool)"
    prompt "Đổi xong thì nhấn Enter (gõ s để bỏ qua)"; read -r a </dev/tty || a=s
    [[ "$a" =~ ^[sS] ]] || cur=$(lang_now)
  fi
  if is_en "$cur"; then say "Đã đổi sang English ($cur)"
  else warn "Máy vẫn chưa phải English, nút có thể bấm hụt."; fi
  rsu "cmd locale set-app-locales com.android.chrome --locales en-US" >/dev/null
  [[ -f "$PKG_LIST" ]] && while read -r _ p; do rsu "cmd locale set-app-locales '$p' --locales en-US" >/dev/null; done < "$PKG_LIST"
  return 0
}

# ===== ĐỔI TÊN CLONE THEO TÊN ACC ROBLOX =====
TEN_FILE="$SAVE/ten.txt"      # mỗi dòng: package<TAB>tên acc
ACC_ROWS=()

build_names() {               # clone Delta thứ k <-> cookie sống thứ k (đúng thứ tự lúc ghi cookie)
  local i=0 ck pkg nm id=0
  : > "$TEN_FILE"; ACC_ROWS=()
  [[ -s "$PKG_LIST" ]] || return 1
  while read -r typ pkg; do
    id=$((id+1)); [[ "$typ" == delta ]] || continue
    ck="${VALID_COOKIES[$i]:-}"; i=$((i+1)); [[ -n "$ck" ]] || continue
    nm="${NAME_OF["$ck"]:-}"; [[ -n "$nm" ]] || continue
    printf '%s\t%s\n' "$pkg" "$nm" >> "$TEN_FILE"; ACC_ROWS+=("Clone $id|$nm")
  done < "$PKG_LIST"
  [[ -s "$TEN_FILE" ]]
}

# ghi tên acc vào dữ liệu của launcher (bảng icons trong app_icons.db, hoặc bảng favorites trong launcher.db), rồi khởi động lại launcher
apply_labels() {
  local home lp="" dbs=() db tmp="$WORK/launcher_db.tmp" res ug n=0 names=""
  home=$(rsu "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" | tr -d '\r' | tail -1)
  [[ "${home%%/*}" == *.* ]] && lp=${home%%/*}
  mapfile -t dbs < <(rsu "for d in /data/user/0 /data/user_de/0; do ls \$d/$lp/databases/*.db 2>/dev/null; find \$d -maxdepth 4 -name app_icons.db 2>/dev/null; done" | tr -d '\r' | grep '^/data/.*\.db$' | sort -u)
  if (( ${#dbs[@]} == 0 )); then
    warn "Không thấy dữ liệu của launcher${lp:+ ($lp)} nên chưa đổi được tên (xem tên acc ở bảng tổng kết)."; return 1
  fi
  for db in "${dbs[@]}"; do
    names+=" $(basename "$db")"
    [[ -n "$lp" ]] && { rsu "am force-stop '$lp'" >/dev/null; sleep 3; }
    ug=$(rsu "stat -c %u:%g '$db'" | grep -oE '[0-9]+:[0-9]+' | head -1)
    rm -f "$tmp"; rsu "cp '$db' '$tmp' && chown $(id -u):$(id -g) '$tmp' && chmod 600 '$tmp'" >>"$LOG"
    res=$(python - "$tmp" "$TEN_FILE" <<'PYL' 2>>"$LOG"
import sqlite3, sys
con = sqlite3.connect(sys.argv[1]); cur = con.cursor(); n = 0
try:
    tabs = {r[0] for r in cur.execute("select name from sqlite_master where type='table'")}
    names = [l.rstrip("\n").split("\t", 1) for l in open(sys.argv[2], encoding="utf-8") if "\t" in l]
    cols = lambda t: {r[1] for r in cur.execute("PRAGMA table_info(%s)" % t)}
    if "icons" in tabs and {"label", "componentName"} <= cols("icons"):
        for pkg, nm in names:
            cur.execute("UPDATE icons SET label = ? WHERE componentName LIKE ?", (nm, pkg + "/%")); n += cur.rowcount
    if "favorites" in tabs and {"title", "intent"} <= cols("favorites"):
        for pkg, nm in names:
            cur.execute("UPDATE favorites SET title = ? WHERE intent LIKE ?", (nm, "%" + pkg + "/%")); n += cur.rowcount
    for t in sorted(tabs):
        if t in ("icons", "favorites") or t.startswith("sqlite_"): continue
        cs = [r[1] for r in cur.execute('PRAGMA table_info("%s")' % t)]
        for lc in [c for c in cs if c.lower() in ("label", "title", "name", "app_name", "appname")]:
            for kc in [c for c in cs if c != lc]:
                for pkg, nm in names:
                    try:
                        cur.execute('UPDATE "%s" SET "%s" = ? WHERE CAST("%s" AS TEXT) LIKE ?' % (t, lc, kc), (nm, "%" + pkg + "%")); n += cur.rowcount
                    except Exception:
                        pass
    con.commit()
except Exception as e:
    print("loi:", e, file=sys.stderr); n = 0
print(n)
PYL
)
    res=${res//[^0-9]/}; : "${res:=0}"
    if (( res > 0 )); then
      [[ -n "$ug" ]] || ug="1000:1000"
      rsu "rm -f '$db-wal' '$db-shm' '$db-journal'; cp '$tmp' '$db' && chown $ug '$db' && chmod 600 '$db'; restorecon '$db'" >>"$LOG"
      n=$((n + res))
    fi
    rm -f "$tmp"
  done
  [[ -n "$lp" ]] && rsu "am force-stop '$lp'" >/dev/null
  if (( n == 0 )); then
    warn "Launcher${lp:+ $lp} có:${names} nhưng chưa thấy icon clone trong đó nên không đổi được tên."; return 1
  fi
  say "Đã đổi tên trên màn hình chính theo tên acc ($n)"
}

rename_labels() {
  info "Đổi tên clone theo acc Roblox..."
  if ! build_names; then warn "Chưa có tên acc (cookie chưa kiểm tra được), bỏ qua đổi tên."; return 1; fi
  apply_labels
}

# bash setuptest.sh ten : kiểm tra cookie đã lưu, lấy tên acc rồi đổi tên các clone
rename_from_file() {
  local ck; VALID_COOKIES=()
  [[ -s "$COOKIE_FILE" && -s "$PKG_LIST" ]] || { warn "Chưa có cookie hoặc danh sách clone, chạy full một lần trước."; return 1; }
  while IFS= read -r ck; do
    [[ -z "$ck" ]] && continue
    check_cookie_alive "$ck" && VALID_COOKIES+=("$ck")
  done < "$COOKIE_FILE"
  rename_labels
}

# ===== LẤY KEY DELTA (tự dò nút bằng ảnh) =====
PLACE_ID="189707"
KDIR="$HOME/setup-clone/getkey"
PKG_LIST="$HOME/setup-clone/pkgs.txt"
SHOT="$WORK/screen.png"

find_su() {
  SU=""; local p
  for p in su /system/xbin/su /system/bin/su /sbin/su /su/bin/su; do
    command -v "$p" >/dev/null 2>&1 && { SU="$p"; break; }
  done
  [[ -n "$SU" ]] && "$SU" -c id </dev/null 2>/dev/null | grep -q 'uid=0'
}

write_assets() {
  mkdir -p "$KDIR" "$WORK"
  python -c 'import numpy, PIL' >/dev/null 2>&1 || { auto_yes; pkg install -y python python-numpy python-pillow >>"$LOG" 2>&1; }
  cat > "$KDIR/find.py" <<'PYEOF'
import sys, os, json, io, time, zlib, struct, subprocess
import numpy as np
from PIL import Image

TH = {'keybox': 0.62, 'gotit': 0.85}          # ngưỡng riêng, mặc định 0.75
WIN = {'receive', 'cont', 'keybox', 'noshow', 'oldapp'}   # nút nằm trong cửa sổ game, cùng một cỡ
WIDE = (1.0, 1.1, 0.91, 1.2, 0.83, 1.045, 0.955)
KEY_FROM_CONT = (-39, -78)                    # ô key lệch nút Continue (tính theo ảnh mẫu cao 1080)
RAW_OK = [True]


def ok_button(gray, x, y):
    band = gray[max(y - 8, 0):y + 8]
    last = x
    for c in range(x, band.shape[1]):
        if band[:, c].max() < 200:        # ra khỏi khung trắng
            break
        if band[:, c].min() < 180:        # có chữ
            last = c
    return last - 6


def raw_to_gray(raw):
    """screencap không -p: 12 hoặc 16 byte đầu + RGBA. Đổi sang xám đúng công thức của PIL."""
    try:
        w, h, _ = struct.unpack('<III', raw[:12])
        n = w * h * 4
        hdr = len(raw) - n
        if 0 < w < 10000 and 0 < h < 10000 and hdr in (12, 16):
            a = np.frombuffer(raw, np.uint8, n, hdr).reshape(h, w, 4).astype(np.uint32)
            g = (a[..., 0] * 19595 + a[..., 1] * 38470 + a[..., 2] * 7471 + 0x8000) >> 16
            return Image.fromarray(g.astype(np.uint8), 'L')
    except Exception:
        pass
    return None


def grab():
    """Chụp màn hình thẳng qua pipe (không mã hóa PNG, không ghi file) => nhanh hơn nhiều."""
    su = os.environ.get('SU') or 'su'
    for kind in (('raw', 'png') if RAW_OK[0] else ('png',)):
        cmd = 'screencap' if kind == 'raw' else 'screencap -p'
        try:
            out = subprocess.run([su, '-c', cmd], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                 stderr=subprocess.DEVNULL, timeout=25).stdout
        except Exception:
            continue
        if kind == 'raw':
            im = raw_to_gray(out)
            if im is None:
                RAW_OK[0] = False
        else:
            try:
                im = Image.open(io.BytesIO(out)).convert('L')
            except Exception:
                im = None
        if im is not None:
            return im, zlib.crc32(out)
    return None, 0


class Matcher:
    def __init__(s, tdir):
        s.tdir = tdir
        s.cf = os.path.join(tdir, 'scales.json')
        try:
            s.cache = json.load(open(s.cf))
        except Exception:
            s.cache = {}
        s.old = dict(s.cache)
        s.tpl = {}
        s.tf = {}

    def prep(s, im):
        s.im = im
        s.w, s.h = im.size
        s.k = 2 if max(s.w, s.h) > 1400 else 1
        k = s.k
        I = np.asarray(im.resize((s.w // k, s.h // k), Image.LANCZOS) if k > 1 else im, np.float64)
        s.H, s.W = I.shape
        s.size = (s.H + 96, s.W + 320)
        s.FI = np.fft.rfft2(I, s.size)
        s.S = np.pad(I, ((1, 0), (1, 0))).cumsum(0).cumsum(1)
        s.S2 = np.pad(I * I, ((1, 0), (1, 0))).cumsum(0).cumsum(1)
        s.base = min(s.w, s.h) / 1080         # ảnh mẫu cắt từ màn cao 1080

    @staticmethod
    def box(A, th, tw):
        return A[th:, tw:] - A[:-th, tw:] - A[th:, :-tw] + A[:-th, :-tw]

    def match(s, name, sc):
        if name not in s.tpl:
            s.tpl[name] = Image.open(os.path.join(s.tdir, name + '.png')).convert('L')
        t = s.tpl[name]
        tw, th = round(t.width * s.base * sc / s.k), round(t.height * s.base * sc / s.k)
        if tw < 6 or th < 6 or tw >= s.W or th >= s.H:
            return 0, 0, 0
        key = (name, tw, th, s.size)
        if key not in s.tf:                   # ảnh mẫu + FFT của nó chỉ tính một lần
            T = np.asarray(t.resize((tw, th), Image.LANCZOS), np.float64)
            T = T - T.mean()
            s.tf[key] = (np.conj(np.fft.rfft2(T, s.size)), float((T * T).sum()))
        FT, tt = s.tf[key]
        H, W = s.H, s.W
        num = np.fft.irfft2(s.FI * FT, s.size)[:H - th + 1, :W - tw + 1]
        var = s.box(s.S2, th, tw) - s.box(s.S, th, tw) ** 2 / (tw * th)
        ok = var > tw * th * 25
        score = np.where(ok, num / np.sqrt(np.where(ok, var, 1) * tt), 0)
        y, x = np.unravel_index(score.argmax(), score.shape)
        return float(score[y, x]), (x + tw / 2) * s.k, (y + th / 2) * s.k

    def best(s, name, scales):
        top = (0, 0, 0, 1.0)
        for sc in scales:
            r = s.match(name, sc)
            if r[0] > top[0]:
                top = (r[0], r[1], r[2], sc)
            if r[0] >= 0.85:
                break
        return top

    def hit(s, name, x, y, sc, scale):
        x, y = int(x), int(y)
        if name == 'oldapp':                  # thấy CHECK FOR UPDATE thì bấm chữ OK cùng hàng
            x = ok_button(np.asarray(s.im), x, y)
        for n in (WIN if name in WIN or name == 'keybox' else {name}):
            s.cache[n] = round(scale, 3)
        if s.cache != s.old:
            try:
                json.dump(s.cache, open(s.cf, 'w'))
                s.old = dict(s.cache)
            except Exception:
                pass
        return name, x, y, round(sc, 3)

    def key_from_cont(s, top):
        f = s.base * top[3]
        return s.hit('keybox', top[1] + KEY_FROM_CONT[0] * f, top[2] + KEY_FROM_CONT[1] * f, top[0], top[3])

    def run(s, names, full=True):
        seen = []
        for stage in ((0, 1) if full else (0,)):
            for name in names:
                c = s.cache.get(name, 1.0)
                scales = [c] if stage == 0 else [x for x in WIDE if abs(x - c) > 0.02]
                top = s.best(name, scales)
                if top[0] >= TH.get(name, 0.75):
                    return s.hit(name, top[1], top[2], top[0], top[3]), seen
                seen.append('%s=%.2f' % (name, top[0]))
            if stage == 0 and 'keybox' in names:  # ô key nhạt màu: suy ra từ nút Continue (rõ hơn)
                top = s.best('cont', [s.cache.get('cont', 1.0)])
                if top[0] >= 0.75:
                    return s.key_from_cont(top), seen
        if full and 'keybox' in names:
            top = s.best('cont', [s.cache.get('cont', 1.0)] + list(WIDE))
            if top[0] >= 0.75:
                return s.key_from_cont(top), seen
        return None, seen


def say(r):
    print(r[0], r[1], r[2], r[3])


def main(argv, tdir):
    m = Matcher(tdir)
    if argv[0] == '--watch':                  # đứng chờ trong 1 tiến trình: không khởi động lại python mỗi lần
        end = time.monotonic() + float(argv[1])
        names = argv[2:]
        n, last, was_full = 0, None, False
        while time.monotonic() < end:
            im, crc = grab()
            if im is None:
                time.sleep(0.5)
                continue
            if crc == last and was_full:      # khung hình y hệt lần trước: khỏi dò lại
                time.sleep(0.2)
                continue
            full = (n % 3 == 0) or crc == last    # quét rộng các cỡ chỉ 3 khung một lần cho đỡ nặng
            last, was_full, n = crc, full, n + 1
            m.prep(im)
            r, _ = m.run(names, full)
            if r:
                say(r)
                return 0
        return 1
    src, names = argv[0], argv[1:]
    im, _ = grab() if src == '-' else (Image.open(src).convert('L'), 0)
    if im is None:
        sys.stderr.write('khong chup duoc man hinh\n')
        return 1
    m.prep(im)
    r, seen = m.run(names, True)
    if r:
        say(r)
        return 0
    sys.stderr.write('%dx%d khong thay: %s\n' % (m.w, m.h, ' '.join(seen)))
    return 1


sys.exit(main(sys.argv[1:], os.path.dirname(os.path.abspath(sys.argv[0]))))
PYEOF
  base64 -d > "$KDIR/receive.png" <<'B64'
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
x9O1eZG3eQ7KpPnqlQ/M9ZXrF/8OYZ556AVyOsnTPU4JBPO4Xf+XGWI3nVVCD9G26SvG48Oc37wB
IK42evfcFGjGqBPORADoXH8yrfyhtPHM71BgrgfXn70IMQ/ngTmYpMrqbnLUMIUutysa2LDZmqqP
yslchiGl3WJZLxctT6nIo66j3RTLpZpp0fRx3K57V9uJcmk+VPLGxDTD1gjA3EGrpKtpdDpDiuPW
TqJUnNty3hj3+6vJZdwajuhrWjEO+udO0M0X8uVOn2hlZndcIL3L41wi6Vs33LNruBgSG9W/7KsE
anql1CO0aWxma6Q1jx3IpuOSplHI1rwO1T9M9u3xu3Sx9CjdU4oV+80wzCTuT6uRzaVhYg5miNbb
rL71ON1XS2Xr1A5E++X93hm47uArLZ/YdUcd/zKXzx2wNtEOaHviUzDrO7oGVmfE6/lrYwRKogcH
L2O76tazf3bIeXIvV9R9hgqHE+c8Xc0W84RJsWAetEeVVObkiKAsE3rmAAtzhFnnD3SJWec8rF1/
S0t/cBTIChLSmPHEjcAbwW/mirv6cXPeP81sZ8sGAUlh5eZsRq2Ln+ckMC/mkdXruch4uwdkduOL
k9zRlWfNL/52UNHjSKZms+cxpw61LUMDf3BVN+fBJ72akY4zd9i6cCmfXsQs6nQsPcmsCwco+sPn
vf1CSkPHvmq44nRRXjwhqf/+U62UeRLY87dBraRrSGY3F1aA6I06qSwZNN3V0Lksl/E59uwAwO98
DpuuEgPas+3+VkIiw/Y700faHQ77FQ088+LMIeTUGm3lYmxmnV174Jrv7fGcw86oTlLYaHkCg95Y
w+2cBpP+uza/kdfKsI6tEeHzm1ecxEGVg/bQqpY1KRhf1gcswRg4Lh2ZJonWDm7V4oWJqiEJfMpQ
kuMSeD5hiIqiSAxoEAR8QEVVkREY9X2+FcmKIjNkxCcUJFWVmMOnGUzIEvO5E/nEL8dknkCCh4mN
IR4X8vzmpIzMdyliTJYRMPADkssA2fj9rvLm0xcMmZgE+ZkLFVdr0zJPowXia1sais4VTrzRThbN
nuGAKHYkURwMEAX0Lxe3xarI9RXzLYQjaXiOdPKThKzsJEd/f9eNKpizLAMt8YwXWgkwkoSomO6j
pWUx94vVQLCF20VUBlx+9WC1+0TPxJuAaKEQkoutarltMsTMXjEOnv2+MVjV1u3FYEUcxcNhePXe
a/WJSku3rWiJPAuKTFhbexbbTLj0Lc5b7jiMzQZpiZmvX/bJ+mK4DPSdxJe2hUNWG9Zi3RbXRN64
awUWzWcVgzUPLGN/y0Y0imkVHNOc8+a3svXO94s/Kvqe34z9EPR/Fb8P+i9RbxysyWmJtQAAAABJ
RU5ErkJggg==
B64
  base64 -d > "$KDIR/cont.png" <<'B64'
iVBORw0KGgoAAAANSUhEUgAAAH4AAAAkCAAAAABqXdHFAAABCGlDQ1BJQ0MgUHJvZmlsZQAAeJx9
kK1Ow1AYhp8DS/gJBMEEAnHExAxkIAhiaogGRwok61DtWVeztc1pCTcADoHFkRnuYLsF3EhIECgu
YSEBTU4bcmbKq568ecT7fSBeAGotGMW5dp2O7Ho9ufKJQFDEV1lKdQT8vJfu294/XlXW+mGmgDnQ
0F2vB6IO1KOSm4aDktuGb/I0B3FmWF+4JyD6QDNa4GCBVaqNfw+0R8NrZXezEcaX58AqsEuGi0PH
3F8qyRiOv2H5wXbBI0zvYOfDdo0n2LqFycx29iepr/2iqgFLgwF8PcOmB9uvsH7194iKbbLY5pCQ
EDEkRHJKjGIfySEtDjj6BabWPz+CHaivAAAHNUlEQVR4XuVXWU9jyRU+p+5qjPFuDGZxQ9PA9KSj
jCZSFE3yFCka5Q/nZZSXPETq6SwzTDI0+2JjY7xvd60TVdW9tiHzAtNvKYEM17fO+n1fncI38AkW
4QuNsBfue7LohWb0F+6LF4FI/KXJ/+zsUXlWUTy/CJ+i+CTSl+V/dhU+hftnO52vJ+6J6LklRJn3
s7ep9QR6XFgTP9HXTxMTRX6MckqX8n77ziFEJBXKM9bcPYKZMBgCha7nKguP6Sz++1/zWPxV1T3t
O+L12bdRGPF+wp8QBvloIXtj7U0lu4TT3vXZeWzpkbu5dSDGZXQItPqFHdjfdUXRFAfnfZjXcKGK
xJQd+Shyj2QuH1Yr6aQJXiFXqvy7E4hUmUj4UQPi8vKdt9CpNacITrfk9wMeYX8hYBHdPHwkaYgw
fiY/4+xZ6tWvt8zpKEDd3CwWm/0w3qs2zWUmwtnW13T2bW/K4eFod3LuRBBebH7UKwkkJOWdy/dk
YDKy2L2584e84RxdtLRcdZ9GTqiyieokEaeEReoMxbkCUL33PvSmESYj9stmxzFHiJRbZHgirgjd
kXu2Xi0ZjR/OmiNstTq80QtRz5TzCd0fdeuDEKuf47CjLafQ6V/1PMxWyoeA+Xfler1mb6wnnPdd
68ts+BAYKwYNG3U3RNh9yzv1Oxdw9zPo1OsugGaVixmD3G7z3lc4odj9VsXybv/WcZBGrXs+4EzL
7xxuZsxpu/bdTYc2/0QP13amyIZ35lkTMvtf5ACy2c8uv22n977M9T+2rd/seJdeopQIWz9CfUpQ
/SOcfuh4hK++htMPbQdZavVwZ93mk9uPWlNyi2L3+mqBOo12IJoS9iAELfHVft7QwCplV//xVxcB
s0nSGEtuJe2WwLaioeqFBLLGrCpHg2mrdu7PdzxqG0k6cg4Axv5vc8uGhsu7xeo3NUd0B0X24s1U
krp9VzUsAMDMznZRu34Yr6yVy6+a5wTEtIsHr1zKFNfyvd7H8cFBOGg0GzVnJbJAAMb9zThVLmSC
0nCgIMplgDJSY2unYvUbI0xtZnDfv5YYiKFnmcFoEsGCEVD28wIbHp12V99lzbXDJhD4ve/Px29+
mbPTxfHg5Ar3We/4qOuLgkUF4OOL953iYSqdKjaleyGE4lOwkqzXW0s0brS0QslKHXSuZ6IbMSRG
tuR6pro0OD++DcZWYStdTRBB7+S0yf+Tewtm2hjzwCPg3tThIF1wcVoE9bMLPvUOMrhkR7KpOixw
jvpmAaGc9VG3NG0t+0jzyXH15JKUMaVIZlp32mOP07CzlkjpCOB2xi4OJkiaAUAhF0wKw9kGjsj7
AwfDXkBg6MBE24GIxehgKZvQsAT3CJZM5UgWn4B6g3w2Y/syXIMCYjqGrnDBPWKGEEB/EooMZyUV
BRVHRKwNDMDxAEKPCxiCyIQJkTGY2EIAGiN34gjCE8BQqULUe2qslfJr+c4UAViO98LAscy0+NJI
a8GUi/7FLVbSIhE1Q7XgsOxz/CtUjTSTAdo2RxmoG9DNv46EChLSRCh/xHuE8Lb0Wq/87uRuiMni
HtU/jmvry9tVPkpvVexRzY0kTOmVVD0e6IlCyueOdCl0kZSyiihEt/2Jndm+AH1vXeokBY1MLp1N
dgNzjQ/uPXWwR9nzxs1dobiSzN7rma19umoOTtL5yoHVWd0r8c75NMa2KKQUTPLHyeXKq5RTkwRS
5EIBdcV0YpNWeWV7L62921BF8S4zmfxucOctveaNSU8VKyaed/mXrzYTb/d8ppvmdNm6+2dlOfmL
N6Fu0uT2+5HwwBAYAXLVhOFtNVld7d1+I5oSTbuyIxF4qXWcsTO/D9A21Ave8cpGulLwiFm0UZs6
IgcpOxJ9g3O9XskurYA/rd1dtafB+141m9SD4c3VST9Epk4JaV94gebfYT1lQteIH4IAn+KOOKd5
+8dktZgk5yZVloXhw2OormbTGI5bl71AEWw2bnjtD/XdSi7Bnf7N5VVI4VG3v5E23Yeb47ZPo1ts
jQJAGtXofhwAQucHY1TCUduHQWMy8iFsmU5PYCS8N5yey3F4pY2qdjg8yflwP+bIg9vOw/Z6UvO7
lydtXzEW55csppuGjhxC3/MEmHTLQMZD3w05s1PgTz0OsJQi33W46IVtaED+FC1TC/u+lja443pI
uvxDnBKmZTIKXc0m3xV7gZmmriEFvhvEJ3nkXg0jj6a5aD6JThRJcFTDimyD4oAcJQC5GiZk6eWk
ujClLQ5akQTM1qz3aqqZfyGI9HhjBJLoHQIQ81408KlBT408fDbyxMPFbKlRZcHLT9zxFCMVNGRA
s+ksJlgUqOCAmnsiLYjrIsKYzUoyY6Gfi9N7HMFT92oGW6yCkpXZExLZKaLN66VgpGbC+L4ViSMH
YGrOi/NenECfun90w5hHsRiP0PPFTGJwzO548bGlXC4ko6wsXlQ+xR3vZ6z/b/f/BRazsClPadi6
AAAAAElFTkSuQmCC
B64
  base64 -d > "$KDIR/keybox.png" <<'B64'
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
B64
  base64 -d > "$KDIR/nologin.png" <<'B64'
iVBORw0KGgoAAAANSUhEUgAAAOIAAAAcCAAAAABZ4zxiAAABCGlDQ1BJQ0MgUHJvZmlsZQAAeJx9
kK1Ow1AYhp8DS/gJBMEEAnHExAxkIAhiaogGRwok61DtWVeztc1pCTcADoHFkRnuYLsF3EhIECgu
YSEBTU4bcmbKq568ecT7fSBeAGotGMW5dp2O7Ho9ufKJQFDEV1lKdQT8vJfu294/XlXW+mGmgDnQ
0F2vB6IO1KOSm4aDktuGb/I0B3FmWF+4JyD6QDNa4GCBVaqNfw+0R8NrZXezEcaX58AqsEuGi0PH
3F8qyRiOv2H5wXbBI0zvYOfDdo0n2LqFycx29iepr/2iqgFLgwF8PcOmB9uvsH7194iKbbLY5pCQ
EDEkRHJKjGIfySEtDjj6BabWPz+CHaivAAALY0lEQVR4Xt1Y6W8bxxV/b2YP3qd4SBQl67AjX3Is
O4idFi36qUVQFO0fmo8p0nxJneZoErtJLFuWRNuyLkoU75tc7swrZncpU7ZspAFSoH2AhOXum5l3
/N41SHAOEQACAZ73zSFyPklABCJ0Gd/Gr76qPf875EjiiggAbOLQSW3fKg0BkPpz1qKnn/fwNjrX
nL8UnWqgeV4BcrUlIuYKO3bKWec4tlE2Gmvoyi3fYJLTxeoAfGnZn0innnid3J1fR456c1YYT0UQ
AKg2JKnE9fRwvXRme+8XOTgmBpKpJ0BH0Te53v3oCeU63WU9VeFcXcgFyH9Gjh0dTcbiuLKR3ZOm
wRHs4UALInPVPSuFJ5AnqPJitx/XgClVQVhWgLM3SSTR1W/SDp4gL+lcLV+j17g8TZz3E5hR0noB
6cWidVDsCCAY1vcrNgFKpcOrTpzQAAHQPt6s22jbNoG0yy868txYU/sw1+tkW0NxGo+vYuyNUD8P
RWM63e3ManWUOM0XLlBF7zPzjqkjNLfWL2YZ87B6HjnWUk4eHf2wQStT1cZo0S876+sfXgh7vn8d
AcoiEvvVRjStoct1NpLe7MK3Z/Zx3Ln28mKAwKo1cMFQpwJ4KpJ16O/YhDSs78ZtLp1aoNYrPDoL
XYmcA8cVQPOFTD6qPu+mTRqVd9r2SFPSO6tewmccvADU3N1djKsocCPA/ecwA7rHjYPDSxre6aos
vVZ2PPGcA70oeCnf8HiHz+refuOMqpDpqCElEQkkQkSGJAQhY06SJSlRA5KCOFMoSK3lF4K90lb1
VgiJbDk0bI4cEUHaAjgwR2ZCFaJCAkDt2SNzhWtuRhZSACp2KSQDSci4wwkghVSnc4aSpFSAQsZQ
QY8hOieTU5DVWlvtQJKQgxSERM4+1C9uaHd0zp39NNdN5JB6Y0ui1uFeW2ZyeYN1nh7W9OkLaR8y
tLaGoXxgVDzuvRuhweFxvlJKtIqP9vvfLCc1kt3NSi88806QM9ktHNZZKj/rw+HBydWojqVDSsUO
Hz2rFsK5mag6r3G80xDhuXwY609C4RdNSM7nDMeJsl16WhexfD6sydH+XokCuWxax3ah2OSZ2ZxB
4mi3ZAfy0yldVLbTeT/v7djhPFa2Yv4XTUovZPXS9maJf5GfSeseUB1QjgOXQNBg519DCZW2nu5u
Fzoom0dr2RCCXS5qcf9gc7uX4lpl+1mgtL3Aq43u8Chihmiw7e+35b4+H6GTwkYHoFpsz8Z6zwvT
AQ2qBQn+ZrPZr5WCSQJCe2+9KeikVr9h1L/XUu3u8HlHy/iULGL3UWNE1Wr93VDnxdYBAR4srWSr
24Uu0EnxZhb3tw8EsKP5ldzo+LsrSYP1n/fTGah8G4l3WoOdHkv3a/UeK/qiKhYIXaAq8J8mJ9Fe
v3d3jj0Q0dD2X+0Ly92tBxpcUFDZr96ODzYe0bVgrLi9815t605U0zmahsao/93F5VChEDSC8skn
rblLYnu9/MG1weHmb2yC+h5myTB01A1VmtC2nj24lNO2f9ycjbeftDLXp2r37UjcpwJltPndSo4V
HhbyRv1v++YtvfR924w+/KxzcWHweAvf0z7d19bMyoPiMGlVHqUEgVXskKD6Yzl9w1+6z2JJpmvI
DN2pFujGIipyy4eKOcti8en4jBlu7jV+m48Lg+8l8gL12ad7tXCzwqbKFfNALvlBUirS7jdvzxsD
9F2/tQQxqtaG1d3u795JQX7j8e78yIE/MgLmm+u1OhduRsOowuO9PEoZoWdlTcLs2o1QtQtlASgZ
6u/Pc0kx2i2L44OF23NmeyGSrBzIPyzFaamRw4PDxbW80cpsPFnTmFP7xs6ZvbnqP25BVWREe6j/
eiqkOU2A60UVp6R4SSLyQDpbY62I318ut+q8iie9xqwg0LIJWTZ6kJ09ScUOYd4kAsMfDQ4zKTFC
c3ExhyfPuwO70uArF0300YNK3XTQoaAJPJyIGNFUQHfSNReVIVDbasYEJRZnQma62lFsBIiiZDFs
DVv2iZVZTmpTUW7vtH1XcybG+kapbGUuJrVkYH+nGlEyK6mdVgVTizkfz7Ta6E8kAno26rUinoqc
gVTNGxHT+NTl5v2vzEtrS/VO73MnKekCAXgyYRxbMpGZ/uRk9jg1YyifM6esoyQtHWHoD/VItEU4
rgNEM3qvlVBthI0SGHNGDaaMCSTtzXuHutHqhEeCIDxlIDPBcmqSHGx+cWj4Gp3okLrBSBCQJand
FuGYARAMysOuPxpC1DPhUc10XahyqZIymtAZ97dHUtnpZefiqWj47IYlkXrlQJhB5jertfLzH4+i
gcSfUgplmFT5l5LztRrPLoWxGOkuz6hUrgyIKuW7QJfKEYboWjZnlgWmT2Nk2wIHzahiREdBABxs
b3T/ksb21wUEUNsgc6sjwrCw3f9zmre/3AWN9yzHHlKa1LdGnDEhOe8PJZDdsVjA1JAkgmgJdwxQ
9UVFhpJIae923a6KjE8fbuc0vbd3GE9ip1rPpVLlYu9uRDPTcWxXQkFNyRGfe1gPXMuzRG2DJcID
hRLQod+IclVWncAA0JPhnWcwhSdbEEmYun2cgG6xESR1yqjbITSUUE2xmLMPdNVJkqqZbrFEoFGz
Zi/l7EODMJSAk4Oc2XrBQlHfybNRjJUaESsGJ3uzZvNpPZSIVLFVCVOp6nMKnirJ3k4a9Zro8ymz
exkVjKXKw4wd21/fvzoNpW/W/7gYS9Ss6Z717WgVHt5fvDmllsfzXx3FUwl7rry5nDQsFTncz7p7
RkSoauwME7qZT4lvrKvww7fadBqDcjOIOy+aGeSoG1btOMlNAmYYMBz1N0sIqIOu7KcwIDkg4wys
Ue9JCSDpD+7d95kHH0evriU2vhxdHH2xeXk1F9zR9EDpXiOXCZWNUiFa3ThJqzhATaUfxgCQ+2Vz
ZzppOCnU8SKBcV2Kh+vawH/3xrSZnd397B5rz3ww7bMef/5PgNClaU2tDM1E4jMRk83t1ebTmjNZ
GPm55/cOrsyq4YRJIoaGfhM2vr5PIrJ22cAL13aPo6Zc8HONxRcyu60bqxEEc7lY/kgzkk7/wVDn
rv0ZSPRdLLY/4r4EIujTv3+8sQNSLl6Lvosbn/5dUGo1Tx8+KuyCFNdvBvT0ncI/1gNs3k+oQKS5
jSCCf7lQ/vjKakx7mVFBS63gbktMTS/NhVhsaXjUhezSlaiPa0cdFptdiDGFBCN5azmR0HC+n76R
1gPLImtq8ZV+cyoavAhpEzB5uTvDcYbpRx2M5lanNJ5/P9LmqZDOMxyD+fePZdyHSFp8ZXQkQhfi
3fl44O6FIENzMWn6VCzpyStQFKHFaD8fCa8a4bY0s5fTvnmuVXo8Ob8QglU91BBm6uqSj0dvh/bt
ZNzgCYOyv1oKaBBcTkV11JPXeD0R8uqg0wE4/fawZ4VMVZgJwBoOI5pTdHodw2+qnKlyLkoC7qQx
5VRVYYhJOdLcvtObRAFBdDsYDLg8YmBHNImIUrUu0gElEdktNE3V0XrXI2ozNz3QqMVMvwosIhi1
yQghcQJqD3S/4aQlq4lG2IkzGg17Qb/TiqNQ+doZE9WWYmioVtqdxcckhXBrqRMWUnO7aGEzzmh8
xeM086ezpzPWOmXJGx7GIzcJGzl3tydBmjNFTLIS0AgZd8rE6SwyfiAbmNtBA8EIQHfHL1swdF5L
xaCNBRWcu6lq8lZBtUleMzOp4tvppw3lr9Krq16b9SfpFeazIv98Or2BO22DXqe33su8mc67VvSm
1PNpXK7P0Lkvx+Om5+nzaazRBFBd/le2PPv79FbpJ/h0kmXyguXce7NfkibvUc+7szursffr1Wu8
01Fs8mFy5cuaPMHxpmvVn3nb+sZlE148/+L0f5/OevH/kv4Nm/utncqHOQMAAAAASUVORK5CYII=
B64
  base64 -d > "$KDIR/copy.png" <<'B64'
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
B64
  base64 -d > "$KDIR/noshow.png" <<'B64'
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
B64
  base64 -d > "$KDIR/gotit.png" <<'B64'
iVBORw0KGgoAAAANSUhEUgAAAFAAAAAoCAAAAABMCyLdAAABCGlDQ1BJQ0MgUHJvZmlsZQAAeJx9
kK1Ow1AYhp8DS/gJBMEEAnHExAxkIAhiaogGRwok61DtWVeztc1pCTcADoHFkRnuYLsF3EhIECgu
YSEBTU4bcmbKq568ecT7fSBeAGotGMW5dp2O7Ho9ufKJQFDEV1lKdQT8vJfu294/XlXW+mGmgDnQ
0F2vB6IO1KOSm4aDktuGb/I0B3FmWF+4JyD6QDNa4GCBVaqNfw+0R8NrZXezEcaX58AqsEuGi0PH
3F8qyRiOv2H5wXbBI0zvYOfDdo0n2LqFycx29iepr/2iqgFLgwF8PcOmB9uvsH7194iKbbLY5pCQ
EDEkRHJKjGIfySEtDjj6BabWPz+CHaivAAAEKklEQVR4Xt1WS08jRxCu6pnxC7+Wx5I1ZjEKEiKR
dkWSjZQcIkXKNafc8itzyjFRcstG2YgsYvNg4wQwBmwwGHvGnpmuinp6XsaGA+KUQlj2zPTXX331
VfXgV/CwIR4WDv7fgDxTrXtqqMDwIQEVGM5EvCdDuCVhAPN226BaFXzoQCQEFinpUD1wQ8o7AIMn
U48zq18Uwc+uyV2AtwWH2mnEm7j30BARpzONI0k5yEFlFVZPZ4yMwR3WNgnIqZ8RZOCf4E5INQZE
JIBsKYOe7ZBazqJYsMgekDlnCMEBtBwNVJWsCjiDbD6jqCpZPcdVewcsY0BmAKu6UTWuD1qej8CG
VV8pD0/33WJjLqOZsX1mMwIXN6nzdqFWMjjg5fYPe9IIlU0YgjH/fOtxDri7/3PHhrnVF0+rphyc
vB59vDynnmaAk90jSQCLnzt7hxvbyyYIYMbrA7unHTbhQy5uba/2O17xcX64O6Las20Y9AulZ9Qe
mDauVOC0RxdDUrbJPR2cCKdnisoaXB3S8GqcVCmV8vynjd4Pv/UbX2x+0jsWWy9Kv778Y+3Dz97n
b8fAX37gfrfje2MZyI/AvLNnic2vee8bV3ouiMhMESBCYbk23N+7kAevZc7PVZ7kWr83nX8ztXeW
ivYQxkSjviQKsAIBJLtsM/nDMesrOiJAxvJ8/rJ97pLf9Eq97HIVW+1LGp4eLZYfnXtACL4rdSlV
CwKwDyxBsOer0sSNY8b1zpWFfU1omO1ToOpSwes6TIZ/7uSXWspryi+BpwPfBX5R6TMFX+OGMaO5
hpYFUmJ9vZ5BfnVhCXLV1r5LaArlUQ2h/olV5kHQVOslGmKwdWGhVilkTy6J0DCQURgIklIaxU2j
e2ZqRMQagu9zJov2ed6oVopiJI28hQAiZ0rHZ1STKo4gfx1TQzYaDgiXHVleNLq7P/51zTg67pu1
khCUf1IYta8Rg0JOrZ4RIUNkHHYusvWN7thHg/xxp7tWawyGufVV6HbHmOKkYZOPGxECMsDo7M+t
d6nZza2XpTceHa01Pnp0vNSotw6upAJU81VTDGdCIOEU6WR8iYvvB+89rfsic/l3c8xvmOefb2Wp
+cuOB8xSYuhfZCAi7TxmNVMmImk9cA8zTq1k+oOzt22J52/MlYWs12/tHZEA/MfyOzKsLFz9NGpK
hdR7RQf6alKw6GVJzxOrkrEd1epqdytfGTqjcOKyGnBCZyiF8nhkmsmhnz6kGFBeCZKh4kiOJwlF
1BPaKypTIyr4jAMkDahUoqSASri4MaPKputw90GfyKt7M5og2oFhB6vd1F9UiRlHaZp0eDtaEZ5L
Ua8lfKLhrPO/wTMNmDpv495PYoJNNK1SLxZhiHgLnUi4LCY7EfFLyQxDpwAnMEJqs7s2ujpDujTg
w8Y9XkXujgcH/A8HGRTqmSsvsgAAAABJRU5ErkJggg==
B64
  base64 -d > "$KDIR/oldapp.png" <<'B64'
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
B64
}

find_btn() { SU="$SU" python "$KDIR/find.py" - "$@" 2>>"$LOG"; }
watch_btn() { local t=$1; shift; SU="$SU" python "$KDIR/find.py" --watch "$t" "$@" 2>>"$LOG"; }

tap_btn() { local x y; read -r _ x y _ <<< "$1"; rsu "input tap $x $y" >/dev/null; }

# chờ nút hiện ra rồi bấm: wait_tap <số giây> <tên nút>
wait_tap() {
  local end=$((SECONDS + $1)) r left
  while (( (left = end - SECONDS) > 0 )); do
    r=$(watch_btn "$left" oldapp noshow gotit "$2") || return 1
    tap_btn "$r"
    [[ "$r" == "$2 "* ]] && return 0
    say "Đã tắt bảng thông báo."; sleep 1
  done
  return 1
}

dismiss_dialogs() {          # tắt các bảng thông báo trong <số giây>
  local end=$((SECONDS + $1)) r left
  while (( (left = end - SECONDS) > 0 )); do
    r=$(watch_btn "$left" oldapp noshow gotit) || return 0
    tap_btn "$r"; sleep 1
  done
}

quiet_system() {            # tắt hẳn bảng xanh "Viewing full screen" (khỏi phải bấm GOT IT)
  rsu "settings put secure immersive_mode_confirmations confirmed" >/dev/null
}

screen_size() {              # SW x SH khi máy nằm ngang
  local s a b
  s=$(rsu "wm size" | grep -oE '[0-9]+x[0-9]+' | tail -1)
  a=${s%x*}; b=${s#*x}
  : "${a:=1280}" "${b:=720}"
  SW=$(( a > b ? a : b )); SH=$(( a > b ? b : a ))
}

# vị trí cửa sổ nổi của clone (App Cloner), chỉ ghi khi app đang tắt: pkg L T R B
set_window() {
  local f="/data/data/$1/shared_prefs/$1_preferences.xml" tmp="$WORK/window.xml" k="app_cloner_current_window_"
  rsu "cat '$f'" > "$tmp"
  grep -q '<map' "$tmp" || return 1
  sed -i -e 's#<map */>#<map>\n</map>#' -e "/name=\"$k\(left\|top\|right\|bottom\)\"/d" \
    -e "s#</map>#<int name=\"${k}left\" value=\"$2\" />\n<int name=\"${k}top\" value=\"$3\" />\n<int name=\"${k}right\" value=\"$4\" />\n<int name=\"${k}bottom\" value=\"$5\" />\n</map>#" "$tmp"
  grep -q "${k}left" "$tmp" && rsu "cat '$tmp' > '$f'" >/dev/null    # ghi đè nội dung, giữ nguyên chủ file
}

resize_task() {              # dự phòng: chỉnh cửa sổ đang mở
  local tid
  tid=$(rsu "am stack list" | grep -m1 "taskId=[0-9]*: $1/" | sed -n 's/.*taskId=\([0-9]*\).*/\1/p')
  [[ -n "$tid" ]] && rsu "am task resize $tid $2 $3 $4 $5" >/dev/null
}

# open_game <pkg> <id game> [L T R B]
open_game() {
  rsu "am force-stop '$1'" >/dev/null; sleep 1
  [[ -n "${3:-}" ]] && set_window "$1" "$3" "$4" "$5" "$6"
  local act=$(rsu "cmd package resolve-activity --brief '$1' | tail -n 1" | tr -d '\r')
  rsu "am start -n '$act'" >/dev/null; sleep 6
  dismiss_dialogs 6
  rsu "am start -a android.intent.action.VIEW -d 'roblox://placeId=$2' -p '$1'" >/dev/null
}

open_center() {              # một cửa sổ ở giữa, đúng cỡ để dò nút
  screen_size
  open_game "$1" "$PLACE_ID" $((SW*20/100)) $((SH*147/1000)) $((SW*80/100)) $((SH*80/100))
}

# tất cả clone vào game đã chọn, xếp 4 góc (hơn 4 thì chồng lại từ góc đầu)
join_all() {
  [[ -f "$ANSWERS" ]] && source "$ANSWERS"
  GAME_ID=${PICKED_GAME:-${GAME_ID:-}}
  [[ -n "$GAME_ID" ]] || return 0
  [[ -s "$PKG_LIST" ]] || { warn "Chưa có danh sách clone, chạy full một lần trước."; return 1; }
  step "Vào game · xếp 4 góc"
  quiet_system
  local pkgs=() p i=0 l t r b top=$TOP midx midy
  mapfile -t pkgs < <(awk '{print $2}' "$PKG_LIST")
  screen_size; midx=$((SW/2)); midy=$(( top + (SH-top)/2 ))
  for p in "${pkgs[@]}"; do rsu "am force-stop '$p'" >/dev/null; done
  for p in "${pkgs[@]}"; do
    case $((i % 4)) in
      0) l=0;     t=$top;  r=$midx; b=$midy ;;
      1) l=$midx; t=$top;  r=$SW;   b=$midy ;;
      2) l=0;     t=$midy; r=$midx; b=$SH ;;
      3) l=$midx; t=$midy; r=$SW;   b=$SH ;;
    esac
    say "Clone $((i+1)): vào game $GAME_ID..."
    open_game "$p" "$GAME_ID" $l $t $r $b
    resize_task "$p" $l $t $r $b
    dismiss_dialogs 15
    i=$((i+1))
  done
  say "Đã mở $i clone."
}

KEY_SAVE="/sdcard/Download/delta_key.txt"
KEY_STORE="$HOME/setup-clone/key_store.txt"       # "KEY giờ_lấy(epoch)"
KEY_LIFE=$((23 * 3600))                           # key Delta sống 24h, dùng tối đa 23h
GH_KEY_PATH="key.txt"                             # file lưu key chung trên GitHub
GH_TOKEN_FILE="$HOME/setup-clone/gh_token"        # token GitHub: chỉ nằm trên máy, không đưa lên git

key_fresh() {                 # $1 = "KEY epoch"; in KEY nếu còn hạn
  local k t; read -r k t <<< "$1"
  [[ "$k" =~ ^[A-Za-z]+_[A-Za-z0-9]{16,}$ && "$t" =~ ^[0-9]+$ ]] || return 1
  (( $(date +%s) - t < KEY_LIFE )) || return 1
  printf '%s' "$k"
}

# ---- Key chung giữa các máy qua JSONBlob (không cần tài khoản/token) ----
BLOB_API="https://jsonblob.com/api/jsonBlob"
KEY_BLOB_DEFAULT=""                               # điền sẵn mã blob ở đây để máy nào chạy tool cũng tự dùng chung key
BLOB_FILE="$HOME/setup-clone/blob_id.txt"

blob_id() {
  local i="${KEY_BLOB_ID:-}"
  [[ -z "$i" && -s "$BLOB_FILE" ]] && i=$(tr -d ' \r\n' < "$BLOB_FILE")
  [[ -z "$i" ]] && i="$KEY_BLOB_DEFAULT"
  printf '%s' "$i"
}

blob_read() {                 # in "KEY epoch" nếu đọc được
  local id body k t; id=$(blob_id); [[ -n "$id" ]] || return 1
  body=$(curl -fsL -m 15 -H "Accept: application/json" "$BLOB_API/$id" 2>/dev/null) || return 1
  k=$(grep -oE '"key" *: *"[^"]+"' <<< "$body" | head -1 | sed -E 's/.*: *"([^"]+)"/\1/')
  t=$(grep -oE '"t" *: *[0-9]+' <<< "$body" | head -1 | grep -oE '[0-9]+$')
  [[ -n "$k" && -n "$t" ]] || return 1
  printf '%s %s' "$k" "$t"
}

blob_create() {               # tạo blob mới, in mã ra stdout
  local hdr id body="${1:-}"
  [[ -n "$body" ]] || body='{"key":"","t":0}'
  hdr=$(curl -si -m 20 -X POST -H "Content-Type: application/json" -H "Accept: application/json" -d "$body" "$BLOB_API" 2>/dev/null)
  id=$(grep -ioE '^location: *[^ ]+' <<< "$hdr" | head -1 | tr -d '\r' | sed -E 's#.*/##')
  [[ -z "$id" ]] && id=$(grep -ioE '^x-jsonblob: *[^ ]+' <<< "$hdr" | head -1 | tr -d '\r' | sed -E 's/.*: *//')
  [[ -n "$id" ]] || return 1
  mkdir -p "$(dirname "$BLOB_FILE")"; echo "$id" > "$BLOB_FILE"
  printf '%s' "$id"
}

blob_write() {                # $1 = "KEY epoch": ghi đè blob; chưa có blob thì tự tạo
  local id k t body; read -r k t <<< "$1"; body="{\"key\":\"$k\",\"t\":$t}"
  id=$(blob_id)
  if [[ -z "$id" ]]; then
    id=$(blob_create "$body") || return 1
    say "Đã tạo chỗ lưu key chung. Mã: $id"
    warn "Gửi mã này cho người sửa tool để gắn sẵn vào tool, các máy khác sẽ tự dùng chung key."
    return 0
  fi
  curl -fsL -m 20 -X PUT -H "Content-Type: application/json" -H "Accept: application/json" -d "$body" "$BLOB_API/$id" -o /dev/null 2>/dev/null
}

blob_cmd() {                  # bash setuptest.sh blob [mã] : xem/tạo/đặt mã blob dùng chung
  mini "chỗ lưu key chung"
  if [[ -n "${1:-}" ]]; then mkdir -p "$(dirname "$BLOB_FILE")"; echo "$1" > "$BLOB_FILE"; say "Đã đặt mã blob: $1"; return 0; fi
  local id; id=$(blob_id)
  if [[ -z "$id" ]]; then id=$(blob_create) || { err "Không tạo được blob (kiểm tra mạng)."; return 1; }; say "Đã tạo blob mới."; fi
  say "Mã blob: $id"
  say "Máy khác dùng chung: bash ~/setup-clone/setuptest.sh blob $id"
}

cached_key() {                # key còn hạn: file trên máy, rồi JSONBlob, rồi GitHub
  local line k
  if [[ -f "$KEY_STORE" ]] && k=$(key_fresh "$(cat "$KEY_STORE")"); then printf '%s' "$k"; return 0; fi
  line=$(blob_read) && if k=$(key_fresh "$line"); then mkdir -p "$(dirname "$KEY_STORE")"; echo "$line" > "$KEY_STORE"; printf '%s' "$k"; return 0; fi
  line=$(curl -fsL -m 15 "https://raw.githubusercontent.com/$GH_USER/$GH_REPO/main/$GH_KEY_PATH?t=$(date +%s)" 2>/dev/null | head -1)
  if k=$(key_fresh "$line"); then mkdir -p "$(dirname "$KEY_STORE")"; echo "$line" > "$KEY_STORE"; printf '%s' "$k"; return 0; fi
  return 1
}

push_key() {                  # $1 = "KEY epoch": ghi đè key.txt trên GitHub (cần token)
  [[ -s "$GH_TOKEN_FILE" ]] || { warn "Chưa có token GitHub nên chưa lưu key lên git (chạy: bash ~/setup-clone/setuptest.sh token)."; return 1; }
  local tok sha body api
  tok=$(tr -d ' \r\n' < "$GH_TOKEN_FILE")
  api="https://api.github.com/repos/$GH_USER/$GH_REPO/contents/$GH_KEY_PATH"
  sha=$(curl -fsL -m 20 -H "Authorization: Bearer $tok" -H "Accept: application/vnd.github+json" "$api" 2>/dev/null \
        | python -c 'import sys,json
try: print(json.load(sys.stdin).get("sha",""))
except Exception: print("")')
  body=$(python - "$1" "$sha" <<'PYB'
import sys, json, base64
line, sha = sys.argv[1], sys.argv[2]
d = {"message": "update key", "content": base64.b64encode((line + "\n").encode()).decode()}
if sha: d["sha"] = sha
print(json.dumps(d))
PYB
)
  if curl -fsL -m 20 -X PUT -H "Authorization: Bearer $tok" -H "Accept: application/vnd.github+json" -d "$body" "$api" -o /dev/null 2>/dev/null; then
    say "Đã lưu key lên GitHub."
  else
    warn "Không lưu được key lên GitHub (kiểm tra token có quyền ghi nội dung repo)."; return 1
  fi
}

share_key() {                 # lưu key chung cho các máy khác: JSONBlob (không token), thêm GitHub nếu có token
  local ok=0
  if blob_write "$1"; then ok=1; say "Đã lưu key chung (máy khác dùng lại được, khỏi Get)."; fi
  if [[ -s "$GH_TOKEN_FILE" ]] && push_key "$1"; then ok=1; fi
  (( ok )) || warn "Chưa lưu được key chung, key vẫn dùng được trên máy này."
}

save_key() {                  # key vừa nhập thành công: lưu máy + lưu chung
  local line="$1 $(date +%s)"
  mkdir -p "$(dirname "$KEY_STORE")"; echo "$line" > "$KEY_STORE"; echo "$1" > "$KEY_SAVE"
  share_key "$line"
}

set_token() {                 # bash setuptest.sh token
  mini "lưu token GitHub"
  say "Token cần quyền Contents: Read and write cho repo $GH_USER/$GH_REPO. Chỉ lưu trên máy này."
  prompt "Dán token (ẩn, Enter để xong)"; local t; read -rs t </dev/tty; echo
  [[ -n "$t" ]] || { warn "Chưa nhập gì."; return 1; }
  mkdir -p "$(dirname "$GH_TOKEN_FILE")"; printf '%s' "$t" > "$GH_TOKEN_FILE"; chmod 600 "$GH_TOKEN_FILE"
  say "Đã lưu token."
}

write_cdp() {                 # script đọc key qua cổng gỡ lỗi của Chrome (chạy bằng root)
  mkdir -p "$KDIR"
  cat > "$KDIR/cdp_key.py" <<'CDPEOF'
import socket, os, sys, json, time, re, base64, struct
SOCK = os.environ.get("CDP_SOCK", "chrome_devtools_remote")
LIMIT = int(os.environ.get("CDP_LIMIT", "25"))
PAT = re.compile(r"(?:KEY|FREE|PREMIUM|TRIAL|VIP)_[A-Za-z0-9]{16,}")
JS = ('(document.body?document.body.innerText:"")+"\\n"+'
      'Array.from(document.querySelectorAll("input,textarea")).map(e=>e.value).join("\\n")')

def conn():
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(5); s.connect("\0" + SOCK); return s

def http_get(path):
    s = conn()
    s.sendall(("GET %s HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n" % path).encode())
    buf = b""
    while True:
        try: d = s.recv(65536)
        except socket.timeout: break
        if not d: break
        buf += d
    s.close()
    return buf.split(b"\r\n\r\n", 1)[1] if b"\r\n\r\n" in buf else b""

def recvn(s, n):
    b = b""
    while len(b) < n:
        d = s.recv(n - len(b))
        if not d: raise EOFError
        b += d
    return b

def ws_eval(path, expr):
    s = conn()
    k = base64.b64encode(os.urandom(16)).decode()
    s.sendall(("GET %s HTTP/1.1\r\nHost: localhost\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
               "Sec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\n\r\n" % (path, k)).encode())
    h = b""
    while b"\r\n\r\n" not in h: h += s.recv(1)
    if b" 101 " not in h.split(b"\r\n")[0]: s.close(); return ""
    p = json.dumps({"id": 1, "method": "Runtime.evaluate", "params": {"expression": expr, "returnByValue": True}}).encode()
    m = os.urandom(4); n = len(p)
    hd = b"\x81" + (bytes([0x80 | n]) if n < 126 else b"\xfe" + struct.pack(">H", n)) + m
    s.sendall(hd + bytes(c ^ m[i % 4] for i, c in enumerate(p)))
    try:
        for _ in range(50):
            b0, b1 = recvn(s, 2); ln = b1 & 0x7F
            if ln == 126: ln = struct.unpack(">H", recvn(s, 2))[0]
            elif ln == 127: ln = struct.unpack(">Q", recvn(s, 8))[0]
            d = recvn(s, ln)
            if b0 & 0x0F == 1:
                r = json.loads(d)
                if r.get("id") == 1: return (r.get("result", {}).get("result", {}).get("value")) or ""
    finally:
        s.close()
    return ""

def find_key():
    ts = json.loads(http_get("/json") or b"[]")
    pages = [t for t in ts if t.get("type") == "page" and t.get("webSocketDebuggerUrl")]
    pages.sort(key=lambda t: "platorelay" not in t.get("url", ""))
    for t in pages:
        path = "/" + t["webSocketDebuggerUrl"].split("/", 3)[3]
        m = PAT.search(ws_eval(path, JS) or "")
        if m: return m.group(0)
    return None

t0 = time.time(); ok = False; err = ""
while time.time() - t0 < LIMIT:
    try: k = find_key(); ok = True
    except Exception as e: k = None; err = str(e)
    if k: print("KEY: " + k); sys.exit(0)
    time.sleep(1)
print("KHONG doc duoc key (%s)" % (err if not ok else "trang chua co key")); sys.exit(1)
CDPEOF
}

cdp_read_key() {              # đọc key từ trang Chrome đang mở, in key ra stdout
  write_cdp
  local k
  k=$(rsu "CDP_LIMIT=${CDP_LIMIT:-25} LD_LIBRARY_PATH=$PREFIX/lib $PREFIX/bin/python3 $KDIR/cdp_key.py" | grep -oE '(KEY|FREE|PREMIUM|TRIAL|VIP)_[A-Za-z0-9]{16,}' | head -1)
  [[ -n "$k" ]] || return 1
  printf '%s' "$k"
}

read_dump_key() {            # tìm KEY_... đang hiện trên màn hình
  local ui="$WORK/ui.xml"
  : > "$ui"
  rsu "uiautomator dump '$ui'" >/dev/null
  grep -oE '(KEY|FREE|PREMIUM|TRIAL|VIP)_[A-Za-z0-9]{16,}' "$ui" | head -1
}

read_url_bar_key() {         # dự phòng: dán vào thanh địa chỉ rồi đọc lại
  local box x1 y1 x2 y2 k
  box=$(grep -oE 'resource-id="com.android.chrome:id/url_bar"[^>]*' "$WORK/ui.xml" | grep -oE 'bounds="[^"]*"' | head -1)
  [[ -n "$box" ]] || return 1
  read -r x1 y1 x2 y2 <<< "$(grep -oE '[0-9]+' <<< "$box" | tr '\n' ' ')"
  rsu "input tap $(( (x1+x2)/2 )) $(( (y1+y2)/2 ))" >/dev/null; sleep 1
  rsu "input keyevent 279" >/dev/null; sleep 1
  k=$(read_dump_key)
  rsu "input keyevent 4" >/dev/null; sleep 1
  [[ -n "$k" ]] && echo "$k"
}

# sau khi bấm Receive Key: lấy cho được key rồi mới quay lại game
# ===== BẢN LITE: đọc key thẳng từ trang Chrome, giữ game mở, kiểm tra từng giai đoạn =====
chrome_up() { [[ -n "$(rsu 'pidof com.android.chrome')" ]]; }

# Giai đoạn 1: bấm Receive Key. Chrome chưa mở nghĩa là bấm chưa ăn, bấm lại (tối đa 3 lần)
press_receive() {
  local taps=0 r i
  while (( taps < 3 )); do
    r=$(watch_btn 120 oldapp noshow gotit receive) || return 1
    tap_btn "$r"
    if [[ "$r" != receive* ]]; then say "Đã tắt bảng thông báo."; sleep 1; continue; fi
    taps=$((taps + 1))
    for i in {1..16}; do chrome_up && return 0; sleep 0.5; done
    (( taps < 3 )) && warn "Chưa sang Chrome, bấm Receive Key lại ($taps/3)"
  done
  return 1
}

# Giai đoạn 2: đọc key trên trang Chrome. Chỉ khi không đọc được mới bấm Copy (dự phòng)
read_key_chrome() {
  local start=$SECONDS r tapped=0
  DKEY=""
  while (( SECONDS - start < 90 )); do
    DKEY=$(CDP_LIMIT=2 cdp_read_key) || DKEY=""                       # đọc nội dung trang qua cổng gỡ lỗi
    [[ -z "$DKEY" ]] && DKEY=$(read_dump_key)                          # không được thì đọc chữ trên màn hình
    [[ -z "$DKEY" ]] && (( tapped )) && DKEY=$(read_url_bar_key)
    if [[ -n "$DKEY" ]]; then echo "$DKEY" > "$KEY_SAVE"; say "Đã đọc key: ${DKEY:0:9}..."; return 0; fi
    if (( tapped && SECONDS - tapped > 30 )); then warn "Đã bấm Copy nhưng không đọc được key, thử dán từ bộ nhớ."; return 0; fi
    if r=$(find_btn oldapp noshow gotit nologin copy); then
      case $r in
        nologin*) tap_btn "$r"; say "Đã bỏ qua đăng nhập Chrome."; sleep 2 ;;
        copy*) if (( ! tapped && SECONDS - start >= 40 )); then tap_btn "$r"; tapped=$SECONDS; say "Không đọc được key, bấm Copy (cách cuối)."; sleep 1; fi ;;
        *) tap_btn "$r" ;;
      esac
    fi
  done
  return 1
}

type_slow() {                 # gõ theo cụm cho nhanh: type_slow "chuỗi" [số chữ mỗi lần gõ]
  local t="$1" n="${2:-3}" i ch s=""
  for ((i = 0; i < ${#t}; i += n)); do
    ch="${t:i:n}"; ch=${ch// /%s}
    s+="input text '$ch'; "
  done
  rsu "$s" >/dev/null
}

clear_field() { rsu "input keyevent 123 $(printf '67 %.0s' {1..45})" >/dev/null; }

type_key() {
  local k="$DKEY"
  if [[ -z "$k" ]]; then rsu "input keyevent 279" >/dev/null; return; fi    # dán từ bộ nhớ tạm
  type_slow "$k" 5
}

# chờ tối đa $1 giây; trả 0 khi bảng nhập key đã biến mất (key được nhận, game sang giao diện khác)
panel_gone() {
  local end=$((SECONDS + $1)) gone=0
  while (( SECONDS < end )); do
    if find_btn receive cont keybox >/dev/null; then gone=0; else gone=$((gone + 1)); (( gone >= 2 )) && return 0; fi
    sleep 0.5
  done
  return 1
}

# Ngay khi bảng key hiện ra (trước mọi việc kiểm tra/lấy key): gõ chữ ký, đợi 3s, xóa hết
intro_sign() {
  wait_tap 120 keybox || return 1
  say "tool by: kien_zc"
  type_slow "tool by: kien_zc" 4; sleep 3
  clear_field; sleep 1
}

# Giai đoạn 3: gõ key thật rồi bấm Continue.
# Qua 8 giây bảng vẫn còn thì coi như key chưa được nhận.
enter_key() {
  local a tries=${ENTER_TRIES:-3}
  wait_tap 10 keybox || { say "Mở lại game để nhập key..."; open_center "$1"; wait_tap 120 keybox || return 1; }
  for ((a = 1; a <= tries; a++)); do
    if (( a > 1 )); then
      wait_tap 20 keybox || return 1
      clear_field
    fi
    sleep 1
    type_key; sleep 1
    rsu "input keyevent 66" >/dev/null; sleep 1
    if ! wait_tap 20 cont; then panel_gone 3 && return 0; return 1; fi
    panel_gone 8 && return 0
    (( a < tries )) && warn "Key chưa được nhận sau 8 giây, nhập lại ($a/$tries)"
  done
  return 1
}

close_all() {
  local p
  rsu "am force-stop com.android.chrome" >/dev/null
  rsu "am force-stop '$1'" >/dev/null
  [[ -f "$PKG_LIST" ]] && while read -r _ p; do rsu "am force-stop '$p'" >/dev/null; done < "$PKG_LIST"
}

fail_key() {
  rsu "screencap -p /sdcard/Download/getkey.png" >/dev/null
  err "$1 (xem /sdcard/Download/getkey.png)"
  rsu "am start -n com.termux/.app.TermuxActivity" >/dev/null
  return 1
}

getkey_run() {
  step "Lấy key Delta"
  find_su || { err "Không có root."; return 1; }
  termux-wake-lock >/dev/null 2>&1 || true
  ensure_english
  quiet_system
  auto_yes
  python -c 'import numpy, PIL' >/dev/null 2>&1 || {
    say "Cài thư viện dò ảnh..."; mkdir -p "$WORK"; pkg install -y python python-numpy python-pillow >>"$LOG" 2>&1; }
  python -c 'import numpy, PIL' >/dev/null 2>&1 || { err "Không cài được numpy/pillow, xem $LOG"; return 1; }
  write_assets

  local pkg="" try got=0 done_key=0
  [[ -f "$PKG_LIST" ]] && pkg=$(awk '$1=="delta"{print $2; exit}' "$PKG_LIST")
  if [[ -z "$pkg" ]]; then
    rsu "pm list packages" | grep -iE 'roblox|delta' | sed 's/^package://'
    prompt "Nhập package clone Delta muốn dùng"; read -r pkg </dev/tty
  fi
  [[ -n "$pkg" ]] || { err "Không có clone Delta."; return 1; }

  rsu "am force-stop com.android.chrome" >/dev/null
  # Mở game, gõ chữ ký ngay khi bảng key hiện ra, rồi mới kiểm tra key cũ hoặc bấm Get Key
  info "Mở game"; say "Vào game $PLACE_ID..."
  open_center "$pkg"
  intro_sign || warn "Chưa thấy bảng nhập key, thử tiếp."
  if DKEY=$(cached_key); then
    info "Dùng lại key còn hạn: ${DKEY:0:9}..."
    if ENTER_TRIES=1 enter_key "$pkg"; then done_key=1; say "Key cũ dùng được, đã sang giao diện game."
    else warn "Key cũ không phản hồi sau 8 giây, bấm Get Key lấy key mới."; rm -f "$KEY_STORE"; fi
  fi
  if (( ! done_key )); then
    for try in 1 2; do
      info "Giai đoạn 1/3 · Receive Key (lần $try)"
      if (( try > 1 )); then say "Vào lại game..."; open_center "$pkg"; intro_sign || true; fi
      press_receive || { warn "Chưa bấm được Receive Key."; rsu "am force-stop com.android.chrome" >/dev/null; continue; }
      info "Giai đoạn 2/3 · Đọc key"
      if read_key_chrome; then got=1; break; fi
      rsu "am force-stop com.android.chrome" >/dev/null
    done
    (( got )) || { fail_key "Không lấy được key (không thấy Receive Key hoặc key)"; return 1; }
    rsu "am force-stop com.android.chrome" >/dev/null       # chỉ đóng Chrome, game vẫn mở sẵn
    info "Giai đoạn 3/3 · Nhập key"
    enter_key "$pkg" || { fail_key "Không nhập được key (ô key hoặc nút Continue)"; return 1; }
    save_key "$DKEY"
  fi
  close_all "$pkg"
  KEY_MSG="Key Delta: đã nhập"; say "Xong, đã nhập key."
  join_all
}

main() {
  fix_tty; banner; STEP_T=7
  step "Kiểm tra máy"
  mkdir -p "$WORK"; chmod 777 "$WORK"; : > "$LOG"; termux-wake-lock >/dev/null 2>&1 || true
  SU=""; for p in su /system/xbin/su /system/bin/su /sbin/su /su/bin/su; do if command -v "$p" >/dev/null 2>&1; then SU="$p"; break; fi; done
  if [[ -z "$SU" ]] || ! "$SU" -c id </dev/null 2>/dev/null | grep -q 'uid=0'; then err "Không có root."; return 1; fi
  say "Đã có root."
  ensure_english
  
  SIZE=$(rsu "wm size" | grep -i physical | grep -oE '[0-9]+x[0-9]+' | head -1); [[ -z "$SIZE" ]] && SIZE=$(rsu "wm size" | grep -oE '[0-9]+x[0-9]+' | head -1)
  if [[ -n "$SIZE" ]]; then W=${SIZE%x*}; H=${SIZE#*x}; SMALL=$(( W < H ? W : H )); DPI=$(( SMALL * 160 / TARGET_SW )); rsu "wm density $DPI" >/dev/null; say "Đã chỉnh DPI $DPI."; fi
  
  step "Câu hỏi cài đặt"
  collect_answers
  step "Chuẩn bị thư viện"
  auto_yes
  setup_termux_packages || return 1

  TOTAL=$((DELTA_COUNT + ARCEUS_QT_COUNT + ARCEUS_VNG_COUNT)); (( TOTAL == 0 )) && { err "Chưa chọn APK."; return 1; }
  
  step "Tải và cài clone"
  QB_MSG="QuickBubble: chưa cài"; qb="$WORK/QuickBubble.apk"
  printf ' %s›%s QuickBubble  ' "$C_CYN" "$RST"
  download_one "qb" "$qb" "$BASE_URL/QuickBubble.apk" "QuickBubble.apk"
  if [ $? -eq 0 ] && [ -s "$qb" ]; then 
    if install_apk "$qb" "QuickBubble"; then okm "đã cài"; QB_MSG="QuickBubble: đã cài"; else badm "lỗi cài"; QB_MSG="QuickBubble: lỗi cài"; fi
  else badm "lỗi tải"; QB_MSG="QuickBubble: lỗi tải"; fi
  rm -f "$qb"
  
  OK_LIST=(); FAIL_LIST=(); declare -A PKG_MAP=(); declare -A TYPE_MAP=(); declare -A DB_MAP=(); APK_IDS=(); APK_TYPES=(); APK_FILES=()
  id=1
  for ((n=1; n<=DELTA_COUNT; n++)); do APK_IDS+=("$id"); APK_TYPES+=("delta"); APK_FILES+=("${n}.apk"); id=$((id+1)); done
  for ((n=1; n<=ARCEUS_QT_COUNT; n++)); do APK_IDS+=("$id"); APK_TYPES+=("arceus_qt"); APK_FILES+=("${n}qt.apk"); id=$((id+1)); done
  for ((n=1; n<=ARCEUS_VNG_COUNT; n++)); do APK_IDS+=("$id"); APK_TYPES+=("arceus_vng"); APK_FILES+=("${n}vng.apk"); id=$((id+1)); done
  
  info "Tải $TOTAL APK song song..."; pids=()
  for idx in "${!APK_IDS[@]}"; do
    id="${APK_IDS[$idx]}"; filename="${APK_FILES[$idx]}"; ( download_one "$id" "$WORK/$id.apk" "$BASE_URL/$filename" "$filename" ) & pids+=("$!")
    if ((${#pids[@]} >= 3)); then wait "${pids[0]}" || true; pids=("${pids[@]:1}"); fi
  done; for pid in "${pids[@]}"; do wait "$pid" || true; done
  
  info "Bắt đầu cài đặt..."
  for idx in "${!APK_IDS[@]}"; do
    id="${APK_IDS[$idx]}"; type="${APK_TYPES[$idx]}"; filename="${APK_FILES[$idx]}"; f="$WORK/$id.apk"
    printf ' %s›%s Clone %s · %s  ' "$C_CYN" "$RST" "$id" "$type"
    
    if [ ! -s "$f" ]; then badm "lỗi tải"; FAIL_LIST+=("$id/$type tải lỗi"); continue; fi
    
    before=$(rsu "pm list packages" | tr -d '\r' | sort)
    
    if install_apk "$f" "$id"; then
      pkgname=$(aapt dump badging "$f" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -1)
      if [[ -z "$pkgname" ]]; then 
        sleep 2
        after=$(rsu "pm list packages" | tr -d '\r' | sort)
        pkgname=$(comm -13 <(printf '%s\n' "$before") <(printf '%s\n' "$after") | sed 's/^package://' | head -1)
      fi
      if [[ -n "$pkgname" ]]; then 
        okm; echo "Clone $id package: $pkgname" >> "$LOG"; OK_LIST+=("$id"); PKG_MAP[$id]="$pkgname"; TYPE_MAP[$id]="$type"
      else 
        badm "lỗi package"; FAIL_LIST+=("$id/$type không package")
      fi
    else 
      badm "lỗi cài"; FAIL_LIST+=("$id/$type cài lỗi")
    fi
    rm -f "$f"
  done
  
  step "Cấu hình"
  DELTA_MSG="Config Banana: bỏ qua"; if [[ "$BANANA" == y ]]; then if [[ -n "$BANANA_KEY" ]]; then if make_delta_config; then DELTA_MSG="Config Banana: đã chép"; else DELTA_MSG="Config Banana: lỗi chép"; fi; else DELTA_MSG="Config Banana: thiếu key"; fi; fi
  
  add_custom_scripts
  
  LOGIN_DELTA_MSG="Login Delta: bỏ qua"
  if ((${#OK_LIST[@]})); then init_apps_data; local delta_n=0; for id in "${OK_LIST[@]}"; do [[ "${TYPE_MAP[$id]:-}" == "delta" ]] && delta_n=$((delta_n+1)); done; if (( delta_n > 0 )); then inject_cookies_for_delta; fi; fi
  
  mkdir -p "$(dirname "$PKG_LIST")"; : > "$PKG_LIST"
  for id in "${OK_LIST[@]}"; do echo "${TYPE_MAP[$id]} ${PKG_MAP[$id]}" >> "$PKG_LIST"; done
  KEY_MSG=''
  if grep -q '^delta ' "$PKG_LIST" && (( ${#VALID_COOKIES[@]} )); then rename_labels || true; fi
  if grep -q '^delta ' "$PKG_LIST"; then
    getkey_run || warn "Chưa lấy được key."
    [[ -n "$KEY_MSG" ]] || KEY_MSG="Key Delta: chưa lấy được"
  else STEP_T=6; find_su && write_assets && join_all; fi

  summary_card
}
case "${1:-}" in
  getkey) mini "lấy key Delta"; getkey_run ;;
  hoi)    REASK=1; main ;;
  english) mini "đổi ngôn ngữ"; SU=""; find_su && ensure_english ;;
  ten)     mini "đổi tên clone theo acc"; find_su && rename_from_file ;;
  game)   mini "chọn game"; set_game "${2:-}" && find_su && write_assets && join_all ;;
  token)  set_token ;;
  blob)   blob_cmd "${2:-}" ;;
  *)      main "$@" ;;
esac
