/-!
# 第一章：程式設計的元素

- 執行：`lake env lean doc/book/sicp-lean/code/1.1-elements.lean`

SICP 開宗明義：程式設計語言不只是「指揮電腦的工具」，
更是**組織我們對複雜過程之想法的框架**。每個語言都提供三種機制：

1. **基本表達式**——語言最簡單的個體
2. **組合手段**——把簡單的東西複合成複雜的
3. **抽象手段**——把組合出來的東西命名、當作單元使用

Lean 全部具備，而且「命名」之後還多送一份禮物：**型別**。 -/

/-! ## 1. 基本表達式：直接輸入、直接求值 -/

#eval 486
#eval 137 + 349
#eval 1000 - 334
#eval 5 * 99
#eval 10 / 5
#eval 2.7 + 10.0

/-! ## 2. 組合：運算子嵌套成樹 -/

#eval (10 + 5) * (3 + 4)          -- 105
#eval (3 * 5) + (10 - 6)          -- 19
#eval 3 + 2 * (10 - 4)            -- 15：乘法先結合

/-! ## 3. 命名：`def` 把組合結果記進環境 -/

def size := 2

#eval size                        -- 2
#eval 5 * size                    -- 10
#eval size * size * size          -- 8

/-! ## 4. 複合程序：把「模式」抽象出來 -/

/-- 平方：求值模型裡的一棵可重複使用的小樹。 -/
def square (x : Nat) : Nat := x * x

def sumOfSquares (x y : Nat) : Nat := square x + square y

#eval square 21                   -- 441
#eval sumOfSquares 3 4            -- 25
#eval sumOfSquares 3 4 + 10       -- 35

/-! ## 5. 分支：過程會「依情況選路」 -/

/-- 絕對值：組合「條件 + 命名」的典型。 -/
def abs' (x : Int) : Int :=
  if x >= 0 then x else -x

#eval abs' (-5)                   -- 5
#eval abs' 3                      -- 3

/-! ## 6. 求值模型：代人求值（樹狀累積）

`sumOfSquares 3 4` 的求值是一棵樹的收縮：

```text
sumOfSquares 3 4
= square 3 + square 4
= (3 * 3) + (4 * 4)
= 9 + 16
= 25
```

Lean 用 `#check` 讓你看見每個名字的型別——環境裡不只存值，還存契約： -/

#check square                     -- square : Nat → Nat
#check sumOfSquares               -- sumOfSquares : Nat → Nat → Nat
#check (square 2)                 -- Nat

/-! ## 7. 一個完整的例子：牛頓法求平方根

SICP 的第一個「真程序」。數學語言說 √x 是 y² = x 的解；
程序語言把它翻譯成：**從猜測值出發，反覆改進，直到夠好**。
（過程版詳見第三章；這裡先感受「宣告式 vs 程序式」的差異。） -/

/-- 夠好了嗎？猜測值的平方與 x 的相對誤差 < 0.001。 -/
def goodEnough (guess : Float) (x : Float) : Bool :=
  (guess * guess - x).abs < 0.001

/-- 改進猜測：取猜測值與 x/guess 的平均。 -/
def improve (guess : Float) (x : Float) : Float :=
  (guess + x / guess) / 2

/-- 平方根 = 反覆改進直到夠好（Float 不是歸納型別，用 fuel 限制步數）。 -/
def sqrtIter (fuel : Nat) (guess x : Float) : Float :=
  match fuel with
  | 0 => guess
  | n + 1 => if goodEnough guess x then guess else sqrtIter n (improve guess x) x

def sqrt' (x : Float) : Float := sqrtIter 100 1.0 x

#eval sqrt' 2.0                   -- 1.4142...
#eval sqrt' 9.0                   -- 3.0

/-! 重點回顧：

1. 程式語言的三種機制：基本表達式、組合、抽象
2. `def` 把組合結果命名進環境——程序是「模式的名字」
3. 求值 = 樹狀累積：代入、化簡、收縮
4. sqrt 例子：數學定義（是什麼）與過程定義（怎麼做）是兩種知識

下一章：把「過程」本身當研究對象——遞迴、迭代與成長階。 -/
