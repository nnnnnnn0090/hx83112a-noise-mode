# インストール時の確認: Himax HX83112A のタッチドライバがある端末だけに入れる
VENDOR=/proc/android_touch/vendor

if [ ! -e /proc/android_touch/debug ] || [ ! -e "$VENDOR" ]; then
  abort "! Himax のタッチドライバが見つかりません。この端末には入れられません。"
fi
if ! grep -q 'IC = HX83112A' "$VENDOR"; then
  ui_print "! タッチチップ: $(grep 'IC =' "$VENDOR")"
  abort "! HX83112A 以外のチップには対応していません。"
fi

ui_print "- タッチチップ: HX83112A"
ui_print "- 再起動すると有効になります"
set_perm "$MODPATH/service.sh" 0 0 0755
