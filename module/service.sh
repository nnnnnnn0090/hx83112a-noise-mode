#!/system/bin/sh
# HX83112A のタッチチップを、常に充電器ノイズ対策モードにしておく。
#
# 仕組み: チップのメモリの 0x10007F38 に 0xA55AA55A を書くと、ファームウェアは
# 「充電器がつながっている」とみなし、ノイズに強い判定に切り替わる。
# この値は、画面を消してつけ直したときやチップのリセットで消えるので、書き直し続ける。
# - 画面がついた直後に書き込む
# - 画面がついている間は、1 分ごとに値を確かめ、消えていたら書き直す
# 書き込むのはチップのメモリだけで、ファームウェア（フラッシュ）は書き換えない。

MODDIR=${0%/*}
DBG=/proc/android_touch/debug
ADDR=10007F38
VAL=A55AA55A
BL=/sys/class/leds/lcd-backlight/brightness
LOG=$MODDIR/status.log

log() {
  # 記録は最新 50 行だけ残す
  echo "$(date '+%F %T') $1" >> "$LOG"
  tail -n 50 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
}

screen_on() {
  b=$(cat "$BL" 2>/dev/null)
  [ -z "$b" ] || [ "$b" -gt 0 ]
}

is_set() {
  echo "register,r:x$ADDR" > "$DBG"
  sed -n 2p "$DBG" | grep -q '^0x5A 0xA5 0x5A 0xA5'
}

apply() {
  echo "register,w:x$ADDR:x$VAL" > "$DBG"
}

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 5
[ -e "$DBG" ] || { log "touch driver not found, exit"; exit 0; }
log "started"

was_on=0
tick=0
while true; do
  if screen_on; then
    if [ "$was_on" = 0 ]; then
      # 画面がついた直後。ドライバがチップを初期化し終えるのを待ってから書く
      sleep 1; apply
      sleep 2; apply
      tick=0
    fi
    was_on=1
    tick=$((tick + 1))
    if [ "$tick" -ge 30 ]; then
      tick=0
      if ! is_set; then
        apply
        log "value was cleared, written again"
      fi
    fi
  else
    was_on=0
  fi
  sleep 2
done
