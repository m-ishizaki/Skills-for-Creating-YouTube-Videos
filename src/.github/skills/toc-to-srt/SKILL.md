---
name: toc-to-srt
description: 'mm:ss タイトル 内容 の目次ファイルから .srt 字幕を生成する Skill。Use when: 目次データを字幕化したい、YouTube 章データを固定秒数字幕にしたい、captions.txt から captions.srt を作りたい場合'
argument-hint: '入力ファイル、出力ファイル（省略可）、表示秒数（省略可、デフォルト: 5秒）'
user-invocable: true
---

# TOC To SRT

`mm:ss タイトル 内容` 形式の目次ファイルから `.srt` 字幕ファイルを生成する Skill です。

## When to Use

- `captions.txt` のような目次データを `.srt` に変換したいとき
- 各章見出しを短時間だけ表示するチャプター字幕を作りたいとき
- 既存の TOC をもとに毎回同じルールで字幕ファイルを再生成したいとき

## Input Contract

- 入力は各行 1 件のテキストのみ
- 各行の書式は厳密に `mm:ss タイトル 内容`
- 時刻は昇順で並んでいること
- 目次の妥当性は、可能なら先に `scripts/validate_toc.ps1` で検証する

例:

```text
00:02 配信開始 C# 東京イベントのオープニングと開始宣言
00:22 冒頭あいさつ 今回テーマと参加者への感謝を共有
00:46 コミュニティ紹介 C# 東京の活動方針と対象領域を説明
```

## Default Output Contract

- 出力は標準的な `.srt` 形式
- 各ブロックは `連番`, `開始 --> 終了`, `本文`, 空行 の 4 要素
- 本文は入力行の `mm:ss` を除いた残り全体をそのまま使う
- 既定では各字幕の表示時間は **5 秒固定**
- 出力先未指定時は、入力ファイルと同じベース名の `.srt`

例:

```text
1
00:00:02,000 --> 00:00:07,000
配信開始 C# 東京イベントのオープニングと開始宣言
```

## Procedure

1. 対象の TOC ファイルを特定する。
2. 必要なら `./scripts/validate_toc.ps1 -Path <toc>` を実行し、入力形式を検証する。
3. 各行から先頭の `mm:ss` を読み取る。
4. `mm:ss` を `00:mm:ss,000` の SRT 時刻へ変換する。
5. 終了時刻は `開始時刻 + 表示秒数` で計算する。デフォルトは 5 秒。
6. 本文には、入力行から時刻を除いた `タイトル 内容` をそのまま入れる。
7. `.srt` として書き出す。
8. 書き出し後は、連番数と時刻形式を確認する。

## Execution Pattern

```powershell
& ".\.github\skills\toc-to-srt\scripts\convert-toc-to-srt.ps1" -InputPath "captions.txt"
```

表示秒数を変える場合:

```powershell
& ".\.github\skills\toc-to-srt\scripts\convert-toc-to-srt.ps1" -InputPath "captions.txt" -OutputPath "captions.srt" -DurationSeconds 5
```

## Parameters

- `InputPath` (必須): 入力する TOC テキストファイル
- `OutputPath` (省略可): 出力する `.srt` ファイルパス。省略時は入力ファイル名から自動生成
- `DurationSeconds` (省略可): 各字幕の表示秒数。デフォルトは 5 秒
- `SkipValidation` (省略可): TOC 検証を省略するかどうか。デフォルトは検証を試行

## Validation Notes

- ワークスペース直下に `scripts/validate_toc.ps1` がある場合は、既定でそれを実行する
- 検証が失敗した場合は `.srt` を生成せず終了する
- 検証スクリプトがない環境では、入力行の基本形式のみをこのスクリプトで検証する

## Script

[convert-toc-to-srt.ps1](./scripts/convert-toc-to-srt.ps1)