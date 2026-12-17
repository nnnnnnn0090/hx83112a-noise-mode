# HX83112A Noise Mode

**Himax HX83112A タッチパネルのゴーストタッチを抑える Magisk モジュール**

[English](#english)

触っていない場所が勝手に反応する「ゴーストタッチ」を抑えます。タッチチップに内蔵されたノイズ対策モードを、常に有効にしておくモジュールです。

---

## 対応端末

| 端末 | タッチチップ | 確認した OS |
|---|---|---|
| Mode1 RETRO II (MD06P) | Himax HX83112A | Android 17（crDroid 13.1 GSI） |

同じ HX83112A を使う端末なら動く可能性があります。インストール時にタッチチップを自動で確認し、対応していない端末にはインストールされません。

## こんな症状に

- 指で操作している最中に、別の場所が一瞬反応する
- スワイプした直後に、勝手にタップやスクロールが起きる
- 充電中かどうかに関係なく起きる

## 必要なもの

- Magisk v20.4 以上（v31.1 で確認）

## インストール

1. [Releases](https://github.com/nnnnnnn0090/hx83112a-noise-mode/releases/latest) から `hx83112a_noise_mode-*.zip` をダウンロード
2. Magisk アプリを開き、「モジュール」→「ストレージからインストール」で zip を選択
3. 端末を再起動

## 動作の確認

`/data/adb/modules/hx83112a_noise_mode/status.log` に、起動した時刻などが記録されます。

設定が入っているかを直接確かめるには、root のシェルで次を実行します。

```sh
su -c 'echo register,r:x10007F38 > /proc/android_touch/debug; sed -n 2p /proc/android_touch/debug'
```

先頭が `0x5A 0xA5 0x5A 0xA5` なら有効です。

## アンインストール

Magisk アプリでモジュールを削除し、再起動してください。チップの設定は元に戻ります。

## よくある質問

**充電していないときにも有効になりますか？**
はい。モードは、実際に充電器がつながっているかどうかに関係なくオンになります。

**電池の減りは増えますか？**
モジュールは、2 秒ごとに画面がついているかを確かめ、1 分ごとにチップの設定を確かめるだけです。

**端末が壊れることはありますか？**
書き換えるのはタッチチップの一時的なメモリだけで、ファームウェアは書き換えません。再起動や画面のオン・オフで元の状態に戻ります。

**root なしで使えますか？**
使えません。チップの設定を変えるには root 権限が必要です。

## 仕組み

Himax のタッチチップには、充電器から入るノイズに備えた「充電器モード」があります。通常は、充電器が挿されたときにタッチドライバがこのモードをオンにします。ところが、この端末のドライバはチップにモードを伝えていません。

このモジュールは、チップのメモリ `0x10007F38` に、ドライバが充電器を検出したときと同じ値 `0xA55AA55A` を書き込みます。この値は画面のオン・オフで消えるため、画面がついたときに書き込み、その後も 1 分ごとに確認して書き直します。

モジュールを入れずに試す場合は、root のシェルで次を実行してください（画面を消すと元に戻ります）。

```sh
su -c 'echo register,w:x10007F38:xA55AA55A > /proc/android_touch/debug'
```

## 既知の制限

- 動作を確認した端末は、上の表の 1 機種だけです。
- 効果は、実際に使って偽タッチが出なくなったことで確かめています。チップの状態表示では充電器モードとして表示されないため、ファームウェアの中でどう扱われているかはわかっていません。
- パネルの物理的な故障が原因のゴーストタッチには効きません。

## ビルド

```sh
./build.sh
```

`dist/` に zip ができます。

## 免責

このモジュールは無保証です。使用は自己責任でお願いします。

---

## English

A Magisk module that reduces ghost touches on devices with the Himax HX83112A touch controller.

It keeps the controller's built-in charger-noise mode enabled at all times.

### Supported devices

| Device | Touch IC | Tested OS |
|---|---|---|
| Mode1 RETRO II (MD06P) | Himax HX83112A | Android 17 (crDroid 13.1 GSI) |

The installer checks the touch IC and refuses to install on other hardware.

### Install

1. Download `hx83112a_noise_mode-*.zip` from [Releases](https://github.com/nnnnnnn0090/hx83112a-noise-mode/releases/latest)
2. Magisk app → Modules → Install from storage
3. Reboot

Requires root (Magisk v20.4+, tested on v31.1).

### How it works

The stock driver never tells the controller that a charger is connected. This module writes `0xA55AA55A` to `0x10007F38` in the controller's RAM. This is the same value the Himax driver writes when it detects a charger. The value is cleared on every screen off and on. The module rewrites it when the screen turns on and checks it once a minute.

Only volatile controller RAM is changed. The firmware is never modified.

### Uninstall

Remove the module in the Magisk app and reboot.

### Disclaimer

Provided as is, without warranty. Use at your own risk.
