# Typst Report Templete

Typstの実験レポートテンプレート。
Git Submoduleで取り込むことで利用する。

---

## Setup

`templete`にsubmoduleとして`clone`し、プロジェクトファイル内に展開する

### bash

```bash
git submodule add https://github.com/kappapenguin/typst_report_templete.git templete
cp -rn templete/assets ./
echo '#import "templete/libs/format_report.typ": *' > main.typ.tmp
tail -n +2 templete/templete_report.typ >> main.typ.tmp
mv -n main.typ.tmp main.typ
rm -f main.typ.tmp
```

### PowerShell

```bash
git submodule add https://github.com/kappapenguin/typst_report_templete.git templete
if (!(Test-Path assets)) { cp -r templete/assets . }
'#import "templete/libs/format_report.typ": *' | sc -enc utf8 main.typ.tmp
gc -enc utf8 templete/templete_report.typ | select -skip 1 | ac -enc utf8 main.typ.tmp
mv main.typ.tmp main.typ -ea 0
rm main.typ.tmp -ea 0
```

## Project

セットアップ完了後、プロジェクト直下は以下の構成になる。

```text
project/
├── assets/
├── main.typ
└── templete/
    ├── assets/
    ├── libs/
    │   └── format_report.typ
    ├── templete_report.typ
    └── README.md
```

## Usage

main.typを編集して利用する。PDF の文字・記号マッピング（Unicode）を保証するため `--pdf-standard a-2u` を付けてコンパイルする。

- コンパイル

```bash
typst compile --pdf-standard a-2u main.typ
```

- リアルタイムプレビュー

```bash
typst watch --pdf-standard a-2u main.typ
```

### フォントのカスタマイズ

デフォルトで欧文（ASCII 範囲）と日本語・記号のフォントを分けて設定している（本文: `Times New Roman` + `Yu Mincho`、見出し・表紙・図表: `Arial` + `Yu Gothic`）。`main.typ` 側から以下のように変更できる。

```typst
#cover(
  title: "〇〇〇の実験",
  latin_font: "Arial",
  ja_font: "Yu Gothic",
  // ...
)

#show: setup.with(
  latin_serif: "Times New Roman",
  ja_serif: "Yu Mincho",
  latin_sans: "Arial",
  ja_sans: "Yu Gothic",
)
```

## Reset

展開したファイルを削除する

### bash

```bash
rm -rf assets
rm -f main.typ main.typ.tmp

```

### PowerShell

```powershell
rm -r -force assets -ea 0
rm main.typ, main.typ.tmp -ea 0

```
