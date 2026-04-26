# Output Format Spec

以下の制約を優先してください。

## Required Format

- 1 行につき 1 件
- 形式は `mm:ss タイトル 内容`
- 時刻は昇順
- 件数は通常 30 件前後

## Quality Bar

- 等間隔サンプリングは禁止
- 話題の転換点を優先
- 動画全体に分散
- タイトルだけで話題が想像できること
- 内容は冗長にしないこと

## Good Example

`24:22 dotnet run 環境上書き 実行時に環境変数を引数注入し、設定差し替えを簡素化`

## Bad Examples

- `24:22 話題 dotnet run の説明`
- `24:22 dotnet run`
- `24:22 dotnet run 環境上書き ここでは dotnet run の話をしています`