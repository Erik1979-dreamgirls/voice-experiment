#!/bin/bash
# 見本音声を Mac の音声（say コマンド）で一度に作るスクリプト
#
# 使い方：
#   1. GitHub Desktop で「Repository」→「Open in Terminal」を選ぶ（リポジトリのフォルダでターミナルが開く）
#   2. 次の1行を貼り付けて Enter：  bash tools/make_native_mac.sh
#   3. GitHub Desktop で「Commit to main」→「Push origin」
#
# 作られるもの（サイトのフォルダが docs なら docs/、なければ site/ の下）
#   media/audio/<語>.wav     イギリス英語（Daniel）、ヒンディー語（Lekha）、日本語（Kyoko）
#   media/audio-us/<語>.wav  アメリカ英語（Samantha）… STEP 4 の「rの有無」用
#
# 注意：Mac の合成音声で、実在のネイティブ話者の録音ではない。
#       ネイティブ話者（N1）の録音ができたら、同じ名前のファイルで置き換える。
#       Lekha（ヒンディー語）と Kyoko（日本語）がない場合は、
#       システム設定 → アクセシビリティ → 読み上げコンテンツ → システムの声 → 声を管理 で追加する。
set -u

if ! command -v say >/dev/null 2>&1; then
  echo "このスクリプトは Mac で実行してください（say コマンドが必要です）。"; exit 1
fi
BASE="site"; [ -d docs ] && BASE="docs"
GB_DIR="$BASE/media/audio"; US_DIR="$BASE/media/audio-us"
mkdir -p "$GB_DIR" "$US_DIR"

has_voice() { say -v '?' | awk '{print $1}' | grep -qx "$1"; }
make() {  # make <声> <ファイル> <読ませる文字>
  local voice="$1" out="$2" text="$3"
  if [ -f "$out" ]; then echo "skip (exists): $out"; return; fi
  if ! has_voice "$voice"; then echo "声 $voice がないため作れません: $out"; return; fi
  say -v "$voice" -r 150 --file-format=WAVE --data-format=LEI16@44100 -o "$out" "$text" && echo "made: $out"
}
slug() { echo "$1" | tr 'A-Z' 'a-z' | sed -E 's/[^a-z]+/-/g; s/^-+//; s/-+$//'; }

GB_VOICE="Daniel"      # イギリス英語
US_VOICE="Samantha"    # アメリカ英語

ENGLISH=(
  # 全音素 44
  put bad tea dog key get chin jam fan van thin this sun zoo ship vision hat man net sing leg red yes wet
  bee sit ten cat father hot saw book too cup bird about day my boy go now near hair pure
  # 子音連結
  stamp stop test fast string strong spoon slide plate splash spray
  # 音節
  competition information education station decision television picture future possible comfortable curious glamorous colorful
  # STEP 4 知覚実験（ar）
  cart heart park pack march match barn ban harm ham cut hut bark buck bun much car star farm arm \
  sheep ship seat sit feel fill heel hill beat bit caught cot stalk stock caller collar dawn don taught tot
  # 語の強勢（STEP 3・4）
  photograph photography photographic economy economic
)
for w in "${ENGLISH[@]}"; do make "$GB_VOICE" "$GB_DIR/$w.wav" "$w"; done

PHRASES=("must have bought" "must have been" "should have gone" "could have been" "might have seen" "would have done" \
  "will go" "won't go" "may come" "may not come" "can't come" "mustn't run" \
  "last night" "next day" "ten boys" "an apple")
for p in "${PHRASES[@]}"; do make "$GB_VOICE" "$GB_DIR/$(slug "$p").wav" "$p"; done

make "$GB_VOICE" "$GB_DIR/s01.wav" "She must have bought a new car."
make "$GB_VOICE" "$GB_DIR/s02.wav" "You should have gone to the station."
make "$GB_VOICE" "$GB_DIR/s03.wav" "It could have been a big decision."
make "$GB_VOICE" "$GB_DIR/s04.wav" "He might have seen the picture on television."
make "$GB_VOICE" "$GB_DIR/s05.wav" "We would have done the test faster."
make "$GB_VOICE" "$GB_DIR/s06.wav" "Stop the cart near the park."
make "$GB_VOICE" "$GB_DIR/s07.wav" "It will rain tomorrow."
make "$GB_VOICE" "$GB_DIR/s08.wav" "It won't rain tomorrow."
make "$GB_VOICE" "$GB_DIR/s09.wav" "She may not come to the party."
make "$GB_VOICE" "$GB_DIR/s10.wav" "We can't park the car here."
# 対比の強勢：[[emph +]] は強調の指示（声によっては効かないので、聞いて確かめる）
make "$GB_VOICE" "$GB_DIR/s11.wav" "[[emph +]]She[[emph -]] didn't take the car."
make "$GB_VOICE" "$GB_DIR/s12.wav" "She didn't [[emph +]]take[[emph -]] the car."
make "$GB_VOICE" "$GB_DIR/s13.wav" "She didn't take the [[emph +]]car[[emph -]]."
make "$GB_VOICE" "$GB_DIR/s14.wav" "You're coming?"
make "$GB_VOICE" "$GB_DIR/s15.wav" "Where are you going?"
# STEP 3 イントネーション：同じ文を質問（↗）と平叙（↘）で
make "$GB_VOICE" "$GB_DIR/into-coming-q.wav" "You're coming?"
make "$GB_VOICE" "$GB_DIR/into-coming-s.wav" "You're coming."
make "$GB_VOICE" "$GB_DIR/into-raining-q.wav" "It's raining?"
make "$GB_VOICE" "$GB_DIR/into-raining-s.wav" "It's raining."
make "$GB_VOICE" "$GB_DIR/into-teacher-q.wav" "She's a teacher?"
make "$GB_VOICE" "$GB_DIR/into-teacher-s.wav" "She's a teacher."
make "$GB_VOICE" "$GB_DIR/into-home-q.wav" "He went home?"
make "$GB_VOICE" "$GB_DIR/into-home-s.wav" "He went home."

for w in car star park farm arm; do make "$US_VOICE" "$US_DIR/$w.wav" "$w"; done

make "Lekha" "$GB_DIR/kal.wav" "कल"
make "Lekha" "$GB_DIR/khana.wav" "खाना"
make "Lekha" "$GB_DIR/tamatar.wav" "टमाटर"
make "Kyoko" "$GB_DIR/tsukue.wav" "つくえ"
make "Kyoko" "$GB_DIR/kitte.wav" "きって"
make "Kyoko" "$GB_DIR/kyuuri.wav" "きゅうり"

# ===== 文章「The North Wind and the Sun」：9つに区切って、文字なしでまねる（Day 1・事後・保持） =====
NW=("The North Wind and the Sun were disputing which was the stronger,"
 "when a traveller came along wrapped in a warm cloak."
 "They agreed that the one who first succeeded in making the traveller take his cloak off"
 "should be considered stronger than the other."
 "Then the North Wind blew as hard as he could,"
 "but the more he blew the more closely did the traveller fold his cloak around him;"
 "and at last the North Wind gave up the attempt."
 "Then the Sun shone out warmly, and immediately the traveller took off his cloak."
 "And so the North Wind was obliged to confess that the Sun was the stronger of the two.")
for i in "${!NW[@]}"; do make "$GB_VOICE" "$GB_DIR/nw$((i+1)).wav" "${NW[$i]}"; done

# ===== 聞き比べ「どちらが英語らしいか」：good（自然）と bad（1つの要因だけ変える） =====
# [[rate n]] 速さ、[[pmod 0]] 抑揚なし、[[slnc n]] n ミリ秒の無音、[[emph +]] 強調。
# 声によっては効かないことがあるので、作ったあと必ず聞いて、good と bad の違いが1つだけか確かめる。
PREF_DIR="$GB_DIR/pref"; mkdir -p "$PREF_DIR"
even() { echo "$1" | sed -E 's/[.?]$//; s/ / [[slnc 180]] [[emph +]]/g; s/^/[[emph +]]/'; }   # 1語ずつ同じ強さ・同じ間隔
pair() {  # pair <要因-ID> <自然な文> <変えた文>
  make "$GB_VOICE" "$PREF_DIR/$1-good.wav" "$2"
  make "$GB_VOICE" "$PREF_DIR/$1-bad.wav" "$3"
}
# リズム：自然（強勢拍）／1語ずつ均等（音節拍）
for x in "s01|She must have bought a new car." "s02|You should have gone to the station." "s05|We would have done the test faster." "s07|It will rain tomorrow."; do
  id="${x%%|*}"; t="${x#*|}"; pair "rhythm-$id" "$t" "$(even "$t")"; done
# 抑揚：自然／平ら
for x in "s14|You're coming?" "s15|Where are you going?" "s09|She may not come to the party." "s06|Stop the cart near the park."; do
  id="${x%%|*}"; t="${x#*|}"; pair "intonation-$id" "$t" "[[pmod 0]]$t"; done
# 文の強勢：自然／機能語（the, to, on）を強調
pair "stress-car" "She didn't take the car." "She didn't take [[emph +]]the[[emph -]] car."
pair "stress-station" "You should have gone to the station." "You should have gone [[emph +]]to[[emph -]] the station."
pair "stress-park" "We can't park the car here." "We can't park [[emph +]]the[[emph -]] car here."
pair "stress-tv" "He might have seen the picture on television." "He might have seen the picture [[emph +]]on[[emph -]] television."
# 速さ：自然（150）／とても遅い（[[rate 85]]）
for x in "s03|It could have been a big decision." "s09|She may not come to the party." "s10|We can't park the car here." "s06|Stop the cart near the park."; do
  id="${x%%|*}"; t="${x#*|}"; pair "rate-$id" "$t" "[[rate 85]]$t"; done
# 子音連結：自然／母音を入れる（s-u-top）
pair "vowel-stop" "stop" "suh top"
pair "vowel-string" "string" "suh tring"
pair "vowel-splash" "splash" "suh plash"
pair "vowel-spray" "spray" "suh pray"
# 弱形：must've／must HAVE（have を強く、前後に間）
pair "weak-must" "must have bought" "must [[slnc 120]] [[emph +]]have[[emph -]] [[slnc 120]] bought"
pair "weak-should" "should have gone" "should [[slnc 120]] [[emph +]]have[[emph -]] [[slnc 120]] gone"
pair "weak-could" "could have been" "could [[slnc 120]] [[emph +]]have[[emph -]] [[slnc 120]] been"
pair "weak-would" "would have done" "would [[slnc 120]] [[emph +]]have[[emph -]] [[slnc 120]] done"

# ===== 調音講座：「よくない例」（子音連結に母音を入れた形） =====
LESSON_DIR="$GB_DIR/lesson"; mkdir -p "$LESSON_DIR"
make "$GB_VOICE" "$LESSON_DIR/stop-wrong.wav" "suh top"
make "$GB_VOICE" "$LESSON_DIR/string-wrong.wav" "suh tring"
make "$GB_VOICE" "$LESSON_DIR/splash-wrong.wav" "suh plash"

echo
echo "完了。GitHub Desktop で Commit to main → Push origin を押すと、サイトの「♪ Listen」で流れます。"
