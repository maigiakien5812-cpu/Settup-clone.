#!/data/data/com.termux/files/usr/bin/bash
# SETUP CLONE APK - tối ưu Termux / UGPhone
# APK release: 1.apk (Delta), 1qt.apk (ArceusX QT), 1vng.apk (ArceusX VNG)
# Hỗ trợ dán cookie Roblox (chỉ Delta), thêm script tùy chỉnh (Delta & ArceusX).

GH_USER="maigiakien5812-cpu"
GH_REPO="Settup-clone."
GH_TAG="apk"

TARGET_SW=750
PACKAGES=(curl wget git python nano tsu aapt)
BASE_URL="https://github.com/${GH_USER}/${GH_REPO}/releases/download/${GH_TAG}"
WORK="$HOME/clone_apks"
TMP_ROOT="/data/local/tmp/clone_apks"
LOG="$WORK/setup.log"

BANANA_KEY="ef4d29d899ff8d487914fd0f"
CONFIG_NAME="config kaitun banana.txt"

GRN='\033[1;32m'
YLW='\033[1;33m'
RED='\033[1;31m'
RST='\033[0m'

say()  { printf "%b[+]%b %s\n" "$GRN" "$RST" "$*"; }
warn() { printf "%b[!]%b %s\n" "$YLW" "$RST" "$*"; }
err()  { printf "%b[x]%b %s\n" "$RED" "$RST" "$*"; }

rsu() { "$SU" -c "$1" </dev/null 2>&1; }

cleanup() { termux-wake-unlock >/dev/null 2>&1 || true; }
trap cleanup EXIT INT TERM

install_apk() {
  local file="$1" label="$2" out size
  out=$(rsu "cp '$file' '$TMP_ROOT/$label.apk' && chmod 644 '$TMP_ROOT/$label.apk' && pm install -r -g '$TMP_ROOT/$label.apk'")
  printf '[%s] %s\n' "$label" "$out" >> "$LOG"
  if grep -q 'Success' <<< "$out"; then
    rsu "rm -f '$TMP_ROOT/$label.apk'" >/dev/null
    return 0
  fi
  size=$(stat -c%s "$file" 2>/dev/null)
  out=$("$SU" -c "pm install -r -g -S $size" < "$file" 2>&1)
  printf '[%s - stdin] %s\n' "$label" "$out" >> "$LOG"
  rsu "rm -f '$TMP_ROOT/$label.apk'" >/dev/null
  grep -q 'Success' <<< "$out"
}

setup_termux_packages() {
  echo
  printf 'Bạn có muốn cài đặt/cập nhật các thư viện (curl, wget, python, aapt...)? (Y/n - Enter để đồng ý): '
  read -r lib_choice </dev/tty
  if [[ "$lib_choice" =~ ^[Nn]$ ]]; then
    say "Đã bỏ qua bước cài đặt thư viện. Chuyển sang bước tiếp theo."
    return 0
  fi

  local mirror
  say "Chọn mirror Termux phù hợp..."
  local mirrors=(
    "https://packages-cf.termux.dev/apt/termux-main"
    "https://mirror.freedif.org/termux/termux-main"
    "https://packages.termux.dev/apt/termux-main"
  )
  mkdir -p "$PREFIX/etc/apt/sources.list.d"
  for mirror in "${mirrors[@]}"; do
    if curl -fsIL --connect-timeout 8 --max-time 15 "$mirror/dists/stable/InRelease" >/dev/null 2>&1; then
      printf 'deb %s stable main\n' "$mirror" > "$PREFIX/etc/apt/sources.list"
      say "Mirror đang dùng: $mirror"
      break
    fi
  done

  export DEBIAN_FRONTEND=noninteractive
  say "Đang cập nhật danh sách gói..."
  pkg update -y >>"$LOG" 2>&1 || warn "pkg update gặp lỗi. Sẽ thử tiếp tục."

  local missing=() p
  for p in "${PACKAGES[@]}"; do
    dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
  done
  if ((${#missing[@]})); then
    say "Chỉ cài các gói còn thiếu: ${missing[*]}"
    pkg install -y "${missing[@]}" >>"$LOG" 2>&1 || warn "Một số gói chưa cài được."
  else
    say "Các thư viện cần thiết đã có đủ, bỏ qua cài đặt."
  fi
  command -v curl >/dev/null 2>&1 || { err "Không có curl."; return 1; }
}

make_delta_config() {
  local stage="$WORK/delta_stage" base
  rm -rf "$stage"; mkdir -p "$stage"
  local lua_file="$stage/$CONFIG_NAME"
  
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
    if rsu "test -f '$base/Delta/Autoexecute/$CONFIG_NAME' && echo OK" | grep -q OK; then
      DELTA_PATH="$base/Delta/Autoexecute/$CONFIG_NAME"
      rm -rf "$stage"; return 0
    fi
  done
  rm -rf "$stage"; return 1
}

find_arceus_autoexec() {
  local paths=(
    "/storage/emulated/0/Arceus X/Workspace/autoexec"
    "/storage/emulated/0/ArceusX/Workspace/autoexec"
    "/storage/emulated/0/Arceus X/autoexec"
    "/storage/emulated/0/ArceusX/autoexec"
    "/sdcard/Arceus X/Workspace/autoexec"
    "/sdcard/ArceusX/Workspace/autoexec"
  )
  
  local found
  found=$(find /storage/emulated/0 /sdcard -maxdepth 4 -type d -iname "autoexec" 2>/dev/null | grep -i "arceus" | head -1)
  if [ -n "$found" ]; then
    echo "$found"
    return 0
  fi
  
  for p in "${paths[@]}"; do
     if [ -d "$p" ]; then echo "$p"; return 0; fi
  done
  
  if rsu "pm list packages" | grep -qi "arceus"; then
      local def_dir="/storage/emulated/0/Arceus X/Workspace/autoexec"
      rsu "mkdir -p '$def_dir'"
      echo "$def_dir"
      return 0
  fi
  return 1
}

add_custom_scripts() {
  local count=1
  local arceus_path
  arceus_path=$(find_arceus_autoexec)

  while true; do
    echo
    printf "%b======================================================%b\n" "$YLW" "$RST"
    say "DÁN SCRIPT TÙY CHỈNH VÀO BÊN DƯỚI:"
    say " - Nếu KHÔNG MUỐN THÊM, chỉ cần ấn Enter 1 lần để bỏ qua."
    say " - Nếu CÓ DÁN, dán xong ấn Enter 3 lần liên tiếp để LƯU."
    printf "%b======================================================%b\n" "$YLW" "$RST"
    echo

    local line empty_count=0 raw_input=""
    IFS= read -r line </dev/tty || line=""
    line=$(printf '%s' "$line" | tr -d '\r')
    
    if [ -z "$line" ]; then
       break
    fi
    raw_input+="$line"$'\n'
    
    while IFS= read -r line || [ -n "$line" ]; do
      line=$(printf '%s' "$line" | tr -d '\r')
      if [ -z "$line" ]; then
        empty_count=$((empty_count+1))
        [ "$empty_count" -ge 3 ] && break
      else
        empty_count=0
      fi
      raw_input+="$line"$'\n'
    done </dev/tty

    if [ -n "$raw_input" ]; then
      local stage="$WORK/custom_script_$count.txt"
      printf '%s' "$raw_input" > "$stage"
      
      local saved_delta=0 saved_arceus=0
      
      for base in /storage/emulated/0 /sdcard; do
        if rsu "mkdir -p '$base/Delta/Autoexecute' && cp '$stage' '$base/Delta/Autoexecute/custom_$count.txt'" >>"$LOG"; then
          if rsu "test -f '$base/Delta/Autoexecute/custom_$count.txt' && echo OK" | grep -q OK; then
            say "Đã lưu script vào Delta: $base/Delta/Autoexecute/custom_$count.txt"
            saved_delta=1
            break
          fi
        fi
      done

      if [ -n "$arceus_path" ]; then
        if rsu "cp '$stage' '$arceus_path/custom_$count.txt'" >>"$LOG"; then
          say "Đã lưu script vào ArceusX: $arceus_path/custom_$count.txt"
          saved_arceus=1
        fi
      fi

      if [ "$saved_delta" -eq 0 ] && [ "$saved_arceus" -eq 0 ]; then
        warn "Không lưu được script tùy chỉnh."
      fi
      
      rm -f "$stage"
      count=$((count+1))
    fi
  done
}

ask_count() {
  local prompt="$1" value
  while true; do
    printf '%s' "$prompt"
    IFS= read -r value </dev/tty || value=""
    if [[ -z "$value" ]]; then REPLY_COUNT=0; return; fi
    if [[ "$value" =~ ^[0-9]+$ ]] && (( value <= 30 )); then
      REPLY_COUNT=$((10#$value)); return
    fi
    warn "Nhập số nguyên từ 0 đến 30, hoặc Enter để bỏ qua."
  done
}

download_one() {
  local id="$1" file="$2" url="$3" code
  code=$(curl -fLsS --retry 2 --retry-delay 2 --connect-timeout 20 --max-time 300 \
    -o "$file" -w '%{http_code}' "$url" 2>>"$LOG" || true)
  printf '%s\n' "$code" > "$WORK/$id.status"
  if [[ "$code" != "200" || ! -s "$file" ]]; then rm -f "$file"; return 1; fi
  return 0
}

check_cookie_alive() {
  local ck="$1" code
  code=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Cookie: .ROBLOSECURITY=$ck" -H "User-Agent: Mozilla/5.0" \
    --connect-timeout 10 "https://users.roblox.com/v1/users/authenticated")
  [[ "$code" == "200" ]]
}

read_cookies_interactive() {
  local line c empty_count=0 raw_input=""
  local all=()
  VALID_COOKIES=()

  echo
  printf "%b======================================================%b\n" "$YLW" "$RST"
  say "DÁN COOKIE BÊN DƯỚI:"
  say " - Dán xong ấn Enter 3 lần liên tiếp để chạy."
  say " - Nếu KHÔNG MUỐN DÁN, chỉ cần ấn Enter 1 lần để bỏ qua."
  printf "%b======================================================%b\n" "$YLW" "$RST"
  echo

  IFS= read -r line </dev/tty || line=""
  line=$(printf '%s' "$line" | tr -d '\r')
  if [ -z "$line" ]; then
     return 1 
  fi
  raw_input+="$line"$'\n'

  while IFS= read -r line || [ -n "$line" ]; do
    line=$(printf '%s' "$line" | tr -d '\r')
    if [ -z "$line" ]; then
      empty_count=$((empty_count+1))
      [ "$empty_count" -ge 3 ] && break
    else
      empty_count=0
    fi
    raw_input+="$line"$'\n'
  done </dev/tty

  raw_input=$(printf '%s' "$raw_input" | sed 's/_|WARNING/\n_|WARNING/g')

  while IFS= read -r line; do
    [ -z "$line" ] && continue
    c=$(printf '%s' "$line" | tr -cd 'A-Za-z0-9_|.:+/=-')
    if [ "${#c}" -ge 100 ]; then
      all+=("$c")
      say "Đã nhận cookie thứ ${#all[@]}"
    fi
  done <<< "$raw_input"

  if [ ${#all[@]} -eq 0 ]; then
    warn "Không có cookie nào hợp lệ."
    return 1
  fi

  echo
  say "=== CHECK SỐNG/CHẾT CỦA COOKIE ==="
  local ck
  for ck in "${all[@]}"; do
    printf "Check cookie ... "
    if check_cookie_alive "$ck"; then
      echo "SỐNG"; VALID_COOKIES+=("$ck")
    else
      echo "CHẾT (Bỏ qua)"
    fi
  done
  return 0
}
inject_cookie_db() {
  local pkg="$1" cookie="$2" i="$3"
  local dir="/data/data/$pkg" db="${DB_MAP[$i]:-}"
  local tmp="$WORK/cookies_$i.db" res uid gid

  if [ -z "$db" ] || ! rsu "[ -f '$db' ] && echo yes" | grep -q yes; then
    db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r')
  fi
  if [ -z "$db" ] || ! rsu "[ -f '$db' ] && echo yes" | grep -q yes; then
    return 2
  fi

  rsu "am force-stop '$pkg'" >/dev/null
  sleep 1
  rsu "rm -f '$db-journal' '$db-wal' '$db-shm'" >/dev/null
  
  rm -f "$tmp"
  rsu "cp '$db' '$tmp' && chown $(id -u):$(id -g) '$tmp' && chmod 600 '$tmp'" >>"$LOG"

  res=$(python -c "
import sqlite3, sys, time
db = sys.argv[1]
cookie = sys.argv[2]
con = sqlite3.connect(db)
cur = con.cursor()
cols = cur.execute('PRAGMA table_info(cookies)').fetchall()
if not cols:
    print('NOTABLE')
    sys.exit(0)
now = int((time.time() + 11644473600) * 1000000)
exp = now + 365 * 24 * 3600 * 1000000
known = {
    'creation_utc': now, 'host_key': '.roblox.com', 'name': '.ROBLOSECURITY',
    'value': cookie, 'encrypted_value': b'', 'path': '/', 'expires_utc': exp,
    'is_secure': 1, 'is_httponly': 1, 'last_access_utc': now, 'has_expires': 1,
    'is_persistent': 1, 'priority': 1, 'samesite': -1, 'source_scheme': 2,
    'source_port': 443, 'last_update_utc': now, 'top_frame_site_key': '',
    'source_type': 0, 'has_cross_site_ancestor': 0,
}
names, vals = [], []
for cid, n, t, notnull, dflt, pk in cols:
    if n in known:
        names.append(n); vals.append(known[n])
    elif notnull and dflt is None:
        names.append(n); vals.append(0 if 'INT' in (t or '').upper() else '')
cur.execute('DELETE FROM cookies WHERE name = \".ROBLOSECURITY\"')
cur.execute('INSERT INTO cookies (%s) VALUES (%s)' % (','.join(names), ','.join('?' * len(names))), vals)
con.commit()
row = cur.execute('SELECT value FROM cookies WHERE name = \".ROBLOSECURITY\"').fetchone()
print('OK' if row and row[0] == cookie else 'FAIL')
con.close()
" "$tmp" "$cookie" </dev/null 2>>"$LOG")

  if [ "$res" != "OK" ]; then rm -f "$tmp"; return 1; fi

  uid=$(rsu "stat -c %u '$dir'" | grep -oE '[0-9]+' | head -1)
  gid=$(rsu "stat -c %g '$dir'" | grep -oE '[0-9]+' | head -1)
  [ -z "$uid" ] && uid="10000"
  [ -z "$gid" ] && gid="10000"

  rsu "rm -f '$db'" >>"$LOG"
  rsu "cp '$tmp' '$db'" >>"$LOG"
  rsu "chown $uid:$gid '$db' && chmod 600 '$db'" >>"$LOG"
  rsu "restorecon '$db'" >/dev/null
  rm -f "$tmp"
  return 0
}

inject_cookies_for_delta() {
  local clones=() id ck idx=0 count_ok=0 count_fail=0 pkg

  for id in "${OK_LIST[@]}"; do
    [[ "${TYPE_MAP[$id]:-}" == "delta" ]] && clones+=("$id")
  done
  if (( ${#clones[@]} == 0 )); then return; fi

  echo
  say "=== TIẾN HÀNH DÁN COOKIE CHO DELTA (${#clones[@]} clone) ==="
  
  if ! read_cookies_interactive; then
    LOGIN_DELTA_MSG="Login Delta: bỏ qua"
    return
  fi
  
  if (( ${#VALID_COOKIES[@]} == 0 )); then
    err "Toàn bộ cookie Delta đều chết. Bỏ qua."
    return
  fi

  say "Đang ghi cookie vào clone..."
  for id in "${clones[@]}"; do
    if (( idx >= ${#VALID_COOKIES[@]} )); then
      warn "Clone $id: Hết cookie sống để gán."
      count_fail=$((count_fail+1)); continue
    fi
    pkg="${PKG_MAP[$id]:-}"
    ck="${VALID_COOKIES[$idx]}"
    idx=$((idx+1))
    printf '[Clone %s - Delta] Ghi cookie... ' "$id"
    inject_cookie_db "$pkg" "$ck" "$id"; rc=$?
    case $rc in
      0) echo "OK"; count_ok=$((count_ok+1)) ;;
      2) echo "Không thấy DB"; count_fail=$((count_fail+1)) ;;
      *) echo "Lỗi ghi"; count_fail=$((count_fail+1)) ;;
    esac
  done

  LOGIN_DELTA_MSG="Login Delta: $count_ok/${#clones[@]} clone"
}

init_apps_data() {
  local id pkg db act wait_time
  say "Khởi tạo dữ liệu từng clone..."
  OLD_ROT=$(rsu "settings get system user_rotation" | tr -d '\r\n')
  OLD_ACCEL=$(rsu "settings get system accelerometer_rotation" | tr -d '\r\n')
  [[ -z "$OLD_ROT" || "$OLD_ROT" == "null" ]] && OLD_ROT=0
  [[ -z "$OLD_ACCEL" || "$OLD_ACCEL" == "null" ]] && OLD_ACCEL=1

  rsu "settings put system accelerometer_rotation 0" >/dev/null
  rsu "settings put system user_rotation 0" >/dev/null

  for id in "${OK_LIST[@]}"; do
    pkg="${PKG_MAP[$id]:-}"
    [[ -z "$pkg" ]] && continue

    db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r')
    if [[ -n "$db" ]]; then
      say "Clone $id ($pkg): Đã có data sẵn."
      DB_MAP[$id]="$db"; continue
    fi

    printf '[Clone %s - %s] Mở app tạo dữ liệu... ' "$id" "${TYPE_MAP[$id]}"
    act=$(rsu "cmd package resolve-activity --brief '$pkg' 2>/dev/null | tail -n 1" | tr -d '\r')
    if [[ "$act" == *"/"* ]]; then
      rsu "am start -n '$act'" >/dev/null
    else
      rsu "monkey -p '$pkg' -c android.intent.category.LAUNCHER 1" >/dev/null
    fi

    wait_time=0
    while (( wait_time < 15 )); do
      sleep 1; wait_time=$((wait_time+1))
      db=$(rsu "find /data/data/$pkg /data/user/0/$pkg -type f -name Cookies 2>/dev/null | head -1" | tr -d '\r')
      [[ -n "$db" ]] && break
    done

    rsu "am force-stop '$pkg'" >/dev/null
    sleep 1
    rsu "am start -n com.termux/.app.TermuxActivity" >/dev/null
    if [[ -n "$db" ]]; then
      DB_MAP[$id]="$db"
      printf 'OK\n'
      say "  -> Đã tìm thấy Data tại: $db"
    else
      printf 'Chưa thấy Cookies.\n'
    fi
  done

  rsu "settings put system user_rotation '$OLD_ROT'" >/dev/null
  rsu "settings put system accelerometer_rotation '$OLD_ACCEL'" >/dev/null
}

main() {
  mkdir -p "$WORK" "$TMP_ROOT"
  chmod 700 "$WORK"
  : > "$LOG"
  termux-wake-lock >/dev/null 2>&1 || true

  SU=""
  for p in su /system/xbin/su /system/bin/su /sbin/su /su/bin/su; do
    if command -v "$p" >/dev/null 2>&1; then SU="$p"; break; fi
  done
  if [[ -z "$SU" ]] || ! "$SU" -c id </dev/null 2>/dev/null | grep -q 'uid=0'; then
    err "Không lấy được root."; return 1
  fi
  say "Đã có root."

  echo
  SIZE=$(rsu "wm size" | grep -i physical | grep -oE '[0-9]+x[0-9]+' | head -1)
  [[ -z "$SIZE" ]] && SIZE=$(rsu "wm size" | grep -oE '[0-9]+x[0-9]+' | head -1)
  if [[ -n "$SIZE" ]]; then
    W=${SIZE%x*}; H=${SIZE#*x}
    SMALL=$(( W < H ? W : H ))
    DPI=$(( SMALL * 160 / TARGET_SW ))
    rsu "wm density $DPI" >/dev/null
    say "Đã chỉnh độ rộng ≈ ${TARGET_SW}dp (density $DPI)."
  else
    warn "Không đọc được kích thước màn hình, bỏ qua."
  fi

  setup_termux_packages || return 1

  echo
  ask_count "Bạn muốn tải bao nhiêu Delta? (Enter = bỏ qua): "
  DELTA_COUNT=$REPLY_COUNT
  ask_count "Bạn muốn tải bao nhiêu ArceusX (QT)? (Enter = bỏ qua): "
  ARCEUS_QT_COUNT=$REPLY_COUNT
  ask_count "Bạn muốn tải bao nhiêu ArceusX (VNG)? (Enter = bỏ qua): "
  ARCEUS_VNG_COUNT=$REPLY_COUNT
  
  TOTAL=$((DELTA_COUNT + ARCEUS_QT_COUNT + ARCEUS_VNG_COUNT))
  (( TOTAL == 0 )) && { err "Bạn chưa chọn APK nào."; return 1; }

  echo
  QB_MSG="QuickBubble: chưa cài"
  qb="$WORK/QuickBubble.apk"
  printf 'Tải QuickBubble.apk... '
  code=$(curl -LsS --retry 2 --connect-timeout 20 --max-time 180 -o "$qb" -w '%{http_code}' "$BASE_URL/QuickBubble.apk" 2>>"$LOG" || true)
  if [[ "$code" == "200" && -s "$qb" ]]; then
    if install_apk "$qb" "QuickBubble"; then
      echo "OK"; QB_MSG="QuickBubble: đã cài"
    else echo "lỗi cài"; QB_MSG="QuickBubble: lỗi cài"; fi
  else echo "không tải được (HTTP $code)"; QB_MSG="QuickBubble: lỗi tải"; fi
  rm -f "$qb"

  OK_LIST=(); FAIL_LIST=()
  declare -A PKG_MAP=()
  declare -A TYPE_MAP=()
  declare -A DB_MAP=()
  APK_IDS=(); APK_TYPES=(); APK_FILES=()

  id=1
  for ((n=1; n<=DELTA_COUNT; n++)); do
    APK_IDS+=("$id"); APK_TYPES+=("delta"); APK_FILES+=("${n}.apk"); id=$((id+1))
  done
  for ((n=1; n<=ARCEUS_QT_COUNT; n++)); do
    APK_IDS+=("$id"); APK_TYPES+=("arceus_qt"); APK_FILES+=("${n}qt.apk"); id=$((id+1))
  done
  for ((n=1; n<=ARCEUS_VNG_COUNT; n++)); do
    APK_IDS+=("$id"); APK_TYPES+=("arceus_vng"); APK_FILES+=("${n}vng.apk"); id=$((id+1))
  done

  say "Tải $TOTAL APK song song (tối đa 3 luồng)..."
  pids=()
  for idx in "${!APK_IDS[@]}"; do
    id="${APK_IDS[$idx]}"
    filename="${APK_FILES[$idx]}"
    ( download_one "$id" "$WORK/$id.apk" "$BASE_URL/$filename" ) &
    pids+=("$!")
    if ((${#pids[@]} >= 3)); then
      wait "${pids[0]}" || true
      pids=("${pids[@]:1}")
    fi
  done
  for pid in "${pids[@]}"; do wait "$pid" || true; done

  say "Bắt đầu cài đặt..."
  for idx in "${!APK_IDS[@]}"; do
    id="${APK_IDS[$idx]}"
    type="${APK_TYPES[$idx]}"
    filename="${APK_FILES[$idx]}"
    f="$WORK/$id.apk"
    code=$(cat "$WORK/$id.status" 2>/dev/null)

    printf '[Clone %s - %s] Cài %s... ' "$id" "$type" "$filename"
    if [[ "$code" != "200" || ! -s "$f" ]]; then
      echo "lỗi tải (HTTP ${code:-?})"; FAIL_LIST+=("$id/$type tải lỗi"); continue
    fi

    pkgname=$(aapt dump badging "$f" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -1)
    
    if install_apk "$f" "$id"; then
      if [[ -z "$pkgname" ]]; then
        before=$(rsu "pm list packages" | tr -d '\r' | sort)
        after=$(rsu "pm list packages" | tr -d '\r' | sort)
        pkgname=$(comm -13 <(printf '%s\n' "$before") <(printf '%s\n' "$after") | sed 's/^package://' | head -1)
      fi
      
      if [[ -n "$pkgname" ]]; then
        echo "OK"
        say "  -> Đã lấy tên Package: $pkgname"
        OK_LIST+=("$id")
        PKG_MAP[$id]="$pkgname"
        TYPE_MAP[$id]="$type"
      else
        echo "Lỗi: Không đọc được tên Package."
        FAIL_LIST+=("$id/$type không có package")
      fi
    else
      echo "lỗi cài"
      FAIL_LIST+=("$id/$type cài lỗi")
    fi
    rm -f "$f"
  done

  echo
  printf 'Cài cấu hình Banana vào Delta AutoExecute? (Nhập "y" để đồng ý, Enter để bỏ qua): '
  read -r banana_choice </dev/tty
  DELTA_MSG="Config Banana: đã bỏ qua"
  if [[ "$banana_choice" =~ ^[Yy]$ ]]; then
    if [[ -n "$BANANA_KEY" ]]; then
      if make_delta_config; then DELTA_MSG="Config Banana: đã chép vào Delta"
      else DELTA_MSG="Config Banana: không chép được"; fi
    else DELTA_MSG="Config Banana: thiếu key"; fi
  fi

  add_custom_scripts

  LOGIN_DELTA_MSG="Login Delta: bỏ qua"
  
  if ((${#OK_LIST[@]})); then
    init_apps_data

    local delta_n=0
    for id in "${OK_LIST[@]}"; do
      [[ "${TYPE_MAP[$id]:-}" == "delta" ]] && delta_n=$((delta_n+1))
    done

    if (( delta_n > 0 )); then
      inject_cookies_for_delta
    fi
  fi

  echo
  echo "=================================================="
  say "HOÀN TẤT"
  echo "Cài thành công: ${#OK_LIST[@]}/$TOTAL clone"
  ((${#FAIL_LIST[@]})) && warn "Lỗi: ${FAIL_LIST[*]}"
  echo "$QB_MSG"
  echo "$DELTA_MSG"
  echo "$LOGIN_DELTA_MSG"
  echo "Login ArceusX: TỰ ĐĂNG NHẬP THỦ CÔNG (QT + VNG)"
  echo "Log: $LOG"
  echo "=================================================="
}

main "$@"
