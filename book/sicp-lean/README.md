# 《SICP in Lean——電腦程式的構造和解釋》

以 Lean 4 重讀 SICP（*Structure and Interpretation of Computer
Programs*，中譯《電腦程式的構造和解釋》，MIT 6.001 的教科書、
駭客圈暱稱「魔法書／紫皮書」）。全書沿用 SICP 五章的骨架——
構造過程抽象 → 構造資料抽象 → 模組化、物件與狀態 →
元語言抽象 → 寄存器機器——所有 Scheme 範例改以 Lean 4 重寫，
並補上 SICP 沒有的最後一塊：**型別即規格，定理即驗收**。

> **前置**：[《lean 語言入門》](../basic/README.md)（型別、函數、歸納型別、do 記法）
> **所有程式碼**：[code/](code/) 下每節一支，`lake env lean` 直接執行
> **notebook**：[notebook/](notebook/) 每節一個 `.ipynb`，
> 可用 [leanai](https://github.com/) 專案檢視：
> `lake exe colabapp --port 8502 --file doc/book/sicp-lean/notebook/1.1-elements.ipynb`

## 三種學習環境

```bash
# ① 終端機 REPL（快速試算）
.lake/build/bin/leanrepl

# ② 執行程式檔（在 leanai 根目錄下）
lake env lean doc/book/sicp-lean/code/1.1-elements.lean

# ③ notebook：瀏覽器 Colab 式環境（leanai 專案檢視）
lake build colabkernel colabapp
lake exe colabapp --port 8502 --file doc/book/sicp-lean/notebook/1.1-elements.ipynb
```

## 目錄

* 第1章-構造過程抽象
    * [1.1-程式設計的元素](1.1-程式設計的元素.md)：基本表達式、組合、抽象、求值模型
    * [1.2-遞迴迭代與成長階](1.2-遞迴迭代與成長階.md)：線性遞迴 vs 迭代、樹遞迴與 $\Theta$ 分析
    * [1.3-高階過程](1.3-高階過程.md)：程序即資料、求和模式、不動點、牛頓法
* 第2章-構造資料抽象
    * [2.1-資料抽象](2.1-資料抽象.md)：有理數、抽象屏障、資料即函數、Church 數
    * [2.2-階層式資料](2.2-階層式資料.md)：自製 map/filter、樹、枚舉、集合三表示
    * [2.3-多重表示與泛型運算](2.3-多重表示與泛型運算.md)：標籤分派 vs 型別類別、複數
* 第3章-模組化、物件與狀態
    * [3.1-狀態與物件](3.1-狀態與物件.md)：自製 State monad、提款機、隨機數、計數器
    * [3.2-流](3.2-流.md)：惰性序列、質數篩法、收斂即流的性質、兩種時間觀
* 第4章-元語言抽象
    * [4.1-元語言抽象](4.1-元語言抽象.md)：自製 eval/apply 直譯器、詞法作用域、語言方言
* 第5章-寄存器機器與型別即規格
    * [5.1-寄存器機器與型別即規格](5.1-寄存器機器與型別即規格.md)：GCD 機器、抽象層下挖、定理收尾

## 全書主線

```mermaid
flowchart LR
    A["第1章<br/>構造過程抽象<br/>def / 遞迴 / 高階函數"] -->|程序即資料| B["第2章<br/>構造資料抽象<br/>inductive / 型別類別"]
    B -->|時間進場| C["第3章<br/>物件與狀態 / 流<br/>State monad / CoList"]
    C -->|跳出語言| D["第4章<br/>元語言抽象<br/>eval/apply"]
    D -->|抽象層下挖| E["第5章<br/>寄存器機器<br/>+ 型別即規格"]
    B --> F["抽象屏障 = 型別"]
    C --> F
    E --> G["每個承諾<br/>都可以變成定理"]
```

## 這本書怎麼教 SICP

- **原書骨架，Lean 血肉**：SICP 五章順序原封不動；
  Scheme 的 `cons/car/cdr`、`set!`、`delay/force` 分別換成
  inductive、State monad、`Unit → ...` thunk
- **兩種知識並重**：宣告式（ $\sqrt{x}$ 是什麼）與程序式（怎麼算）
  的張力貫穿全書，最後由定理統一
- **總性是一條暗線**：1.2 的 `termination_by`、3.2 的 `partial`、
  4.1 的 `partial` eval——Lean 的總性要求本身就是教材
- **每段程式都跑過**：文中輸出即真實執行結果
- **TeX 可渲染**：數學式以 GitHub 能顯示的 `$...$` 書寫

## 前置需求

- 已建置 leanai（見 [入門教學](../../tutorial/00-getting-started.md)）
- 讀過 [《lean 語言入門》](../basic/README.md)（特別是歸納型別與 do 記法）
- 不需要讀過原書——這本書自足；讀過的話，可以對照著看

## 授權與回饋

本書隨 lean-books 專案發布（見根目錄 LICENSE）。發現錯誤請開 issue。
