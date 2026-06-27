#!/bin/bash

WATCH_DIR="/watch"
OUTPUT_DIR="/output"
PROCESSED_DIR="/processed"

# 必要なディレクトリが存在しない場合は作成
mkdir -p "$WATCH_DIR" "$OUTPUT_DIR" "$PROCESSED_DIR"

# エンコード処理を関数として定義
encode_video() {
    local FILE="$1"
    local filename=$(basename "$FILE")
    local extension="${filename##*.}"
    local filename_no_ext="${filename%.*}"

    # 拡張子を小文字にして判定（大文字拡張子にも対応）
    local ext_lower=$(echo "$extension" | tr '[:upper:]' '[:lower:]')

    # 対象の動画拡張子を指定
    if [[ "$ext_lower" =~ ^(mp4|mkv|avi|mov|ts)$ ]]; then
        echo "エンコードを開始します: $FILE"
        local output_file="$OUTPUT_DIR/${filename_no_ext}_hevc.mp4"

        # -nostdin: ffmpegが標準入力を消費してループが異常終了するのを防ぐ
        ffmpeg -hide_banner -nostdin -hwaccel qsv -qsv_device /dev/dri/renderD128 -i "$FILE" -c:v hevc_qsv -preset slow -look_ahead 1 -c:a copy "$output_file"

        if [ $? -eq 0 ]; then
            echo "エンコードが正常に完了しました: $output_file"
            # 処理済みファイルを移動
            mv "$FILE" "$PROCESSED_DIR/"
        else
            echo "エラー: エンコードに失敗しました: $FILE"
        fi
    fi
}

# 1. 初回起動時のスキャン（既に存在するファイルを即座に処理）
echo "既存ファイルの初回スキャンを開始します..."
for FILE in "$WATCH_DIR"/*; do
    if [ -f "$FILE" ]; then
        encode_video "$FILE"
    fi
done

# 2. フォルダの監視を開始（今後追加されるファイルを処理）
echo "フォルダの監視を開始します: $WATCH_DIR"
# close_writeに加え、別フォルダから瞬時に移動された場合を考慮してmoved_toも検知
inotifywait -m -e close_write,moved_to --format "%w%f" "$WATCH_DIR" | while read FILE; do
    encode_video "$FILE"
done
