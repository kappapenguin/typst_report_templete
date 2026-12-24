# Typst Report Templete

Typst（0.15.1 で検証済み）向けの実験レポートテンプレート。
Git Submodule で取り込むことで利用する。

---

## Setup

`templete` に submodule として `clone` し、プロジェクトファイル内に展開する。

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

```powershell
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

`main.typ` を編集して利用する。PDF の文字・記号マッピング（Unicode）を保証するため `--pdf-standard a-2u` を付けてコンパイルする。

- コンパイル

```bash
typst compile --pdf-standard a-2u main.typ
```

- リアルタイムプレビュー

```bash
typst watch --pdf-standard a-2u main.typ
```

---

## 公開関数リファレンス（`libs/format_report.typ`）

### `cover(...)`

独立した表紙ページ、または 1 ページ目上部のインラインタイトルブロックを生成する。

| 引数 | デフォルト値 | 説明 |
| --- | --- | --- |
| `title` | `"Experiment Title"` | レポート題目 |
| `subtitle` | `none` | 副題（指定時にタイトル直下へ表示） |
| `experiment_date` | `"2021/1/1"` | 実験日（文字列または配列。配列は `", "` 結合。`none`/空は非表示） |
| `group` | `"1A"` | 班（`none`/空で非表示） |
| `author_id` | `"A00B000C"` | 学籍番号（`none`/空で非表示） |
| `author` | `"Namename"` | 提出者氏名（`none`/空で非表示） |
| `author_label` | `"提出者"` | 著者ラベル（`"報告者"` 等に変更可） |
| `coauthors` | `()` | 共同実験者（文字列または配列。空でなければ「共同実験者: ...」を表示） |
| `submission_date` | `"2021/12/31"` | 提出日（`none`/空で非表示） |
| `layout` | `"page"` | `"page"`: 独立表紙ページ / `"inline"`: 1 ページ目上部のタイトルブロック |
| `title_size` | `auto` | タイトル文字サイズ（`auto` 時は `"page"` で `30pt`、`"inline"` で `20pt`） |
| `latin_font` | `"Arial"` | 欧文（ASCII 範囲）フォント |
| `ja_font` | `"Yu Gothic"` | 日本語・記号フォント |

> **注意**: `layout: "inline"` を使う場合は、`set page(...)` による意図しない改ページを防ぐため `#show: setup.with(...)` の**後**に `#cover(..., layout: "inline")` を呼び出すこと。

### `setup(body, ...)`

本文全体のフォント分離・余白・見出し・図表・数式・参考文献スタイルを設定する（`#show: setup` または `#show: setup.with(...)` で適用）。

| 引数 | デフォルト値 | 説明 |
| --- | --- | --- |
| `latin_serif` | `"Times New Roman"` | 本文の欧文（ASCII 範囲）フォント |
| `ja_serif` | `"Yu Mincho"` | 本文の日本語・記号フォント |
| `latin_sans` | `"Arial"` | 見出し・キャプション・表ヘッダの欧文フォント |
| `ja_sans` | `"Yu Gothic"` | 見出し・キャプション・表ヘッダの日本語・記号フォント |
| `mono_font` | `"BIZ UDGothic"` | 等幅（`raw`）フォント |
| `math_font` | `"Cambria Math"` | 数式フォント |
| `page_numbering` | `"body-only"` | `"body-only"`: 本文先頭を `1` から下部中央表示 / `"include-cover"`: 表紙込み通し番号 / `none`: 番号なし |
| `heading_levels` | `1` | 番号を振る見出し階層数（`1`=`1.`、`2`=`1.1`、`3`=`1.1.1`） |
| `equation_numbering` | `"(1)"` | 自動数式番号フォーマット（`none` で無効化） |
| `bib_style` | `"sup"` | 文献参照の体裁（`"sup"`: 上付き `1)` / `"bracket"`: `[1]`） |
| `bib_color` | `black` | 文献参照の文字色（`red` 等も指定可） |

- **図表フォントの分離**: ゴシック太字 10pt は `figure.caption` のみに適用され、Typst ネイティブ表や図中テキストは本文フォントで描画される。
- **数式参照 `@eq-*` の出力仕様**: `equation_numbering: "(1)"` と `supplement: [式]` により、Typst 0.15.1 で `@eq-foo` は自動番号数式・`eq_manual` のいずれも `式(1)`・`式(4)` の形式でリンク付き出力される（`#ref` の補遺を上書きした場合はその補遺を使用、例: `@eq-foo[Eq.]` → `Eq.(1)`）。

### `bibitem(body)`

参考文献リスト用の参照可能な要素を作成する（`figure(kind: "bib", ...)` ラッパー）。

```typst
+ #bibitem[著者名, 『書名』, 出版社 (2026).]<bib-text1>
```

### `subexperiment(title, pagebreak_before: true, reset_headings: true, reset_figures: false, reset_equations: false)`

複数サブ実験を 1 本のレポートに統合する際のパート区切り見出し（番号なし、下線付き）。

| 引数 | デフォルト値 | 説明 |
| --- | --- | --- |
| `title` | （必須） | サブ実験タイトル |
| `pagebreak_before` | `true` | `pagebreak(weak: true)` で前に改ページを入れるか |
| `reset_headings` | `true` | 章見出しカウンタを `0` にリセットするか |
| `reset_figures` | `false` | 図・表カウンタを `0` にリセットするか（文献カウンタは維持） |
| `reset_equations` | `false` | 数式カウンタを `0` にリセットするか |

### `eq_manual(num, body)`

配布資料の式番号（例: `"(4)"`）に合わせるための手動番号数式。自動数式カウンタを進めず、ラベルを付けて `@eq-*` で参照できる。

```typst
#eq_manual("(4)", $ sigma = frac(F, A) $) <eq-stress>
```

### `figure_grid(items, columns: auto, gutter: 8pt, caption: none, kind: image)`

複数の画像やパネルを 1 つの `#figure` 内にグリッド配置する。`items` の各要素には content または `(body: ..., label: ...)` 辞書を渡せる。

```typst
#figure_grid(
  (
    (body: image("assets/fig.png", width: 100%), label: [(a) 試料A]),
    (body: image("assets/fig.png", width: 100%), label: [(b) 試料B]),
  ),
  columns: 2,
  caption: [比較結果],
)<fig-compare>
```

### `table_grid(items, columns: auto, gutter: 12pt)`

小さな独立 `#figure(..., kind: table)` を 2〜3 個横並びにするグリッド。

### `report_table(columns: auto, align: auto, header_rows: 1, font_size: 9.5pt, ..args)`

Excel 風スタイル（上下 `1.2pt` 太罫線、ヘッダ下 `0.8pt`、内部 `0.4pt` 細罫線、ヘッダ薄灰背景 `luma(240)`・サンセリフ太字、セル内インデント解除）の Typst ネイティブ表ラッパー。`table.header`、`table.cell(colspan: ..., rowspan: ...)`、数式セル、および `inset` / `stroke` / `fill` の上書きに対応する。

- **`header_rows` の契約**: `0` 以上の整数を指定する（非整数・負値、およびセルや `table.header` が 0 件の空表は `assert` エラーとなる）。`header_rows` が表の行数を超える場合でもコンパイルエラーにはならず、全行がヘッダ書式で描画される（既定の `stroke` 関数を使用時、ヘッダ境界罫線 `0.8pt` は `header_rows` 行が存在する場合のみ描画される）。

```typst
#figure(
  report_table(
    columns: (auto, 1fr, 1fr),
    table.header([条件], [荷重 $F$ [N]], [変位 $x$ [mm]]),
    [A], [100], [1.2],
    [B], [200], [2.4],
  ),
  kind: table,
  caption: [測定結果],
)<table-data>
```

### フォントユーティリティ

- `latin_cover`: ASCII 範囲（`\u{0000}-\u{007F}`）に限定する正規表現。非 ASCII 記号（`±`, `×`, `Ω`, `℃`, `→` 等）を日本語フォント側に統一する。
- `make_fonts(latin, ja, fallback: "Cambria Math")`: `latin_cover` を用いたフォントフォールバック配列を生成する。

### カスタマイズ例

```typst
#cover(
  title: "〇〇〇の実験",
  subtitle: "副題",
  experiment_date: ("2026/10/01", "2026/10/08"),
  coauthors: ("佐藤花子", "鈴木一郎"),
  author_label: "報告者",
  latin_font: "Arial",
  ja_font: "Yu Gothic",
)

#show: setup.with(
  latin_serif: "Times New Roman",
  ja_serif: "Yu Mincho",
  latin_sans: "Arial",
  ja_sans: "Yu Gothic",
  page_numbering: "body-only",
  heading_levels: 2,
  bib_style: "bracket",
  bib_color: red,
)
```

## Reset

展開したファイルを削除する。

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
