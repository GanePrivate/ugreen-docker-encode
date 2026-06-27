FROM ubuntu:22.04

# タイムゾーン等のプロンプトを非表示にする設定
ENV DEBIAN_FRONTEND=noninteractive

# 必要なパッケージ（ffmpeg, intelメディアドライバ関連, inotify-tools）をインストール
# ※第12世代以降のQSVには libmfx-gen1.2 が必要です
RUN apt-get update && apt-get install -y \
    ffmpeg \
    intel-media-va-driver-non-free \
    libmfx1 \
    libmfx-gen1.2 \
    vainfo \
    inotify-tools \
    && rm -rf /var/lib/apt/lists/*

# 実行スクリプトをコピー
COPY watch.sh /usr/local/bin/watch.sh
RUN chmod +x /usr/local/bin/watch.sh

# スクリプトを実行
ENTRYPOINT ["/usr/local/bin/watch.sh"]
