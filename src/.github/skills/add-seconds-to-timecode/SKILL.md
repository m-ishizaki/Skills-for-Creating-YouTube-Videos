---
name: add-seconds-to-timecode
description: 'タイムコード（mm:ss形式）ファイルの全行に指定秒数を加算。Use when: タイムスタンプの時間軸調整、動画編集での同期修正、字幕の時間ズレ補正が必要な場合'
argument-hint: 'ファイルパスと加算秒数（オプション、デフォルト: 2秒）'
---

# タイムコード調整スキル

タイムコード（mm:ss形式）で始まる行に、指定秒数を加算するスキルです。

## 使用場面

- 動画の時間軸をシフトさせたい
- 字幕やタイムテーブルの時間ズレを修正したい
- 複数のタイムコード行を一括で調整したい

## 処理内容

- 行の先頭が `mm:ss` で始まる行を検出
- 指定秒数を加算
- 秒数が 60 を超えた場合は自動的に分に繰り上げ
- ファイルを上書き保存

## 実行方法

### スクリプト実行例

```powershell
& ".\.github\skills\add-seconds-to-timecode\scripts\adjust-timecode.ps1" -FilePath "captions.txt" -SecondsToAdd 2
```

### パラメータ

- `FilePath` (必須): 調整対象ファイルのパス
- `SecondsToAdd` (オプション): 加算秒数。デフォルト値は 2 秒

### 出力例

```
✓ Timecodes adjusted: +2 seconds added to captions.txt
```

## 対応フォーマット

mm:ss の形式で行が始まるテキストファイル（字幕、タイムテーブル、トランスクリプト等）

```
00:02 オープニング
00:22 導入
00:46 本編開始
```

## スクリプト

[adjust-timecode.ps1](./scripts/adjust-timecode.ps1)
