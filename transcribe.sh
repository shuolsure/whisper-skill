#!/bin/bash
# whisper-transcribe - 音频转文字

set -e

WHISPER_MODEL="${WHISPER_MODEL:-$HOME/ggml-large-v3.bin}"
WHISPER_CLI="/opt/homebrew/opt/whisper-cpp/bin/whisper-cli"

if [ $# -lt 1 ]; then
    echo "用法: $0 <音频文件> [输出目录]"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_DIR="${2:-$(dirname "$INPUT_FILE")}"

if [ ! -f "$INPUT_FILE" ]; then
    echo "错误: 文件不存在 $INPUT_FILE"
    exit 1
fi

BASENAME=$(basename "$INPUT_FILE")
FILENAME="${BASENAME%.*}"
OUTPUT_FILE="$OUTPUT_DIR/${FILENAME}_转译"

# 转换格式
TEMP_WAV=""
if [[ "$INPUT_FILE" != *.wav ]]; then
    TEMP_WAV="/tmp/whisper_$$.wav"
    ffmpeg -y -i "$INPUT_FILE" -ar 16000 -ac 1 -c:a pcm_s16le "$TEMP_WAV" -v quiet
    AUDIO_FILE="$TEMP_WAV"
else
    AUDIO_FILE="$INPUT_FILE"
fi

# 转译
echo "正在转译: $INPUT_FILE"
$WHISPER_CLI -m "$WHISPER_MODEL" -f "$AUDIO_FILE" -l zh --output-txt --output-file "$OUTPUT_FILE" 2>&1 | grep -E "^(whisper_print_timings|main:|output_txt)" || true

# 清理
[ -n "$TEMP_WAV" ] && [ -f "$TEMP_WAV" ] && rm "$TEMP_WAV"

echo "完成: ${OUTPUT_FILE}.txt"