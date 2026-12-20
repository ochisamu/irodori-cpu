# Windows x64 で使う

このフォークは [irodori-cpu](https://github.com/nyosegawa/irodori-cpu) を Windows x64 で使えるようにした非公式版です。WSL や GPU は不要です。CharaDock で使う場合はアプリに同梱されるので、次の手順は必要ありません。

## ダウンロード

[Releases](https://github.com/ochisamu/irodori-cpu/releases) から同じ版の `irodori-cpu-windows-x64.zip` と `SHA256SUMS` を保存します。実行ファイルに電子署名はありません。PowerShell で ZIP のハッシュを確認してから展開します。

```powershell
$zip = 'irodori-cpu-windows-x64.zip'
if ((Get-FileHash $zip).Hash -ne ((Get-Content SHA256SUMS) -split ' ')[0]) { throw 'Digest mismatch' }
Expand-Archive $zip .\irodori
Set-Location .\irodori
.\irodori-cpu.exe --version
```

## 音声を作る

手元にある Irodori-TTS v5 Small、MF、PDD 2step、PDD 4step のいずれかの GGUF と、使用許諾のある参照音声を用意します。次の例は PDD 2step を使います。ファイル名を手元のものに変えてください。

```powershell
$model = '.\Irodori-TTS-1.3B-PDD-2step-v5-Q8_0.gguf'
.\irodori-cpu.exe voice --model $model .\参照.wav .\参照.voice.gguf
.\irodori-cpu.exe say $model --voice .\参照.voice.gguf --text "こんにちは。今日はどんな一日だった？" -o .\出力.wav
```

利用できる設定は `.\irodori-cpu.exe options $model --json` で確認できます。[worker](worker.md) では `--add-voice` に WAV を直接渡せます。モデルの自動取得、外部デコーダーの取得、HTTP サーバー、自動更新は含みません。

## ビルド

Linux で CMake、Ninja、Python 3、curl、xz を用意し、リポジトリのルートで `windows/build.sh` を実行します。スクリプトが LLVM-MinGW を取得してハッシュを検証し、`build/windows/` に ZIP と SHA256SUMS を作ります。
