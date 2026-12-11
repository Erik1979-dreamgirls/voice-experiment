"""見本音声を Azure の音声合成（イギリス英語の声）で作るスクリプト

使い方（パソコンで1回だけ実行）:
  1. Python 3 を用意する（追加のライブラリは不要）
  2. 環境変数を設定する
       AZURE_SPEECH_KEY     : Azure Speech リソースのキー（発音評価と同じもの）
       AZURE_SPEECH_REGION  : リージョン（例：japaneast）
  3. voice-site フォルダで実行する
       python3 tools/make_native_tts.py
  4. docs/media/audio/ に stop.mp3、must-have-bought.mp3 などができる。
     これを S3 のサイト用バケットの media/audio/ にアップロードする。

注意：合成音声であり、実在のネイティブ話者の録音ではない。
公開ページでは「合成音声（Azure Neural TTS）」と明記すること。
"""
import os
import re
import sys
import urllib.error
import urllib.request
from xml.sax.saxutils import escape

VOICE = "en-GB-SoniaNeural"  # イギリス英語の女性の声。男性なら en-GB-RyanNeural など
RATE = "-10%"                # 少しゆっくり

ITEMS = [
    # 子音連結
    "stamp", "stop", "test", "fast", "string", "strong",
    "spoon", "slide", "plate", "splash", "spray",
    # 音節
    "competition", "information", "education", "station",
    "decision", "television", "picture", "future", "possible", "comfortable",
    # モダリティ
    "must have bought", "must have been", "should have gone",
    "could have been", "might have seen", "would have done",
]


def slug(w):
    return re.sub(r"[^a-z]+", "-", w.lower()).strip("-")


def main():
    key = os.environ.get("AZURE_SPEECH_KEY")
    region = os.environ.get("AZURE_SPEECH_REGION")
    if not key or not region:
        sys.exit("AZURE_SPEECH_KEY と AZURE_SPEECH_REGION を設定してください。")
    out_dir = os.path.join("docs", "media", "audio")
    os.makedirs(out_dir, exist_ok=True)
    url = f"https://{region}.tts.speech.microsoft.com/cognitiveservices/v1"

    for item in ITEMS:
        path = os.path.join(out_dir, slug(item) + ".mp3")
        if os.path.exists(path):
            print("skip (already exists):", path)
            continue
        ssml = (
            '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="en-GB">'
            f'<voice name="{VOICE}"><prosody rate="{RATE}">{escape(item)}</prosody></voice></speak>'
        )
        req = urllib.request.Request(
            url,
            data=ssml.encode("utf-8"),
            method="POST",
            headers={
                "Ocp-Apim-Subscription-Key": key,
                "Content-Type": "application/ssml+xml",
                "X-Microsoft-OutputFormat": "audio-24khz-96kbitrate-mono-mp3",
                "User-Agent": "voice-experiment-site",
            },
        )
        try:
            with urllib.request.urlopen(req, timeout=30) as r, open(path, "wb") as f:
                f.write(r.read())
            print("made:", path)
        except urllib.error.HTTPError as e:
            print("failed:", item, e.code, e.read()[:200])


if __name__ == "__main__":
    main()
