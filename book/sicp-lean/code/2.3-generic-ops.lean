/-!
# 第六章：多重表示與泛型運算

- 前一章：05.hierarchical.lean(05-hierarchical.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/2.3-generic-ops.lean`

SICP 用複數演示「同一抽象、多種表示」：直角座標 (x, y) 與極座標
(r, θ) 各有所長。原書手工做出「標籤 + 分派」系統；
Lean 把這件事做成了語言功能——**型別類別**。兩種做法都做一次。
-/

/-! ## 1. 原書做法：標籤 + 分派（手動） -/

/-- 給資料貼標籤。 -/
inductive Tagged where
  | rect (x y : Float) : Tagged        -- 直角座標
  | polar (r th : Float) : Tagged      -- 極座標

/-- 選擇子：不管哪種表示，都能問出實部與虛部。 -/
def taggedReal : Tagged → Float
  | .rect x _ => x
  | .polar r th => r * Float.cos th

def taggedImag : Tagged → Float
  | .rect _ y => y
  | .polar r th => r * Float.sin th

/-- 泛型加法：先問出實虛部，再相加。 -/
def taggedAdd (a b : Tagged) : Tagged :=
  .rect (taggedReal a + taggedReal b) (taggedImag a + taggedImag b)

def z1 : Tagged := .rect 3.0 4.0
def z2 : Tagged := .polar 2.0 1.5707963   -- 2·(cos90°, sin90°) ≈ (0, 2)

#eval taggedReal (taggedAdd z1 z2)        -- ≈ 3.0
#eval taggedImag (taggedAdd z1 z2)        -- ≈ 6.0

/-! 這招有效，但要注意它付出的代價：分派邏輯散落在每個選擇子裡，
新加一種表示（如半平面座標）要改所有選擇子。 -/

/-! ## 2. Lean 的做法：型別類別 = 分派的語言級版本 -/

/-- 「複數介面」：能問實虛部、能從實虛部建構，就能定義全部泛型運算。
    （泛型結果型別 α 是任意的，所以介面必須附帶建構子。） -/
class ComplexLike (α : Type) where
  real : α → Float
  imag : α → Float
  ofRect : Float → Float → α

/-- 泛型加法：對**任何** ComplexLike 型別都有定義。 -/
def cAdd {α : Type} [ComplexLike α] (a b : α) : α :=
  ComplexLike.ofRect (ComplexLike.real a + ComplexLike.real b)
                     (ComplexLike.imag a + ComplexLike.imag b)

-- 泛型選擇子也從介面推導
def cReal {α : Type} [ComplexLike α] (z : α) : Float := ComplexLike.real z
def cImag {α : Type} [ComplexLike α] (z : α) : Float := ComplexLike.imag z

/-! ## 3. 兩種表示，各自交出實作 -/

/-- 表示一：直角座標。 -/
structure Rect where
  x : Float
  y : Float

instance : ComplexLike Rect where
  real z := z.x
  imag z := z.y
  ofRect := Rect.mk

/-- 表示二：極座標。 -/
structure Polar where
  r : Float
  th : Float

instance : ComplexLike Polar where
  real z := z.r * Float.cos z.th
  imag z := z.r * Float.sin z.th
  ofRect x y := Polar.mk (Float.sqrt (x * x + y * y)) (y.atan2 x)

#eval cReal (cAdd (Rect.mk 3.0 4.0) (Rect.mk 1.0 2.0))    -- 4.0
#eval cImag (cAdd (Rect.mk 3.0 4.0) (Rect.mk 1.0 2.0))    -- 6.0
#eval cReal (cAdd (Polar.mk 2.0 1.5707963) (Polar.mk 1.0 0.0))  -- ≈ 1.0（2@90° + 1@0°）

/-! 注意差別：

- **手動標籤**：一個 `Tagged` 型別，選擇子裡 `match` 標籤分派
- **型別類別**：多個表示型別，每個交出 `instance`；
  `cAdd` 寫一次，編譯器幫你分派

再加第三種表示時，原書版要改選擇子；Lean 版只要新增一個
`instance`——`cAdd` 一個字都不用動。這就是「open recursion」：
SICP 的資料導向設計，Lean 用型別類別直接表達。 -/

/-! ## 4. 同場加映：運算子重載與ToString -/

/-- 讓 ComplexLike 都有漂亮的印法（泛型！）。 -/
instance [ComplexLike α] : ToString α where
  toString z := s!"{cReal z} + {cImag z}i"

#eval toString (Rect.mk 3.0 4.0)          -- "3.000000 + 4.000000i"
#eval toString (Polar.mk 2.0 1.5707963)   -- "0.000000 + 2.000000i"

/-! 重點回顧：

1. 多重表示：同一介面（real/imag），不同底層表示
2. 手動標籤 + match 分派 = 原書的資料導向設計
3. 型別類別把分派交給編譯器：instance 即「表示的實作」
4. 泛型運算 `cAdd` 對所有表示通用——新增表示零修改

下一章：程式有了「時間」——物件、狀態與環境。 -/

