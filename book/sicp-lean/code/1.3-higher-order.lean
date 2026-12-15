/-!
# 第三章：高階過程——程序即資料

- 前一章：02.procedures.lean(02-procedures.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/1.3-higher-order.lean`

程序也是資料：可以當參數傳、當回傳值返回、放進結構裡。
這一章把「求和的過程」抽象出來，一路推到不動點與牛頓法——
SICP 最經典的一段：**演算法的分層設計**。
-/

/-! ## 1. 三個求和，一個模式

立方和、整數和、π/8 的級數——寫三次會發現它們共用同一個骨架：
「對 a 到 b 的每個項 f(i) 求和」。把 f、next 抽成參數： -/

/-- 泛用求和：從 a 開始，用 next 前進，共走 b - a 步。
    （SICP 版靠 next 會遞增來保證停機；Lean 要求明確給步數上限。） -/
def mySum (f : Nat → Float) (next : Nat → Nat) (a b : Nat) : Float :=
  go (b - a) a
where
  go (k : Nat) (i : Nat) : Float :=
    match k with
    | 0 => 0
    | m + 1 => f i + go m (next i)

def cube (x : Float) : Float := x * x * x

def inc (n : Nat) : Nat := n + 1

/-- 立方和：Σ i³，i 從 a 到 b-1。 -/
def sumCubes (a b : Nat) : Float :=
  mySum (fun i => cube (Float.ofNat i)) inc a b

/-- 整數和：Σ i。 -/
def sumInts (a b : Nat) : Float :=
  mySum Float.ofNat inc a b

/-- π/8 ≈ Σ 1/(i·(i+2))，i 取 1, 3, 5, … -/
def piSum (a b : Nat) : Float :=
  mySum (fun i => 1.0 / (Float.ofNat i * Float.ofNat (i + 2)))
        (fun i => i + 4) a b

#eval sumCubes 1 4                  -- 1 + 8 + 27 = 36.0
#eval sumInts 1 11                  -- 55.0
#eval 8.0 * piSum 1 10000           -- ≈ 3.14139

/-! ## 2. 用高階過程組合出積分 -/

/-- 積分 = 小長條面積之和（中點法則：每條取中點高度）。 -/
def integral (f : Float → Float) (a dx b : Float) : Float :=
  let n := ((b - a) / dx).toUInt64.toNat
  dx * mySum (fun i => f (a + (Float.ofNat i + 0.5) * dx)) inc 0 n

#eval integral cube 0.0 0.01 1.0   -- ≈ 0.249987（真值 1/4）

/-! ## 3. 不動點：x ↦ f(x) 收斂的地方 -/

/-- 反覆套用 f，直到相鄰兩值夠接近。 -/
def fixedPoint (f : Float → Float) (firstGuess : Float) : Float :=
  go firstGuess 100
where
  go (guess : Float) (fuel : Nat) : Float :=
    match fuel with
    | 0 => guess
    | n + 1 =>
      let next := f guess
      if (next - guess).abs < 0.00001 then next
      else go next n

-- cos x = x 的解
#eval fixedPoint (fun x => Float.cos x) 1.0   -- ≈ 0.739085

/-- 平均阻尼：套 f 之前先取 (x + f x) / 2，收斂快很多。 -/
def averageDamp (f : Float → Float) (x : Float) : Float :=
  (x + f x) / 2

-- y ↦ 10 / y 加平均阻尼後，不動點就是 √10
#eval fixedPoint (averageDamp (fun y => 10.0 / y)) 1.0   -- ≈ 3.1623

/-! ## 4. 平方根 = 不動點 + 平均阻尼 -/

/-- √x 是 y ↦ x/y 的不動點；平均阻尼讓它收斂。 -/
def sqrtFP (x : Float) : Float :=
  fixedPoint (averageDamp (fun y => x / y)) 1.0

#eval sqrtFP 2.0                   -- ≈ 1.41421
#eval sqrtFP 9.0                   -- ≈ 3.0

/-! ## 5. 牛頓法：把求根變成求不動點 -/

/-- 數值微分：f 的導數近似。 -/
def deriv (g : Float → Float) : Float → Float :=
  fun x => (g (x + 0.00001) - g x) / 0.00001

/-- 牛頓轉換：g 的根是 y ↦ y - g(y)/g'(y) 的不動點。 -/
def newtonTransform (g : Float → Float) : Float → Float :=
  fun y => y - g y / (deriv g) y

def newtonsMethod (g : Float → Float) (guess : Float) : Float :=
  fixedPoint (newtonTransform g) guess

/-- √x：解 y² - x = 0。 -/
def sqrtNewton (x : Float) : Float :=
  newtonsMethod (fun y => y * y - x) 1.0

#eval sqrtNewton 2.0               -- ≈ 1.41421
#eval sqrtNewton 9.0               -- ≈ 3.0

/-! 分層設計一覽：

```text
sqrt 牛頓法 = fixedPoint(newtonTransform(y² - x))
sqrt 阻尼   = fixedPoint(averageDamp(y ↦ x/y))
     ↑           ↑
  平方根問題   通用不動點程序
```

換一個問題（立方根、求根、積分），只換最上層的組合方式——
這就是「程序抽象」的威力：**捕捉跨領域共通的方法學**。 -/

/-! 重點回顧：

1. 程序當參數：`mySum f next a b` 一個骨架吃三種級數
2. 積分、求和不過是同一模式的不同實例
3. 不動點是「反覆改進」的抽象；平均阻尼是收斂加速
4. 牛頓法 = 求根轉不動點：高階過程讓轉換本身也是資料

下一章：資料也可以這樣抽象——資料抽象。 -/

