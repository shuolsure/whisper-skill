# whisper - 音频转文字

使用 whisper.cpp 将音频文件转换为文字稿。

## 使用

```
/whisper <音频文件路径>
```

## 执行步骤

1. 获取音频文件路径（用变量处理含特殊字符的文件名）：
   ```bash
   FILE=$(ls /path/to/*.m4a | head -1)
   ```
2. 如果音频不是 wav 格式，用 ffmpeg 转换：
   ```bash
   ffmpeg -i "$FILE" -ar 16000 -ac 1 -c:a pcm_s16le /tmp/temp.wav
   ```
3. 运行 whisper-cli 转译：
   ```bash
   /opt/homebrew/opt/whisper-cpp/bin/whisper-cli -m ~/ggml-large-v3.bin -f /tmp/temp.wav -l zh --output-txt --output-file <输出文件>
   ```
4. 删除临时 wav 文件
5. 返回结果文件路径

## 模型

默认使用 `~/ggml-large-v3.bin`（large-v3，中文效果最佳）

可选其他模型：
- `ggml-small.bin` - 更快，精度稍低
- `ggml-medium.bin` - 平衡