"""録音サイト用：アップロード用の署名付きURLを発行する Lambda（Python 3.12）

環境変数
  BUCKET : 録音を保存する非公開バケット名
  TOKEN  : 録音リンクに付ける合言葉（?t=... と同じ値）
"""
import hmac
import json
import os
import re

import boto3
from botocore.config import Config

s3 = boto3.client(
    "s3",
    region_name=os.environ["AWS_REGION"],
    config=Config(signature_version="s3v4"),
)
BUCKET = os.environ["BUCKET"]
TOKEN = os.environ["TOKEN"]
SPEAKERS = {"S1", "S2", "S3", "S4", "N1"}  # N1 = ネイティブ見本
# 資料の形式「実験番号 + 録音パターン - 単語」例：1A-stop、1B-must-have-bought
NAME = re.compile(r"^[0-9]{1,3}[ABCDLN]-[a-z]+(-[a-z]+){0,5}$")


def resp(code, obj):
    return {
        "statusCode": code,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(obj),
    }


def handler(event, context):
    try:
        body = json.loads(event.get("body") or "{}")
    except ValueError:
        return resp(400, {"error": "bad request"})

    token = str(body.get("token", ""))
    speaker = body.get("speaker")
    name = str(body.get("filename", ""))

    if not hmac.compare_digest(token, TOKEN) or speaker not in SPEAKERS:
        return resp(403, {"error": "forbidden"})
    if not NAME.match(name):
        return resp(400, {"error": "bad filename"})

    key = f"raw/{speaker}/{name}.wav"
    url = s3.generate_presigned_url(
        "put_object",
        Params={"Bucket": BUCKET, "Key": key, "ContentType": "audio/wav"},
        ExpiresIn=300,  # 5分間だけ有効
    )
    return resp(200, {"url": url, "key": key})
