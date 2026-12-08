# 音声実験 録音サイト（AWS版）

「How to record」資料の手順（Praatでの録音、パターンA〜D、ファイル名「1A-stop」）を、スマートフォンのブラウザでできるようにしたサイトです。4名（S1〜S4）それぞれの録音画面があります。

## ファイル構成

```
docs/index.html            録音サイト本体（これ1ファイルで動く）
docs/media/audio/          パターンBの見本音声  例：stop.mp3
docs/media/articulation/   パターンDの調音動画  例：st.mp4, str.mp4, pl.mp4, sp.mp4, spl.mp4, spr.mp4
lambda/upload_url.py       アップロード用URLを発行する Lambda
lambda/assess.py           発音評価（Azure AI Speech）を呼ぶ Lambda
tools/make_native_tts.py   見本音声を Azure の音声合成で作るスクリプト
tools/copy_native_to_site.sh  ネイティブ話者の録音を見本音声としてサイトにコピーするスクリプト
tools/make_native_mac.sh   Mac の音声で全項目の見本音声を作るスクリプト
aws/s3-cors.json           録音保存バケットの CORS 設定
aws/lambda-policy.json     Lambda に付ける権限
```

## GitHub Pages で画面を試す

1. このフォルダの中身を GitHub のリポジトリにアップロードする。
2. リポジトリの Settings → Pages で、Source を「Deploy from a branch」、Branch を `main`、フォルダを `/docs` にして保存する。
3. 数分後に `https://<ユーザー名>.github.io/<リポジトリ名>/` で録音サイトが開く。
4. API_URL が空なのでデモモードで動く。マイクでの録音、品質スコア、見本の読み上げ、スコア画面、STEP 1・STEP 2 は試せる。録音は端末内に残り、ダウンロードできる。AWS への保存と発音の採点は、AWS と Azure を設定してから。
5. 合言葉（TOKEN）や Azure のキーは、このリポジトリに書かないこと。

## 画面の流れ

1. トップで話者（S1〜S4）を選ぶ。各カードに進み具合が出る。
2. 1画面に1項目。パターンと単語を表示する。
   - A 文字を見て録音：単語を大きく表示
   - B 音声を聞いて録音：見本音声を再生（`media/audio/<単語>.mp3`）
   - C 発音動画を見て録音：Oxford Phonics World を新しいタブで開き、該当の音を再生してから戻る
   - D 調音動画を見て録音：調音動画を再生（`media/articulation/<音>.mp4`）
3. 「♪ Listen」で見本を聞く（パターンB・C・D。Aは文字だけの条件なので出さない）→ Record → 発音 → Stop →「▶ Play my recording」で自分の録音を聞き直す → Save & next。
   見本は `media/audio/<単語>.mp3` があればそれを再生し、なければブラウザの読み上げ（イギリス英語）で再生する。研究で条件をそろえるなら、全員同じ mp3 を置くのがおすすめ。ボタンを出すパターンは `CONFIG.LISTEN_IN` で変えられる。
   WAV（16bit、モノラル、ノイズ除去なし）で保存。
4. ファイル名は資料の形式どおり「実験番号＋パターン－単語」。例：`1A-stop.wav`。S3では `raw/S1/1A-stop.wav` に入る。
5. 途中でやめても、同じ端末なら続きから再開できる。

API_URL が空のときはデモモードになり、録音は端末内に残ってダウンロードできる。

## 5つのSTEPとアンケート

各話者のカードに STEP 1〜5 とアンケートのボタンがある。ボタンの（ ）は済んだ数／全体の数。

| STEP | 内容 | 項目数 | ファイル名の例 |
| --- | --- | --- | --- |
| STEP 1 | 単語を文字（A）・音声（B）で提示して録音。英語の全音素44語（子音24・母音12・二重母音8）＋子音連結11語＋音節10語＋ヒンディー語3語＋知らない日本語3語 | 142 | `1A-put.wav`、`1B-kal.wav` |
| STEP 2 | 子音連結の11語を、C 唇のアニメーション（正面）・D 舌のアニメーション（横からの断面図）・E 静止画（統制条件）で提示して録音。C・D・E は話者ごとにシャッフル | 33 | `1C-stop.wav`、`1D-spray.wav`、`1E-slide.wav` |
| STEP 3 | 知覚実験（ar）：聞いて選ぶ。録音なし。STEP 4 より先に行う | 32問 | `perception/S1/1P-ar.json` |
| STEP 4 | 文字を出さず、音声のみを聞いて録音。STEP 1 の27語（子音連結・音節・ヒンディー語・日本語）＋「ar」の10語（録音のあと「どの語に聞こえたか」を選ぶ）＋「rのまね」4項目（car・star をイギリス英語とアメリカ英語の見本でまねる）。STEP 3 を終えるまで押せない | 41 | `1L-tsukue.wav`、`1L-cart.wav`、`1L-car-us.wav` |
| STEP 5 | フレーズ（法助動詞＋完了形、A・B）と文（6文）を録音 | 18 | `1A-must-have-bought.wav`、`1S-s01.wav` |
| アンケート | STEP 5 のあとに別枠で回答（言語の背景、英語の使用、自己評価、各STEPの難しさ など16問） | 1 | `survey/S1/1Q-survey.json` |

- ヒンディー語（कल kal、खाना khānā、टमाटर ṭamāṭar）は母語の基準、日本語（つくえ、きって、きゅうり）は初めて聞く語として録る。英語ではないので発音スコアは出さない。見本はヒンディー語・日本語の音声（合成音声なら `tools/make_native_tts.py` で作れる）。
- STEP 3（知覚実験）の内容：Part 1 聞き分け（/ɑː/ と /æ/：cart–cat、heart–hat、park–pack、march–match、barn–ban、harm–ham／/ɑː/ と /ʌ/：cart–cut、heart–hut、bark–buck、barn–bun、march–much）、Part 2 rの有無（car、star、park、farm、arm をイギリス英語とアメリカ英語で）。1問2回まで再生、順番と選択肢の左右は話者ごとにシャッフル、途中で正誤は出さない。
- STEP 5 の文：s01 She must have bought a new car. ／ s02 You should have gone to the station. ／ s03 It could have been a big decision. ／ s04 He might have seen the picture on television. ／ s05 We would have done the test faster. ／ s06 Stop the cart near the park.
- STEP 3（聞き分け）を STEP 4（音声のみで発音）より先にするのは、同じ「ar」の語を先に何度も聞くと練習になり、聞き分けの成績が上がってしまうため。
- STEP 4 の「ar」の語は、どの語に聞こえたか（例：cart／cat／cut）も記録するので、同じ人・同じ語で知覚と発音を比べられる。
- 謝礼の「参加費」は STEP 1〜5 を1段階1,000ルピーとして数える案（アンケートは STEP 5 に含めて扱う）。
- ネイティブ見本（N1）は、英語の単語（44音素の語を含む）・フレーズ・知覚実験の語・STEP 5 の文の97項目を録る（ヒンディー語と日本語は録らない）。

## STEP 2 とプライミング効果の測定

ビデオ（動き）を見ると母音が長くなる効果を測るため、STEP 2 を次のように作っている。

- **条件**：C（唇の動き）・D（舌の動き）・E（動かない図＝統制）。3条件とも同じ単語・同じ見本音声。C・D と E の差が「動きを見たこと」の効果。STEP 1 の A（文字のみ）・B（音声のみ）が、見る前の基準になる。
- **アニメーション**：サイトに組み込んだ模式図（実際のMRIではない）。見本音声の長さに合わせて動かす。ゆっくり再生はしない（遅い見本そのものが母音を長くするため）。
- **順番**：C・D・E を話者ごとにシャッフルして混ぜる（同じ話者なら毎回同じ順番）。`CONFIG.STEP2_SHUFFLE` で切り替え。
- **記録**：録音ごとに `meta/S1/1M-stop-c.json` を保存する。中身は条件、単語、STEP 2 内の順番、見本を再生した回数、最後に見てから録音を始めるまでの時間（ms）、録音の長さ、有声区間の長さ、**母音の長さの推定値**、品質スコア、発音スコア。
- **母音の長さの推定値**：10ms ごとに「十分大きく、ゼロ交差率が低い」区間の最長の連続を母音とみなした目安。スコア画面の「Vowel (ms, est.)」にも出る。論文用の値は Praat で区切って測る。
- **分析の例**：母音の長さ ～ 条件（A・B・C・D・E）＋（1|話者）＋（1|単語）。見てから録音までの時間や再生回数も共変量に入れられる。

## 採点のフィードバックと取り直し

- 録音を止めると、その場で「録音品質スコア」（100点満点）と直し方が出る。80点以上は Good、60〜79点は Check、60点未満は Record again（取り直し推奨）。
- 判定するのは録音の品質：声が入っているか、小さすぎないか、音割れ、周りの雑音、長すぎないか。発音が正しいかどうかは判定しない。
- 「Scores」画面で、話者ごとに全項目の点数・状態・平均点・取り直し件数を一覧できる。「Record again」で、その項目だけ取り直してスコア画面に戻る。
- スコアは録音した端末に保存される。取り直した録音は S3 の同じ名前に上書きされる（バージョニングで前の版も残る）。

## 発音の採点（外部サービス：Azure AI Speech の発音評価）

- 録音を止めると、品質スコアに続いて「Pronunciation」の点数（100点満点）が出る。内訳は Accuracy（正確さ）、Fluency（流暢さ）、Completeness（全部言えたか）。単語ごとの点数と誤りの種類（Mispronunciation＝発音の誤り、Omission＝抜け など）、点数の低い音素も表示する。
- 総合の判定（Good／Check／Record again）は、品質スコアと発音スコアの低いほうで決まる。スコア画面に「Pron.」列と平均点を表示する。
- 仕組み：ブラウザで 16kHz・モノラルの WAV を作り、`lambda/assess.py` に送る。Lambda が Azure の「短い音声用 REST API」に、見本テキスト（単語・フレーズ）と一緒に送り、結果を返す。結果は S3 の `scores/S1/1A-stop.json` にも保存される。Azure のキーはブラウザに出さない。
- 評価の英語は既定でイギリス英語（`LOCALE=en-GB`）。アメリカ英語なら `en-US`。
- 1回の録音は30秒以内（Azure の発音評価の上限）。

### 設定手順

1. Azure ポータルで Speech リソースを作り、キーとリージョンを控える。
2. Lambda をもう1つ作る（Python 3.12、ハンドラ `assess.handler`、タイムアウト30秒）。
   - 環境変数：`BUCKET`、`TOKEN`（録音用と同じ）、`AZURE_SPEECH_KEY`、`AZURE_SPEECH_REGION`、`LOCALE`
   - 実行ロールに `aws/lambda-policy.json` の権限（`scores/*` への書き込みを含む）を付ける
3. API Gateway に `POST /assess` を追加し、この Lambda につなぐ。
4. `index.html` の `CONFIG.ASSESS_URL` にそのURLを入れる。空のままなら発音の採点は出ない。

### 注意

- 録音が Microsoft（Azure）にも送られるため、同意書に「発音評価のために外部サービス（Microsoft Azure）で音声を処理すること」を書き、4名（未成年は親）の同意を得てから使う。
- 自動採点はネイティブ話者の発音を基準にした目安で、インド英語の特徴も「誤り」として低く出ることがある。研究での判定は研究者が録音を聞いて確認する。
- 料金は録音1回ごとにかかる（取り直しも含む）。Azure の料金ページで確認すること。

## 準備するもの

- **録音順**：`index.html` の `TRIALS` を Excel の順番に並べ替える。Japanese、/s/、/t/ のセットの単語も追加する。
- **実験番号**：`SPEAKERS` の `exp` を Excel の番号にする（初期値 1〜4）。
- **パターンBの見本音声**：Quizlet の音声は使えないので、自分で録音した見本音声を mp3 で用意する。
- **パターンDの調音動画**：USB の「Hayami Lab Experiment → Video」の動画を、音ごとに名前を付けて mp4 で置く。研究室に公開・配信の権利があるか確認すること。
- **パターンC**：Oxford Phonics World の動画はリンクで開くだけにする。ダウンロード、埋め込み、再配布はしない。

## AWS の設定手順（サイトは GitHub Pages のまま）

サイトは GitHub Pages で配信し、AWS には録音の保存先だけを置く。リージョンはすべて東京（ap-northeast-1）。

1. **録音保存用の S3 バケット**（例：`voice-exp-recordings-kondo`）を作る。
   - パブリックアクセスをすべてブロック：オン。バージョニング：有効。デフォルト暗号化：SSE-S3
   - 「アクセス許可」→「CORS」に `aws/s3-cors.json` を貼り、（サイトのドメイン `https://erik1979-dreamgirls.github.io` は記入済み）
2. **Lambda 関数 `voice-upload-url`** を作る（Python 3.12、「基本的な Lambda アクセス権限で新しいロールを作成」）。
   - コードエディタでファイル名を `upload_url.py` にして `lambda/upload_url.py` の中身を貼り、Deploy
   - 「ランタイム設定」→ ハンドラを `upload_url.handler` にする
   - 「設定」→「環境変数」：`BUCKET`＝手順1のバケット名、`TOKEN`＝長いランダムな文字列（例：`openssl rand -hex 16` の結果）
   - 「設定」→「アクセス権限」→ 実行ロールを開き、インラインポリシーとして `aws/lambda-policy.json` を追加（`YOUR-RECORDINGS-BUCKET` をバケット名に）
3. **API Gateway（HTTP API）** を作る。統合＝手順2の Lambda、ルート＝`POST /upload-url`、ステージ＝`$default`（自動デプロイ）。
   - CORS：Allow origin `https://erik1979-dreamgirls.github.io`、Allow methods `POST`、Allow headers `content-type`
   - 表示される「呼び出し URL」を控える
4. **（任意）発音評価**：Lambda `voice-assess` を同じ手順で作る（`lambda/assess.py`、ハンドラ `assess.handler`、タイムアウト30秒）。環境変数は `BUCKET`、`TOKEN`（手順2と同じ値）、`AZURE_SPEECH_KEY`、`AZURE_SPEECH_REGION`。同じ API に `POST /assess` を追加する。
5. **サイトの設定**：`docs/index.html` の `CONFIG.API_URL` に `<呼び出し URL>/upload-url`、使う場合は `CONFIG.ASSESS_URL` に `<呼び出し URL>/assess` を入れ、commit・push する。TOKEN と Azure のキーはコードに書かない。
6. **参加者に送るリンク**：`https://erik1979-dreamgirls.github.io/voice-experiment/?t=<TOKEN>&v=5`（S1 だけの画面にするときは `&s=S1`）
7. **動作確認**：そのリンクで1語録音し、S3 の `raw/S1/`（録音）と `meta/S1/`（記録）にファイルができるか確かめる。インドの家族のスマホ（Android の Chrome、iPhone の Safari）でも試す。
8. **費用の見張り**：Billing →「Budgets」で月 $5 の予算アラートを設定する。録音は4人で数GB程度。
9. **終わったら**：Lambda の `TOKEN` を別の値に変えて、リンクを無効にする。

## 録音のしかた（現地の取りまとめ役への説明用）

- 2人1組（話者と補助）で行う。補助が見本を再生し、話者が単語を言う。
- 静かな部屋で、スマホを口から20〜30cm離す。
- 見本の再生が終わってから Record を押す（見本の音が録音に入らないように）。

## 見本音声をすぐ入れる（Mac の音声で作る）

Mac なら、ターミナルで `bash tools/make_native_mac.sh` を実行するだけで、全項目の見本音声（イギリス英語 Daniel、アメリカ英語 Samantha、ヒンディー語 Lekha、日本語 Kyoko）が `media/audio/` と `media/audio-us/` に WAV で作られる。GitHub Desktop なら「Repository」→「Open in Terminal」で開き、実行後に Commit → Push する。合成音声なので、ネイティブ話者（N1）の録音ができたら同じ名前のファイルで置き換える。

## ネイティブの見本音声

「♪ Listen」で流れる見本は、`media/audio/<語彙>.wav` → `.mp3` → ブラウザの読み上げ、の順で探して再生する。ネイティブの見本は次のどちらかで用意する。

### 方法1：ネイティブ話者に録音サイトで録ってもらう（研究におすすめ）

1. トップ画面の下の「Model voice · native speaker」にある N1 のカードから録音する。ネイティブ話者に渡すときは、リンク `https://<サイトのドメイン>/?t=<TOKEN>&s=N1` を使うと、N1 のカードだけが出る。
2. 27の語彙を1回ずつ録音する。品質スコアと発音スコアも出るので、取り直しもできる。録音は `raw/N1/0N-stop.wav` のように保存される。
3. 録り終えたら、`bash tools/copy_native_to_site.sh <録音用バケット> <サイト用バケット>` で、サイトの `media/audio/stop.wav` などにコピーする。CloudFront で `/media/audio/*` を無効化する。
4. ネイティブ話者にも同意書（録音、公開、外部サービスでの処理）と謝礼が必要。

### 方法2：Azure の音声合成で作る（すぐ用意できる代わりの方法）

1. `AZURE_SPEECH_KEY` と `AZURE_SPEECH_REGION` を設定し、`python3 tools/make_native_tts.py` を実行する。
2. `docs/media/audio/` に `stop.mp3` などができるので、サイト用バケットの `media/audio/` にアップロードする。
3. 合成音声なので、公開ページでは「合成音声（Azure Neural TTS, en-GB）」と明記する。

両方ある場合は、ネイティブ話者の録音（.wav）が優先される。

## 日本語版（日本語学習者用）

日本語版は別のリポジトリ `voice-experiment-ja` にあります（https://erik1979-dreamgirls.github.io/voice-experiment-ja/）。録音の保存先（AWS の Lambda）は英語版と共通で、話者 J1〜J8・JN と locale=ja-JP の発音評価に対応しています。

## 第1段階28回（2セット×14回）と第2段階5回（2027年度）の構成（1回60分・1,000円）

各セットは13回の実験＋1回のアンケート。参加者は1日1回ずつ行う（前の回の翌日以降に開く。Day 13 は Day 11 の3日後から、Day 26 は Day 24 の3日後から）。実施は2026年12月28日〜2027年1月末。確認用に日付の制限を外すときは URL に `?test=1` を付ける。

| 回 | 内容 | 4条件 | 講座 | 絵（命名・描写） | 録音 | 聞き分け・聞き比べ |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Set 1 · Pre-test · Words | ○ |  | 19・0 | 183 | ― |
| 2 | Set 1 · Pre-test · Listening and imitation |  |  | 0・0 | 97 | 94 |
| 3 | Set 1 · Animations, passage and pictures |  |  | 12・2 | 131 | ― |
| 4 | Set 1 · Lesson 1 and practice | ○ | 1 | 19・0 | 106 | 74 |
| 5 | Set 1 · Lesson 2 and practice |  | 2 | 0・0 | 74 | 74 |
| 6 | Set 1 · Lesson 3 and practice |  | 3 | 0・0 | 74 | 74 |
| 7 | Set 1 · Lesson 4 and practice | ○ | 4 | 19・0 | 106 | 74 |
| 8 | Set 1 · Lesson 5 and practice |  | 5 | 0・0 | 74 | 74 |
| 9 | Set 1 · Lesson 6 and practice |  | 6 | 0・0 | 74 | 74 |
| 10 | Set 1 · Lesson 7 and practice | ○ | 7 | 19・0 | 106 | 74 |
| 11 | Set 1 · Post-test | ○ |  | 31・2 | 187 | 94 |
| 12 | Set 1 · Transfer test (new words and pictures) |  |  | 12・1 | 67 | 54 |
| 13 | Set 1 · Retention test (3+ days after Day 11) | ○ |  | 31・2 | 187 | 94 |
| 14 | Set 1 · Survey and picture talk |  |  | 24・3 | 48 | 56 |
| 15 | Set 2 · Pre-test · Words, passage and pictures | ○ |  | 28・2 | 141 | ― |
| 16 | Set 2 · Pre-test · Listening and imitation |  |  | 0・0 | 80 | 106 |
| 17 | Set 2 · Lesson 8 · v and w |  | 8 | 0・0 | 44 | 42 |
| 18 | Set 2 · Lesson 9 · th | ○ | 9 | 19・0 | 124 | 66 |
| 19 | Set 2 · Lesson 10 · s, sh, z, j and the sound in 'measure' |  | 10 | 0・0 | 44 | 54 |
| 20 | Set 2 · Lesson 11 · p, t, k: a puff of air |  | 11 | 0・0 | 46 | 48 |
| 21 | Set 2 · Lesson 12 · Vowels: heard, full, bed, day, go | ○ | 12 | 19・0 | 124 | 72 |
| 22 | Set 2 · Lesson 13 · Stress, weak forms and intonation |  | 13 | 0・0 | 42 | 48 |
| 23 | Set 2 · Review of Lessons 8–13 |  |  | 11・0 | 53 | 106 |
| 24 | Set 2 · Post-test | ○ |  | 28・2 | 141 | 106 |
| 25 | Set 2 · Transfer test (new words and pictures) |  |  | 8・1 | 55 | 54 |
| 26 | Set 2 · Retention test (3+ days after Day 24) | ○ |  | 28・2 | 141 | 106 |
| 27 | Set 2 · Final test (Set 1 and Set 2) | ○ |  | 40・2 | 159 | 94 |
| 28 | Set 2 · Survey and picture talk |  |  | 19・3 | 84 | 48 |
| 29 | FY2027 · Session 1 · Long-term follow-up (from 2027-05-10) | ○ |  | 19・1 | 130 | 80 |
| 30 | FY2027 · Session 2 · Long-term follow-up (from 2027-07-12) | ○ |  | 19・1 | 127 | 80 |
| 31 | FY2027 · Session 3 · Long-term follow-up (from 2027-09-13) | ○ |  | 19・1 | 130 | 80 |
| 32 | FY2027 · Session 4 · Long-term follow-up (from 2027-11-15) | ○ |  | 19・1 | 127 | 80 |
| 33 | FY2027 · Session 5 · Long-term follow-up (from 2028-01-17) | ○ |  | 19・1 | 168 | 80 |

- 第1段階（Day 1〜28）：1人あたり録音2792、聞き分け・聞き比べ1860問。謝礼は1回1,000円×28回＝28,000円（4人で112,000円）。
- 第2段階（2027年度、Day 29〜33）：5回、約2か月おき（開く日：2027-05-10、07-12、09-13、11-15、2028-01-17。それより前は押せない）。1人あたり録音682、聞き分け・聞き比べ400問。各回は同じ物差し（4条件の比較19語、長期テスト、f/v/b/p/r/l/n/m の聞き分け54、聞き比べ24）で測り、第5回の最後にアンケート（`1Q-survey3.json`）。謝礼は第1段階とは別に申請する（1,000円×5回×4人＝20,000円、4回なら16,000円）。4回で終える場合は第5回を行わず、アンケートを第4回のあとに別に送る。

- **1人ずつ専用の画面**：参加者にはそれぞれ自分のリンクを送る（例：`…/voice-experiment/?s=S2&t=<トークン>`）。画面にはその人の28回だけが出る。`s` がないときは S1。
- **f・v・b・p・r・l・n・m の聞き分け**（27ペア＝54問、答えは見せない）：Day 12 と Day 25 で全問（2時点の比較）、Day 22 と Day 28 で12問ずつ。比較課題の共通5語に出る音。
- **4条件の比較**（Day 1・4・7・10・11・13・15・18・21・24・26・27 と2027年度の5回、計17時点の最初）：同じ19語（police・banana・refrigerator・toilet・suitcase・dentist・restaurant・Australia・mouse・nurse・hospital・sneaker・fan・van・pen・ring・lamp・moon・nose）を、G 絵のみ → A 文字のみ → L 音声のみ → B 文字＋音声 の順に録音する。ファイル名は `1G-police-pr4`、2027年度は `1G-police-pry1` など。
- **句動詞・コロケーション**：16（pick up、turn off、make a decision、take a photo など）を Day 3（事前）・11（事後）・13（保持）・27（最終）で読み、Day 5・6・8・9 で8つずつ聞いてまねる。練習しない8つ（take off、look after、do homework など）は Day 12 の転移テストだけ。
- **イントネーションが出やすい会話の一言**：12文（Can you pick me up at six? / Where did you find out? / You're coming back tomorrow, aren't you? など）。画面には型を出さず「友だちに話すように」とだけ出す。テストの日は文字を見て読み（`1S-i01-post`）、練習日は聞いてまねる（6文ずつ）。聞き比べに句動詞の強勢（pick it UP と PICK it up）の4問を追加。
- **聞く速さ**：見本の音声と読み上げは「🐢 Slow」で0.8倍（音の高さは変えない）にできる（はじめは on）。文章は短く区切り直した（The North Wind and the Sun は15、文章Bは12）。英語の説明は10語前後に短くした。聞き分けは答えてから次の問題まで1秒、聞き比べの A と B の間は1.3秒あける。見本音声は1分135語で作る（`RATE=120 ./tools/make_native_mac.sh` で変えられる）。区切りを変えた文章と説明の音声は `FORCE=1 ./tools/make_native_mac.sh` で作り直す。
- **上に戻る**：どの画面もいちばん下に「↑ Back to top · 上に戻る」ボタンがある。
- **付属の動画**（任意）：「聞こえのしくみ」（6場面）、「調音のまとめ」（8場面、ヒンディー語との違いを含む）、「強勢・リズム・イントネーション」（5場面）。アニメーション・字幕・読み上げで再生し、動画ファイルは使わない。ホームの下と休憩画面から見られる。見た回数を端末に記録する。
- **アンケート**：Day 14 は約55項目（背景・英語の使用・態度・音ごとの自己評価・サイトの使いやすさ）、Day 28 は約60項目（講座1〜13の評価・課題ごとの役立ち度・気づき）、2027年度第5回は約50項目（使用・態度・自己評価・役立ち度）。
- **例**：新しい種類の課題（絵の命名・絵の描写・英語の説明・ヒンディー語）の最初の項目に、答え方の例を開いた状態で出す（例の語は apple・cow・dog・water・bus stop で、課題には出てこない）。2問目以降は「Example · 例」を押すと開く。
- **休憩**：その日の課題が半分終わったところで、呼吸とストレッチのアニメーションの休憩画面（2分、1分たつと続けられる）を1回出す。休憩の長さは端末に記録する（`break_<話者>_<回>`）。
- **その日のふり返り**：各回の最後に、録音の数・録音の質の平均・聞き分けの正答率（Day 2 との比較）を出す。テストの日も項目ごとの答えは見せない。
- **意味から言う課題**（Day 2・16・28・33 の最初）：同じ19語を、R 英語の定義を聞いて（`1R-police-mn2`、音声 `media/audio/def-police.wav`）、H ヒンディー語を見て（`1H-police-mn2`）英語で言う。ヒンディー語訳は実施前に取りまとめ役に確認してもらう。
- **カタカナの外来語**（STEP 1・4）：カラオケ・ブロッコリー・バナナ・レストラン・トイレ・スニーカー・オーストラリア・ナース。日本語の声（Kyoko）で見本を作る。
- Lambda のファイル名チェックは `[ABCDEGHLNRS]`（G = 絵、R = 定義、H = ヒンディー語）。
- **絵の命名・描写**：絵はこのサイトのために描いたもので、文字は入れない。描写は30秒の準備のあと最大45秒（45秒で自動的に止まる）。ファイル名は `1G-pic-hat-post`、`1G-scene-kitchen-post` など。Azure の評価はしない。
- **転移テスト**（Day 12・25）：練習していない新しい語・文・絵・場面で、学んだことが広がるかを見る。
- **アンケート**：Day 14 は `survey/S1/1Q-survey.json`、Day 28 は `1Q-survey2.json`。講座ごとの役立ち度、絵の課題の難しさ、1回にかかった時間などを聞く。
- `lambda/upload_url.py` と `lambda/assess.py` を更新してから AWS に上げ直す。

## AWS の設定手順（サイトは GitHub Pages のまま）

サイトは GitHub Pages で配信し、AWS には録音の保存先だけを置く。リージョンはすべて東京（ap-northeast-1）。

1. **録音保存用の S3 バケット**（例：`voice-exp-recordings-kondo`）を作る。
   - パブリックアクセスをすべてブロック：オン。バージョニング：有効。デフォルト暗号化：SSE-S3
   - 「アクセス許可」→「CORS」に `aws/s3-cors.json` を貼り、（サイトのドメイン `https://erik1979-dreamgirls.github.io` は記入済み）
2. **Lambda 関数 `voice-upload-url`** を作る（Python 3.12、「基本的な Lambda アクセス権限で新しいロールを作成」）。
   - コードエディタでファイル名を `upload_url.py` にして `lambda/upload_url.py` の中身を貼り、Deploy
   - 「ランタイム設定」→ ハンドラを `upload_url.handler` にする
   - 「設定」→「環境変数」：`BUCKET`＝手順1のバケット名、`TOKEN`＝長いランダムな文字列（例：`openssl rand -hex 16` の結果）
   - 「設定」→「アクセス権限」→ 実行ロールを開き、インラインポリシーとして `aws/lambda-policy.json` を追加（`YOUR-RECORDINGS-BUCKET` をバケット名に）
3. **API Gateway（HTTP API）** を作る。統合＝手順2の Lambda、ルート＝`POST /upload-url`、ステージ＝`$default`（自動デプロイ）。
   - CORS：Allow origin `https://erik1979-dreamgirls.github.io`、Allow methods `POST`、Allow headers `content-type`
   - 表示される「呼び出し URL」を控える
4. **（任意）発音評価**：Lambda `voice-assess` を同じ手順で作る（`lambda/assess.py`、ハンドラ `assess.handler`、タイムアウト30秒）。環境変数は `BUCKET`、`TOKEN`（手順2と同じ値）、`AZURE_SPEECH_KEY`、`AZURE_SPEECH_REGION`。同じ API に `POST /assess` を追加する。
5. **サイトの設定**：`docs/index.html` の `CONFIG.API_URL` に `<呼び出し URL>/upload-url`、使う場合は `CONFIG.ASSESS_URL` に `<呼び出し URL>/assess` を入れ、commit・push する。TOKEN と Azure のキーはコードに書かない。
6. **参加者に送るリンク**：`https://erik1979-dreamgirls.github.io/voice-experiment/?t=<TOKEN>&v=5`（S1 だけの画面にするときは `&s=S1`）
7. **動作確認**：そのリンクで1語録音し、S3 の `raw/S1/`（録音）と `meta/S1/`（記録）にファイルができるか確かめる。インドの家族のスマホ（Android の Chrome、iPhone の Safari）でも試す。
8. **費用の見張り**：Billing →「Budgets」で月 $5 の予算アラートを設定する。録音は4人で数GB程度。
9. **終わったら**：Lambda の `TOKEN` を別の値に変えて、リンクを無効にする。

## 録音のしかた（現地の取りまとめ役への説明用）

- 2人1組（話者と補助）で行う。補助が見本を再生し、話者が単語を言う。
- 静かな部屋で、スマホを口から20〜30cm離す。
- 見本の再生が終わってから Record を押す（見本の音が録音に入らないように）。

## 見本音声をすぐ入れる（Mac の音声で作る）

Mac なら、ターミナルで `bash tools/make_native_mac.sh` を実行するだけで、全項目の見本音声（イギリス英語 Daniel、アメリカ英語 Samantha、ヒンディー語 Lekha、日本語 Kyoko）が `media/audio/` と `media/audio-us/` に WAV で作られる。GitHub Desktop なら「Repository」→「Open in Terminal」で開き、実行後に Commit → Push する。合成音声なので、ネイティブ話者（N1）の録音ができたら同じ名前のファイルで置き換える。

## ネイティブの見本音声

「♪ Listen」で流れる見本は、`media/audio/<語彙>.wav` → `.mp3` → ブラウザの読み上げ、の順で探して再生する。ネイティブの見本は次のどちらかで用意する。

### 方法1：ネイティブ話者に録音サイトで録ってもらう（研究におすすめ）

1. トップ画面の下の「Model voice · native speaker」にある N1 のカードから録音する。ネイティブ話者に渡すときは、リンク `https://<サイトのドメイン>/?t=<TOKEN>&s=N1` を使うと、N1 のカードだけが出る。
2. 27の語彙を1回ずつ録音する。品質スコアと発音スコアも出るので、取り直しもできる。録音は `raw/N1/0N-stop.wav` のように保存される。
3. 録り終えたら、`bash tools/copy_native_to_site.sh <録音用バケット> <サイト用バケット>` で、サイトの `media/audio/stop.wav` などにコピーする。CloudFront で `/media/audio/*` を無効化する。
4. ネイティブ話者にも同意書（録音、公開、外部サービスでの処理）と謝礼が必要。

### 方法2：Azure の音声合成で作る（すぐ用意できる代わりの方法）

1. `AZURE_SPEECH_KEY` と `AZURE_SPEECH_REGION` を設定し、`python3 tools/make_native_tts.py` を実行する。
2. `docs/media/audio/` に `stop.mp3` などができるので、サイト用バケットの `media/audio/` にアップロードする。
3. 合成音声なので、公開ページでは「合成音声（Azure Neural TTS, en-GB）」と明記する。

両方ある場合は、ネイティブ話者の録音（.wav）が優先される。

## 日本語版（日本語学習者用）

日本語版は別のリポジトリ `voice-experiment-ja` にあります（https://erik1979-dreamgirls.github.io/voice-experiment-ja/）。録音の保存先（AWS の Lambda）は英語版と共通で、話者 J1〜J8・JN と locale=ja-JP の発音評価に対応しています。

## 12回（2週間、1回約60分）の構成

参加者は Day 1〜12 を1日1回ずつ行う（前の回の翌日以降に開く。Day 12 は Day 11 の3日後から）。確認用に日付の制限を外すときは URL に `?test=1` を付ける。

| 日（14日間） | 回 | 内容 | 録音 | 聞き分け |
| --- | --- | --- | --- | --- |
| 1 | Day 1 | 事前テスト：単語91、文章「The North Wind and the Sun」、自由発話1 | 93 | ― |
| 2 | Day 2 | 聞き分け66 → 聞いてまねる51、自由発話2 | 53 | 66 |
| 3 | Day 3 | アニメーション33、句と文47、自由発話1 | 81 | ― |
| 4–10 | Day 4–10 | 練習×7：答えつきの聞き分け92 → 聞いてまねる60、自由発話1 | 各61 | 各92 |
| 11 | Day 11 | 事後テスト：単語24＋まね51＋文15＋文章（事前と同じ）、聞き分け66、アンケート | 91 | 66 |
| 12–13 | ― | 休み | | |
| 14 | Day 12 | 保持テスト：Day 11 と同じ | 91 | 66 |

1人あたり録音836（うち自由発話11、各1〜2分）、聞き分け842問。謝礼は1回 ₹1,300（約2,240円）。
自由発話はファイル名 `1S-talk01` など、文章は `1S-north-wind-pre`／`-post`／`-ret`。どちらも Azure の発音評価はしない（文章は30秒を超えるため）。
