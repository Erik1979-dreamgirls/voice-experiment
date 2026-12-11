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

## STEP 2：音声のみを聞いて録音

- 各話者のカードに「STEP 1 · Patterns A–D」と「STEP 2 · Listen only」のボタンがある。STEP 1 はこれまでのパターンA〜Dの録音（画面の上に「STEP 1 · Pattern A」などと表示）、STEP 2 は別の画面。
- 単語やフレーズは表示しない（「?」だけ）。「♪ Listen」で見本を何度でも聞いてから録音する。
- 27の語彙を1回ずつ録音する。ファイル名は「実験番号＋L－語彙」。例：`1L-stop.wav`、`2L-must-have-bought.wav`。
- 品質スコア・発音スコア・取り直しは STEP 1 と同じ。スコア画面の「STEP 1／STEP 2」ボタンで切り替える。
- 見本の音声がない場合はブラウザの読み上げで流れるので、本番の前にネイティブの見本（.wav）か合成音声（.mp3）を置いておくこと。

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

## AWS の設定手順

1. **録音保存用バケット**（例：`voice-exp-recordings`）を作る。
   - パブリックアクセスのブロック：すべてオン
   - デフォルト暗号化：オン、バージョニング：オン（撮り直しても前の録音が残る）
   - CORS：`aws/s3-cors.json`（`YOUR-SITE-DOMAIN` を差し替え）
2. **Lambda** を作る（Python 3.12、ハンドラ `upload_url.handler`）。
   - 環境変数：`BUCKET`＝録音保存用バケット名、`TOKEN`＝長いランダムな文字列
   - 実行ロールに `aws/lambda-policy.json` の権限を付ける
3. **API Gateway（HTTP API）**：`POST /upload-url` を Lambda につなぐ。CORS でサイトのドメインだけ許可（メソッド POST、ヘッダー content-type）。
4. **サイト配信**：サイト用バケットに `docs/` の中身を置き、CloudFront（OAC）で HTTPS 配信する。
5. `index.html` の `CONFIG.API_URL` に手順3のURLを入れて、もう一度アップロードする。
6. 現地の取りまとめ役に渡すリンク：`https://<サイトのドメイン>/?t=<TOKEN>`
7. 本番前に、協力者の家族のスマホ（iPhone の Safari、Android の Chrome）で、マイク許可・録音・保存ができるか試す。
8. 録音が終わったら、TOKEN を変えてリンクを無効にする。

## 録音のしかた（現地の取りまとめ役への説明用）

- 2人1組（話者と補助）で行う。補助が見本を再生し、話者が単語を言う。
- 静かな部屋で、スマホを口から20〜30cm離す。
- 見本の再生が終わってから Record を押す（見本の音が録音に入らないように）。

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
