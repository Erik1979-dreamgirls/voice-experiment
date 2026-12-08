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

# ===== 2セット×14回で増えた見本（セット2の語・句・文、文章B、転移テストの新しい語、4条件の比較の語） =====
make "$GB_VOICE" "$GB_DIR/kal.wav" "kal"
make "$GB_VOICE" "$GB_DIR/khana.wav" "khana"
make "$GB_VOICE" "$GB_DIR/tamatar.wav" "tamatar"
make "$GB_VOICE" "$GB_DIR/tsukue.wav" "tsukue"
make "$GB_VOICE" "$GB_DIR/kitte.wav" "kitte"
make "$GB_VOICE" "$GB_DIR/kyuuri.wav" "kyuuri"
make "$GB_VOICE" "$GB_DIR/scratch.wav" "scratch"
make "$GB_VOICE" "$GB_DIR/spring.wav" "spring"
make "$GB_VOICE" "$GB_DIR/splinter.wav" "splinter"
make "$GB_VOICE" "$GB_DIR/glimpse.wav" "glimpse"
make "$GB_VOICE" "$GB_DIR/temperature.wav" "temperature"
make "$GB_VOICE" "$GB_DIR/celebration.wav" "celebration"
make "$GB_VOICE" "$GB_DIR/necessary.wav" "necessary"
make "$GB_VOICE" "$GB_DIR/invitation.wav" "invitation"
make "$GB_VOICE" "$GB_DIR/dark.wav" "dark"
make "$GB_VOICE" "$GB_DIR/bean.wav" "bean"
make "$GB_VOICE" "$GB_DIR/short.wav" "short"
make "$GB_VOICE" "$GB_DIR/luck.wav" "luck"
make "$GB_VOICE" "$GB_DIR/whale.wav" "whale"
make "$GB_VOICE" "$GB_DIR/thumb.wav" "thumb"
make "$GB_VOICE" "$GB_DIR/shoe.wav" "shoe"
make "$GB_VOICE" "$GB_DIR/fish.wav" "fish"
make "$GB_VOICE" "$GB_DIR/boat.wav" "boat"
make "$GB_VOICE" "$GB_DIR/vb1.wav" "Every winter, Vikram and his three brothers visit their grandmother's village."
make "$GB_VOICE" "$GB_DIR/vb2.wav" "They travel very early, while the weather is still cool."
make "$GB_VOICE" "$GB_DIR/vb3.wav" "On the way, they buy fish and chips, and a cup of tea for everyone."
make "$GB_VOICE" "$GB_DIR/vb4.wav" "Their grandmother usually waits by the well with a warm welcome."
make "$GB_VOICE" "$GB_DIR/vb5.wav" "'You're late!' she says, but she is always smiling."
make "$GB_VOICE" "$GB_DIR/vb6.wav" "Then they walk together through the fields to the river."
make "$GB_VOICE" "$GB_DIR/very-well.wav" "very well"
make "$GB_VOICE" "$GB_DIR/i-live-in-a-village.wav" "I live in a village"
make "$GB_VOICE" "$GB_DIR/seven-vans.wav" "seven vans"
make "$GB_VOICE" "$GB_DIR/we-will-vote.wav" "we will vote"
make "$GB_VOICE" "$GB_DIR/vet.wav" "vet"
make "$GB_VOICE" "$GB_DIR/very.wav" "very"
make "$GB_VOICE" "$GB_DIR/thank-you.wav" "thank you"
make "$GB_VOICE" "$GB_DIR/three-things.wav" "three things"
make "$GB_VOICE" "$GB_DIR/this-and-that.wav" "this and that"
make "$GB_VOICE" "$GB_DIR/the-other-one.wav" "the other one"
make "$GB_VOICE" "$GB_DIR/thought.wav" "thought"
make "$GB_VOICE" "$GB_DIR/they.wav" "they"
make "$GB_VOICE" "$GB_DIR/she-sells.wav" "she sells"
make "$GB_VOICE" "$GB_DIR/fish-and-chips.wav" "fish and chips"
make "$GB_VOICE" "$GB_DIR/usually.wav" "usually"
make "$GB_VOICE" "$GB_DIR/a-pleasure.wav" "a pleasure"
make "$GB_VOICE" "$GB_DIR/jew.wav" "Jew"
make "$GB_VOICE" "$GB_DIR/zest.wav" "zest"
make "$GB_VOICE" "$GB_DIR/a-cup-of-coffee.wav" "a cup of coffee"
make "$GB_VOICE" "$GB_DIR/two-tickets.wav" "two tickets"
make "$GB_VOICE" "$GB_DIR/keep-calm.wav" "keep calm"
make "$GB_VOICE" "$GB_DIR/park-the-car.wav" "park the car"
make "$GB_VOICE" "$GB_DIR/coat.wav" "coat"
make "$GB_VOICE" "$GB_DIR/goat.wav" "goat"
make "$GB_VOICE" "$GB_DIR/scope.wav" "scope"
make "$GB_VOICE" "$GB_DIR/the-first-word.wav" "the first word"
make "$GB_VOICE" "$GB_DIR/a-good-book.wav" "a good book"
make "$GB_VOICE" "$GB_DIR/a-red-bag.wav" "a red bag"
make "$GB_VOICE" "$GB_DIR/go-home.wav" "go home"
make "$GB_VOICE" "$GB_DIR/pull.wav" "pull"
make "$GB_VOICE" "$GB_DIR/pool.wav" "pool"
make "$GB_VOICE" "$GB_DIR/bed.wav" "bed"
make "$GB_VOICE" "$GB_DIR/a-record.wav" "a record"
make "$GB_VOICE" "$GB_DIR/to-record.wav" "to record"
make "$GB_VOICE" "$GB_DIR/a-present.wav" "a present"
make "$GB_VOICE" "$GB_DIR/to-present.wav" "to present"
make "$GB_VOICE" "$GB_DIR/record.wav" "record"
make "$GB_VOICE" "$GB_DIR/present.wav" "present"
make "$GB_VOICE" "$GB_DIR/object.wav" "object"
make "$GB_VOICE" "$GB_DIR/vine.wav" "vine"
make "$GB_VOICE" "$GB_DIR/wine.wav" "wine"
make "$GB_VOICE" "$GB_DIR/vest.wav" "vest"
make "$GB_VOICE" "$GB_DIR/west.wav" "west"
make "$GB_VOICE" "$GB_DIR/veil.wav" "veil"
make "$GB_VOICE" "$GB_DIR/well.wav" "well"
make "$GB_VOICE" "$GB_DIR/seven.wav" "seven"
make "$GB_VOICE" "$GB_DIR/village.wav" "village"
make "$GB_VOICE" "$GB_DIR/vote.wav" "vote"
make "$GB_VOICE" "$GB_DIR/v01.wav" "We visited the village in winter."
make "$GB_VOICE" "$GB_DIR/v02.wav" "Victor wants a very warm vest."
make "$GB_VOICE" "$GB_DIR/v03.wav" "Seven women waved at the van."
make "$GB_VOICE" "$GB_DIR/v04.wav" "Will you vote on Wednesday?"
make "$GB_VOICE" "$GB_DIR/tin.wav" "tin"
make "$GB_VOICE" "$GB_DIR/three.wav" "three"
make "$GB_VOICE" "$GB_DIR/tree.wav" "tree"
make "$GB_VOICE" "$GB_DIR/thank.wav" "thank"
make "$GB_VOICE" "$GB_DIR/tank.wav" "tank"
make "$GB_VOICE" "$GB_DIR/then.wav" "then"
make "$GB_VOICE" "$GB_DIR/den.wav" "den"
make "$GB_VOICE" "$GB_DIR/though.wav" "though"
make "$GB_VOICE" "$GB_DIR/dough.wav" "dough"
make "$GB_VOICE" "$GB_DIR/breathe.wav" "breathe"
make "$GB_VOICE" "$GB_DIR/breed.wav" "breed"
make "$GB_VOICE" "$GB_DIR/t01.wav" "Three thin men thought about it."
make "$GB_VOICE" "$GB_DIR/t02.wav" "They were there on the third day."
make "$GB_VOICE" "$GB_DIR/t03.wav" "Thank you for the birthday present."
make "$GB_VOICE" "$GB_DIR/t04.wav" "This is the thirteenth theatre."
make "$GB_VOICE" "$GB_DIR/sip.wav" "sip"
make "$GB_VOICE" "$GB_DIR/see.wav" "see"
make "$GB_VOICE" "$GB_DIR/she.wav" "she"
make "$GB_VOICE" "$GB_DIR/sue.wav" "sue"
make "$GB_VOICE" "$GB_DIR/jest.wav" "jest"
make "$GB_VOICE" "$GB_DIR/measure.wav" "measure"
make "$GB_VOICE" "$GB_DIR/usual.wav" "usual"
make "$GB_VOICE" "$GB_DIR/pleasure.wav" "pleasure"
make "$GB_VOICE" "$GB_DIR/z01.wav" "She sells shells by the sea."
make "$GB_VOICE" "$GB_DIR/z02.wav" "It was a pleasure to measure it."
make "$GB_VOICE" "$GB_DIR/z03.wav" "The zoo is usually busy in June."
make "$GB_VOICE" "$GB_DIR/z04.wav" "Show me the television."
make "$GB_VOICE" "$GB_DIR/pin.wav" "pin"
make "$GB_VOICE" "$GB_DIR/bin.wav" "bin"
make "$GB_VOICE" "$GB_DIR/spin.wav" "spin"
make "$GB_VOICE" "$GB_DIR/tie.wav" "tie"
make "$GB_VOICE" "$GB_DIR/die.wav" "die"
make "$GB_VOICE" "$GB_DIR/sty.wav" "sty"
make "$GB_VOICE" "$GB_DIR/pea.wav" "pea"
make "$GB_VOICE" "$GB_DIR/ski.wav" "ski"
make "$GB_VOICE" "$GB_DIR/k01.wav" "Put the pen in the pocket."
make "$GB_VOICE" "$GB_DIR/k02.wav" "Take two tickets to Tokyo."
make "$GB_VOICE" "$GB_DIR/k03.wav" "Can Kate keep the key?"
make "$GB_VOICE" "$GB_DIR/k04.wav" "Peter played tennis on Tuesday."
make "$GB_VOICE" "$GB_DIR/heard.wav" "heard"
make "$GB_VOICE" "$GB_DIR/hard.wav" "hard"
make "$GB_VOICE" "$GB_DIR/firm.wav" "firm"
make "$GB_VOICE" "$GB_DIR/full.wav" "full"
make "$GB_VOICE" "$GB_DIR/fool.wav" "fool"
make "$GB_VOICE" "$GB_DIR/pen.wav" "pen"
make "$GB_VOICE" "$GB_DIR/pan.wav" "pan"
make "$GB_VOICE" "$GB_DIR/late.wav" "late"
make "$GB_VOICE" "$GB_DIR/e01.wav" "Her bird heard the word first."
make "$GB_VOICE" "$GB_DIR/e02.wav" "Pull the door, don't push it."
make "$GB_VOICE" "$GB_DIR/e03.wav" "Put the pen in the pan."
make "$GB_VOICE" "$GB_DIR/e04.wav" "Don't go home so late."
make "$GB_VOICE" "$GB_DIR/university.wav" "university"
make "$GB_VOICE" "$GB_DIR/photographer.wav" "photographer"
make "$GB_VOICE" "$GB_DIR/japanese.wav" "japanese"
make "$GB_VOICE" "$GB_DIR/interesting.wav" "interesting"
make "$GB_VOICE" "$GB_DIR/development.wav" "development"
make "$GB_VOICE" "$GB_DIR/engineer.wav" "engineer"
make "$GB_VOICE" "$GB_DIR/contract.wav" "contract"
make "$GB_VOICE" "$GB_DIR/increase.wav" "increase"
make "$GB_VOICE" "$GB_DIR/permit.wav" "permit"
make "$GB_VOICE" "$GB_DIR/a-cup-of-tea.wav" "a cup of tea"
make "$GB_VOICE" "$GB_DIR/w01.wav" "Let me record the record."
make "$GB_VOICE" "$GB_DIR/w02.wav" "She'll present the present today."
make "$GB_VOICE" "$GB_DIR/w03.wav" "Would you like a cup of tea?"
make "$GB_VOICE" "$GB_DIR/w04.wav" "I said the BLUE bag, not the red one."
make "$GB_VOICE" "$GB_DIR/valley.wav" "valley"
make "$GB_VOICE" "$GB_DIR/oven.wav" "oven"
make "$GB_VOICE" "$GB_DIR/method.wav" "method"
make "$GB_VOICE" "$GB_DIR/although.wav" "although"
make "$GB_VOICE" "$GB_DIR/shampoo.wav" "shampoo"
make "$GB_VOICE" "$GB_DIR/casual.wav" "casual"
make "$GB_VOICE" "$GB_DIR/pocket.wav" "pocket"
make "$GB_VOICE" "$GB_DIR/cookie.wav" "cookie"
make "$GB_VOICE" "$GB_DIR/nurse.wav" "nurse"
make "$GB_VOICE" "$GB_DIR/desk.wav" "desk"
make "$GB_VOICE" "$GB_DIR/volunteer.wav" "volunteer"
make "$GB_VOICE" "$GB_DIR/look.wav" "look"
make "$GB_VOICE" "$GB_DIR/shell.wav" "shell"
make "$GB_VOICE" "$GB_DIR/luke.wav" "Luke"
make "$GB_VOICE" "$GB_DIR/men.wav" "men"
make "$GB_VOICE" "$GB_DIR/burn.wav" "burn"
make "$GB_VOICE" "$GB_DIR/sell.wav" "sell"
# セット2の聞き比べ（good = 自然、bad = 1つの要因だけ変える）
pair "vw-very" "very well" "wery well"
pair "vw-village" "I live in a village." "I live in a willage."
pair "vw-seven" "seven" "sewen"
pair "vw-van" "We have a van." "We have a wan."
pair "vw-vote" "Please vote." "Please wote."
pair "vw-visit" "Come and visit us." "Come and wisit us."
pair "th-thank" "thank you" "tank you"
pair "th-three" "three" "tree"
pair "th-they" "They are here." "Dey are here."
pair "th-weather" "the weather" "de wedder"
pair "th-both" "both of us" "bot of us"
pair "th-think" "I think so." "I tink so."
pair "sh-fish" "fish" "fiss"
pair "sh-wash" "wash" "wass"
pair "sh-shop" "the shop" "the sop"
pair "zh-measure" "measure" "mezher"
pair "zh-usual" "usually" "yoozually"
pair "zh-vision" "television" "televijun"
make "$GB_VOICE" "$PREF_DIR/rhythmb-k01-good.wav" "Put the pen in the pocket."; make "$GB_VOICE" "$PREF_DIR/rhythmb-k01-bad.wav" $(even "Put the pen in the pocket.")
make "$GB_VOICE" "$PREF_DIR/rhythmb-k02-good.wav" "Take two tickets to Tokyo."; make "$GB_VOICE" "$PREF_DIR/rhythmb-k02-bad.wav" $(even "Take two tickets to Tokyo.")
pair "weakb-tea" "a cup of tea" "a cup [[slnc 120]] [[emph +]]of[[emph -]] [[slnc 120]] tea"
pair "weakb-going" "I'm going to go." "I'm going [[slnc 120]] [[emph +]]to[[emph -]] [[slnc 120]] go."
make "$GB_VOICE" "$PREF_DIR/intonationb-time-good.wav" "What time is it?"; make "$GB_VOICE" "$PREF_DIR/intonationb-time-bad.wav" "[[pmod 0]] What time is it"
make "$GB_VOICE" "$PREF_DIR/intonationb-raining-good.wav" "Is it raining?"; make "$GB_VOICE" "$PREF_DIR/intonationb-raining-bad.wav" "[[pmod 0]] Is it raining"
pair "diph-go" "go home" "goh hohm"
pair "diph-day" "a nice day" "a nice deh"
pair "diph-late" "too late" "too leht"
make "$GB_VOICE" "$PREF_DIR/rhythmb-e01-good.wav" "Her bird heard the word first."; make "$GB_VOICE" "$PREF_DIR/rhythmb-e01-bad.wav" $(even "Her bird heard the word first.")
pair "weakb-bread" "bread and butter" "bread [[slnc 120]] [[emph +]]and[[emph -]] [[slnc 120]] butter"
make "$GB_VOICE" "$PREF_DIR/intonationb-great-good.wav" "That's a great idea!"; make "$GB_VOICE" "$PREF_DIR/intonationb-great-bad.wav" "[[pmod 0]] That's a great idea"
pair "weakb-tea" "a cup of tea" "a cup [[slnc 120]] [[emph +]]of[[emph -]] [[slnc 120]] tea"
pair "weakb-chips" "fish and chips" "fish [[slnc 120]] [[emph +]]and[[emph -]] [[slnc 120]] chips"
pair "weakb-for" "This is for you." "This is [[slnc 120]] [[emph +]]for[[emph -]] [[slnc 120]] you."
make "$GB_VOICE" "$PREF_DIR/rhythmb-w03-good.wav" "Would you like a cup of tea?"; make "$GB_VOICE" "$PREF_DIR/rhythmb-w03-bad.wav" $(even "Would you like a cup of tea?")
make "$GB_VOICE" "$PREF_DIR/intonationb-w03-good.wav" "Would you like a cup of tea?"; make "$GB_VOICE" "$PREF_DIR/intonationb-w03-bad.wav" "[[pmod 0]] Would you like a cup of tea"
make "$GB_VOICE" "$PREF_DIR/intonationb-great-good.wav" "That's a great idea!"; make "$GB_VOICE" "$PREF_DIR/intonationb-great-bad.wav" "[[pmod 0]] That's a great idea"

# 4条件の比較の12語（全17時点）と転移テストの追加語
for w in fan van pen ring lamp moon nose vegetarian; do make "$GB_VOICE" "$GB_DIR/$w.wav" "$w"; done
make "$GB_VOICE" "$GB_DIR/police.wav" "police"
make "$GB_VOICE" "$GB_DIR/banana.wav" "banana"
make "$GB_VOICE" "$GB_DIR/refrigerator.wav" "refrigerator"
make "$GB_VOICE" "$GB_DIR/toilet.wav" "toilet"
make "$GB_VOICE" "$GB_DIR/suitcase.wav" "suitcase"

# f・v・b・p・r・l・n・m の聞き分け（Day 12・22・25・28）
for w in net met night might nine mine noon moon sum ran ram ban bat bear best bet big boat collect correct fan fast feel ferry few fine fly fork fry full glass grass lead light long past pat pear peel pig pork pull read right van very vest vet view vine vote wrong; do make "$GB_VOICE" "$GB_DIR/$w.wav" "$w"; done

# 意味から言う条件（R）：英語の定義の音声 def-<語>.wav
make "$GB_VOICE" "$GB_DIR/def-police.wav" "The people whose job is to stop crime and keep the law. You call them when something is stolen."
make "$GB_VOICE" "$GB_DIR/def-banana.wav" "A long, curved yellow fruit. You take off the skin before you eat it."
make "$GB_VOICE" "$GB_DIR/def-refrigerator.wav" "A tall, cold machine in the kitchen that keeps food and milk fresh."
make "$GB_VOICE" "$GB_DIR/def-toilet.wav" "The bowl in the bathroom that you flush with water after you use it."
make "$GB_VOICE" "$GB_DIR/def-suitcase.wav" "A large bag with a handle, and sometimes wheels, that you pack your clothes in for a trip."
make "$GB_VOICE" "$GB_DIR/def-dentist.wav" "The doctor who checks and cleans your teeth."
make "$GB_VOICE" "$GB_DIR/def-restaurant.wav" "A place where you pay to sit at a table and eat a meal that someone cooks for you."
make "$GB_VOICE" "$GB_DIR/def-australia.wav" "A very large country in the south of the world, famous for kangaroos. Its biggest city is Sydney."
make "$GB_VOICE" "$GB_DIR/def-mouse.wav" "A very small grey animal with a long thin tail. Cats like to chase it."
make "$GB_VOICE" "$GB_DIR/def-nurse.wav" "A person in a hospital who looks after sick people and helps the doctor."
make "$GB_VOICE" "$GB_DIR/def-hospital.wav" "A large building where sick or injured people stay and are treated by doctors."
make "$GB_VOICE" "$GB_DIR/def-sneaker.wav" "A soft sports shoe with a rubber bottom that you wear for running."
make "$GB_VOICE" "$GB_DIR/def-fan.wav" "A machine with blades that turn round and round to move the air and keep you cool."
make "$GB_VOICE" "$GB_DIR/def-van.wav" "A vehicle bigger than a car and smaller than a lorry, used to carry things."
make "$GB_VOICE" "$GB_DIR/def-pen.wav" "A thing you hold in your hand and write with, using ink."
make "$GB_VOICE" "$GB_DIR/def-ring.wav" "A small round piece of jewellery that you wear on your finger."
make "$GB_VOICE" "$GB_DIR/def-lamp.wav" "A light that stands on a table or a desk. You switch it on to read at night."
make "$GB_VOICE" "$GB_DIR/def-moon.wav" "The big round thing that shines in the sky at night."
make "$GB_VOICE" "$GB_DIR/def-nose.wav" "The part in the middle of your face that you breathe and smell with."
# 比較課題の日常語（追加分）
for w in dentist restaurant australia mouse nurse hospital sneaker; do make "$GB_VOICE" "$GB_DIR/$w.wav" "$w"; done
# カタカナの外来語（日本語の声）
make "Kyoko" "$GB_DIR/karaoke-ja.wav" "カラオケ"
make "Kyoko" "$GB_DIR/burokkorii-ja.wav" "ブロッコリー"
make "Kyoko" "$GB_DIR/banana-ja.wav" "バナナ"
make "Kyoko" "$GB_DIR/resutoran-ja.wav" "レストラン"
make "Kyoko" "$GB_DIR/toire-ja.wav" "トイレ"
make "Kyoko" "$GB_DIR/suniikaa-ja.wav" "スニーカー"
make "Kyoko" "$GB_DIR/oosutoraria-ja.wav" "オーストラリア"
make "Kyoko" "$GB_DIR/naasu-ja.wav" "ナース"

# 句動詞・コロケーション
make "$GB_VOICE" "$GB_DIR/pick-up.wav" "pick up"
make "$GB_VOICE" "$GB_DIR/turn-off.wav" "turn off"
make "$GB_VOICE" "$GB_DIR/wake-up.wav" "wake up"
make "$GB_VOICE" "$GB_DIR/give-up.wav" "give up"
make "$GB_VOICE" "$GB_DIR/put-on.wav" "put on"
make "$GB_VOICE" "$GB_DIR/find-out.wav" "find out"
make "$GB_VOICE" "$GB_DIR/come-back.wav" "come back"
make "$GB_VOICE" "$GB_DIR/run-out-of.wav" "run out of"
make "$GB_VOICE" "$GB_DIR/make-a-decision.wav" "make a decision"
make "$GB_VOICE" "$GB_DIR/take-a-photo.wav" "take a photo"
make "$GB_VOICE" "$GB_DIR/catch-a-cold.wav" "catch a cold"
make "$GB_VOICE" "$GB_DIR/heavy-rain.wav" "heavy rain"
make "$GB_VOICE" "$GB_DIR/strong-coffee.wav" "strong coffee"
make "$GB_VOICE" "$GB_DIR/pay-attention.wav" "pay attention"
make "$GB_VOICE" "$GB_DIR/miss-the-bus.wav" "miss the bus"
make "$GB_VOICE" "$GB_DIR/keep-a-promise.wav" "keep a promise"
make "$GB_VOICE" "$GB_DIR/take-off.wav" "take off"
make "$GB_VOICE" "$GB_DIR/get-on.wav" "get on"
make "$GB_VOICE" "$GB_DIR/look-forward-to.wav" "look forward to"
make "$GB_VOICE" "$GB_DIR/look-after.wav" "look after"
make "$GB_VOICE" "$GB_DIR/do-homework.wav" "do homework"
make "$GB_VOICE" "$GB_DIR/have-a-shower.wav" "have a shower"
make "$GB_VOICE" "$GB_DIR/fast-food.wav" "fast food"
make "$GB_VOICE" "$GB_DIR/break-the-rules.wav" "break the rules"
# イントネーションが出やすい会話の一言
make "$GB_VOICE" "$GB_DIR/i01.wav" "Can you pick me up at six?"
make "$GB_VOICE" "$GB_DIR/i02.wav" "Where did you find out?"
make "$GB_VOICE" "$GB_DIR/i03.wav" "You're coming back tomorrow, aren't you?"
make "$GB_VOICE" "$GB_DIR/i04.wav" "Please turn off the light."
make "$GB_VOICE" "$GB_DIR/i05.wav" "Don't give up!"
make "$GB_VOICE" "$GB_DIR/i06.wav" "We ran out of milk, bread and eggs."
make "$GB_VOICE" "$GB_DIR/i07.wav" "Did you take a photo?"
make "$GB_VOICE" "$GB_DIR/i08.wav" "I made a decision. I'm going to Delhi."
make "$GB_VOICE" "$GB_DIR/i09.wav" "Really? You caught a cold again?"
make "$GB_VOICE" "$GB_DIR/i10.wav" "Would you like strong coffee or tea?"
make "$GB_VOICE" "$GB_DIR/i11.wav" "Pay attention, please!"
make "$GB_VOICE" "$GB_DIR/i12.wav" "If we miss the bus, we'll be late."
# 聞き比べ：句動詞の強勢（good = 小辞に強勢、bad = 動詞に強勢）
pair "pv-pickup" "Please pick it [[emph +]]up[[emph -]]." "Please [[emph +]]pick[[emph -]] it up."
pair "pv-turnoff" "Turn [[emph +]]off[[emph -]] the light." "[[emph +]]Turn[[emph -]] off the light."
pair "pv-wakeup" "I wake [[emph +]]up[[emph -]] at six." "I [[emph +]]wake[[emph -]] up at six."
pair "pv-giveup" "Don't give [[emph +]]up[[emph -]]!" "Don't [[emph +]]give[[emph -]] up!"

echo
echo "完了。GitHub Desktop で Commit to main → Push origin を押すと、サイトの「♪ Listen」で流れます。"
