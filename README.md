# lean-books

AI 寫的 Lean 相關書籍。全部範例都是**可執行的 Lean 4 程式碼**，
並以 [leanai](https://github.com/ccc-lean/leanai) 專案做為執行與
notebook 檢視環境。所有安裝（rupm、elan、leanai）都用
[Rust 寫的 rupm](https://github.com/ccc-claude-opus/rupm) 一鍵完成，
見下面的 ①② 兩節。

## 書籍一覽

| 書 | 說明 | 入口 |
|---|---|---|
| [book/basic](book/basic/README.md) | 《Lean 語言入門》——REPL、型別、函數、遞迴、Monad、IO、證明入門（12 章） | [README](book/basic/README.md) |
| [book/math](book/math/README.md) | 《lean——從函數到數學證明》——科里–霍華對應、邏輯連接詞、歸納、群論（10 章） | [README](book/math/README.md) |
| [book/sicp-lean](book/sicp-lean/README.md) | 《SICP in Lean——電腦程式的構造和解釋》——以 Lean 4 重讀 SICP 五章：構造過程／資料抽象、狀態與流、元語言抽象、寄存器機器 | [README](book/sicp-lean/README.md) |

每本書的目錄結構相同：

```text
book/<書名>/
├── README.md        目錄與使用說明
├── N.M-*.md         各章節（sicp-lean 為 章.節-標題；basic/math 為 NN-主題）
├── code/            各章節對應的 .lean，每支獨立可執行
└── notebook/        各章節對應的 .ipynb，用 leanai 的 colab 環境檢視執行
```

## ① 安裝 rupm 與 Lean 工具鏈

統一用 [rupm](https://github.com/ccc-claude-opus/rupm)（Rust 寫的多語言
套件管理器）安裝一切。先裝 rupm 本體：

```bash
cargo install rupm
```

重新開啟終端機，再用 `rupm setup` 安裝 Lean 工具鏈（elan，含 lake）：

```bash
rupm setup lean
lake --version                    # 確認有輸出
```

書中程式需要 **Lean 4**。leanai 不釘版本：直接用本機已裝的
toolchain（測過 4.36–4.37），已有的 Lean 環境不會多下載任何東西；
全新機器 `rupm setup lean` 會裝最新 stable。另外 notebook 的執行檔
（colabapp／colabkernel）連結 TLS 後端，第一次建置時 lakefile 會
自動用 Rust（cargo）建好——沒有 Rust 的話先 `rupm setup rust`。

## ② 用 rupm 安裝 leanai

書籍的執行環境是 [leanai](https://github.com/ccc-lean/leanai)。
rupm 會 clone 原始碼到 `~/.rupm/lean-src/leanai-<commit>`、建置後把執行檔
裝到 `~/.local/bin`（等於 Lean 版的 `cargo install`）。書籍只需要三個
執行檔，逐個安裝（第一次建置需數分鐘）：

```bash
rupm install lean:leanai --bin leanrepl,colabkernel,colabapp
# 也可以重複 --bin：rupm install lean:leanai --bin leanrepl --bin colabkernel --bin colabapp
```

## ③ 把書籍掛到 leanai 的 doc/book/ 下

書中指令都以 `doc/book/<書名>/...` 為路徑。rupm 下載的 leanai 原始碼在
`~/.rupm/lean-src/leanai-<commit>`，把書掛進它的 `doc/book/` 下
（用符號連結或複製都可以）：

```bash
LEANAI=$(ls -d ~/.rupm/lean-src/leanai-* | tail -n 1)   # leanai 原始碼目錄
mkdir -p "$LEANAI/doc/book"
ln -s /path/to/lean-books/book/basic     "$LEANAI/doc/book/basic"
ln -s /path/to/lean-books/book/math      "$LEANAI/doc/book/math"
ln -s /path/to/lean-books/book/sicp-lean "$LEANAI/doc/book/sicp-lean"
```

## ④ 執行程式：三種學習環境

```bash
LEANAI=$(ls -d ~/.rupm/lean-src/leanai-* | tail -n 1)
cd "$LEANAI"

# ① 終端機 REPL（快速試算，逐行輸入；rupm 已裝到 ~/.local/bin）
leanrepl

# ② 執行某章的完整程式檔（輸出直接印在終端機）
lake env lean doc/book/sicp-lean/code/1.1-elements.lean
lake env lean doc/book/basic/code/03-functions.lean
lake env lean doc/book/math/code/01-curry-howard.lean

# 批次執行一本書的全部程式碼
for f in doc/book/sicp-lean/code/*.lean; do
  echo "=== $f ==="; lake env lean "$f" 2>&1
done
```

`#eval` 會把結果印出來——**每一段程式都建議真的跑一次**。

## ⑤ 檢視與執行 ipynb（Colab 式 notebook）

每章都有對應的 `.ipynb`：markdown 說明 cell + 可執行的 Lean code cell，
用 leanai 內建的 colab 環境開啟（改完 cell 立刻 ▶ 執行、
`def`/`theorem` 狀態跨 cell 保留）：

```bash
LEANAI=$(ls -d ~/.rupm/lean-src/leanai-* | tail -n 1)
cd "$LEANAI"

# colabkernel、colabapp 已由 rupm 建置並裝到 ~/.local/bin
# 開啟某個 notebook（瀏覽器開 http://localhost:8502）
colabapp --port 8502 --file doc/book/sicp-lean/notebook/1.1-elements.ipynb
colabapp --port 8502 --file doc/book/basic/notebook/02-types.ipynb
colabapp --port 8502 --file doc/book/math/notebook/09-groups.ipynb
```

- cell ▶ 單獨執行；▶▶ 重啟 kernel 後依序全部執行
- notebook 內容與該章 `.md`／`.lean` 對應，三者可任選、可混用

## ⑥ 驗證（維護者）

所有書籍程式都經過實際執行驗證；改動後可批次重跑：

```bash
LEANAI=$(ls -d ~/.rupm/lean-src/leanai-* | tail -n 1)
cd "$LEANAI"
for b in basic math sicp-lean; do
  for f in doc/book/$b/code/*.lean; do
    lake env lean "$f" || echo "FAIL: $f"
  done
done
```

升級 leanai：`rupm install lean:leanai --bin`（會抓新版重新建置；
舊執行檔用 `rupm remove lean:leanai --bin` 刪除）。

## 格式慣例

- 新書請參考 [book/prompts.md](book/prompts.md)：
  檔名 `章.節-標題.md`、目錄寫在書籍 README、
  標準 GitHub markdown（TeX 與 mermaid 可用，
  `$...$` 前後必須有空格）、盡量寫出技術與理論的
  前因後果；同時比照既有書籍附上 `code/` 與 `notebook/`。

## 授權

見 [LICENSE](LICENSE)。
