#!/usr/bin/env pwsh
<#
.SYNOPSIS
    YouTube Short タイトル用の字幕ファイルを生成
.DESCRIPTION
    タイムコード付き字幕ファイルから:
    - 先頭の "mm:ss " を削除
    - 末尾にハッシュタグを追加
    YouTube Short 動画のタイトル用フォーマットに変換
.PARAMETER SourceFile
    入力ファイルパス（例: captions.txt）
.PARAMETER OutputFile
    出力ファイルパス（例: captions_shorttitle.txt）
    未指定の場合: {{ソースファイル名}}_shorttitle.txt
.PARAMETER Hashtags
    末尾に追加するハッシュタグ（複数はスペース区切り）
    デフォルト: " #csharp #dotnet #プログラミング #csharptokyo"
.EXAMPLE
    .\generate-shorts-title.ps1 -SourceFile "captions.txt"
    .\generate-shorts-title.ps1 -SourceFile "captions.txt" -OutputFile "shorts.txt" -Hashtags " #tag1 #tag2"
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$SourceFile,

    [Parameter(Mandatory=$false)]
    [string]$OutputFile,

    [Parameter(Mandatory=$false)]
    [string]$Hashtags = " #csharp #dotnet #プログラミング #csharptokyo"
)

# 入力ファイルの存在確認
if (-not (Test-Path $SourceFile)) {
    Write-Error "入力ファイルが見つかりません: $SourceFile"
    exit 1
}

# 出力ファイル名の決定
if (-not $OutputFile) {
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($SourceFile)
    $extension = [System.IO.Path]::GetExtension($SourceFile)
    $OutputFile = "$($baseName)_shorttitle$($extension)"
}

try {
    # ソースファイルを読み込み
    $content = Get-Content -Path $SourceFile -Encoding UTF8

    # 処理: 先頭タイムコード削除 + ハッシュタグ追加
    $processedContent = $content | ForEach-Object {
        # 先頭の "mm:ss " パターンを削除 (例: "00:02 ", "59:59 " など)
        $line = $_ -replace '^\d{2}:\d{2}\s+', ''
        # 末尾にハッシュタグを追加
        $line + $Hashtags
    }

    # 出力ファイルに保存
    $processedContent | Set-Content -Path $OutputFile -Encoding UTF8

    # 結果表示
    $lineCount = ($processedContent | Measure-Object -Line).Lines
    Write-Host "✅ 完了: $OutputFile ($lineCount 行)"
}
catch {
    Write-Error "エラーが発生しました: $_"
    exit 1
}
