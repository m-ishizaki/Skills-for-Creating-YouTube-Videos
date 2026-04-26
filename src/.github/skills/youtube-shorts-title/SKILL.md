---
name: youtube-shorts-title
description: 'タイムコード付き字幕ファイルを YouTube Short タイトル形式に変換。先頭の mm:ss 削除、末尾にハッシュタグ追加。Use when: YouTube Short 動画のタイトル一覧を生成したい、タイムコード付きファイルを投稿用に変換したい場合'
argument-hint: 'ソースファイル名を指定。例: captions.txt または my-subtitles.srt'
user-invocable: true
---

# YouTube Shorts Title Generator

YouTube Short 動画用のタイトル一覧を、タイムコード付き字幕ファイルから自動生成する Skill です。

## When to Use

- 字幕ファイル（`captions.txt`、`captions.srt` など）を YouTube Short タイトル形式に変換したいとき
- タイムコード（`mm:ss`）を削除し、内容と関連ハッシュタグのみを抽出したいとき
- 複数の動画投稿タイトルを一括生成したいとき
- C# Tokyo やコミュニティ関連タイトルに自動ハッシュタグを付与したいとき

## Input

タイムコード付きの字幕ファイル：

```
00:02 配信開始 C# 東京イベントのオープニング
00:22 冒頭あいさつ 今回テーマと参加者への感謝を共有
01:19 参加導線案内 Compass と Slack の利用方法を案内
```

## Output

YouTube Short タイトル形式（タイムコードなし、ハッシュタグ付き）：

```
配信開始 C# 東京イベントのオープニング #csharp #dotnet #プログラミング #csharptokyo
冒頭あいさつ 今回テーマと参加者への感謝を共有 #csharp #dotnet #プログラミング #csharptokyo
参加導線案内 Compass と Slack の利用方法を案内 #csharp #dotnet #プログラミング #csharptokyo
```

## Procedure

### 方法 1: PowerShell スクリプト直接実行

1. ターミナルで PowerShell を開く
2. 以下コマンドを実行：

```powershell
& "{{スキルパス}}\scripts\generate-shorts-title.ps1" -SourceFile "captions.txt"
```

### 方法 2: 出力ファイル名をカスタマイズ

```powershell
& "{{スキルパス}}\scripts\generate-shorts-title.ps1" `
    -SourceFile "captions.txt" `
    -OutputFile "my-shorts-titles.txt"
```

### 方法 3: ハッシュタグをカスタマイズ

```powershell
& "{{スキルパス}}\scripts\generate-shorts-title.ps1" `
    -SourceFile "captions.txt" `
    -Hashtags " #dotnet #azure #mslearn"
```

## Default Behavior

| パラメータ | デフォルト値 |
|-----------|-----------|
| **SourceFile** | 必須（指定が必要） |
| **OutputFile** | `{{ソースファイル名}}_shorttitle.{{拡張子}}` |
| **Hashtags** | ` #csharp #dotnet #プログラミング #csharptokyo` |

## Output Format

- **行形式**: `タイトル + 内容 + ハッシュタグ`
- **タイムコード**: 完全に削除（`mm:ss ` パターンを正規表現で抽出）
- **エンコーディング**: UTF-8（日本語対応）
- **改行**: 元ファイルと同じ行数を保持

## Supported Input Files

- `captions.txt` — プレーンテキスト字幕
- `captions.srt` — SubRip 字幕フォーマット
- `captions.sbv` — YouTube 字幕フォーマット
- `captions.vtt` — WebVTT 字幕フォーマット
- その他タイムコード付きテキストファイル

## Tips

- 出力ファイルは同じディレクトリに作成されます
- 元のファイルは変更されません（読み取り専用扱い）
- ハッシュタグは先頭にスペースを含めてください（例: ` #tag1 #tag2`）
- 異なるハッシュタグセットで複数バージョンを生成できます

## Example Workflows

### パターン 1: 標準形式（C# Tokyo 用）

```powershell
& "scripts\generate-shorts-title.ps1" -SourceFile "【配信】.NET 11 Preview.txt"
# 出力: 【配信】.NET 11 Preview_shorttitle.txt
```

### パターン 2: 技術トピック別ハッシュタグ

```powershell
# ASP.NET 関連
& "scripts\generate-shorts-title.ps1" `
    -SourceFile "captions.txt" `
    -OutputFile "shorts_aspnet.txt" `
    -Hashtags " #aspnet #csharp #webdev"

# EF Core 関連
& "scripts\generate-shorts-title.ps1" `
    -SourceFile "captions.txt" `
    -OutputFile "shorts_efcore.txt" `
    -Hashtags " #efcore #csharp #database"
```

## Notes

- タイムコード削除処理は正規表現 `^\d{2}:\d{2}\s+` で実行（先頭 5 文字）
- ハッシュタグは全行同じものを追加（1 行ごとにカスタマイズは非対応）
- エラー時は詳細メッセージを表示して終了コード 1 で終了
