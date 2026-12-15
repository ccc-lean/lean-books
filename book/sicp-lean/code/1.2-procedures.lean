/-!
# 第二章：構造過程抽象

- 前一章：01.elements.lean(01-elements.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/1.2-procedures.lean`

過程是描述「怎麼做」的知識。同一件事可以有很多種做法，
做法之間的差異不只是風格——**資源（時間、空間）成長的方式**不同。
本章追蹤兩條主軸：遞迴 vs 迭代，以及成長階。
-/

/-! ## 1. 階乘：線性遞迴 vs 線性迭代 -/

/-- 遞迴版：先展開、再收縮（deferred operations）。 -/
def factRec (n : Nat) : Nat :=
  match n with
  | 0 => 1
  | k + 1 => (k + 1) * factRec k

/-- 迭代版：每一步都帶著完整狀態（product、counter），
    沒有延遲運算，TailRec——常數空間。 -/
def factIter (n : Nat) : Nat :=
  go n 1
where
  go (k : Nat) (product : Nat) : Nat :=
    match k with
    | 0 => product
    | j + 1 => go j (product * (j + 1))

#eval factRec 5                   -- 120
#eval factIter 5                  -- 120
#eval factIter 20                 -- 2432902008176640000

/-! 兩種形狀：

```text
線性遞迴：            線性迭代：
factRec 6             factIter 6
 6 * factRec 5        go 6 1
  6 * 5 * factRec 4     go 5 6
   ...                     go 4 30
     1 * 1                 ...
                       go 0 720
```

長度都隨 n 線性成長，但**空間**不同：遞迴版要記住整條延遲運算鏈，
迭代版的「狀態」就濃縮在參數裡。 -/

/-! ## 2. 樹遞迴：費氏數列 -/

/-- 直接翻譯數學定義：每層分裂成兩棵子樹。 -/
def fib (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | 1 => 1
  | k + 2 => fib k + fib (k + 1)

/-- 迭代版：狀態是 (a b)，a 是第 n 步的 F(n)。 -/
def fibIter (n : Nat) : Nat :=
  go n 0 1
where
  go (k : Nat) (a b : Nat) : Nat :=
    match k with
    | 0 => a
    | j + 1 => go j b (a + b)

#eval fib 10                      -- 55
#eval fibIter 10                  -- 55
#eval fibIter 50                  -- 12586269025

/- 樹遞迴版的步數是指數級；迭代版是線性。
    fib 25 要畫 242785 個節點——很多是重複計算（fib 12 算了 2 次、
    fib 10 算了 3 次……）。這是「動態規劃 / 記憶化」思想的起點。 -/

/-! ## 3. 換零錢：樹遞迴的自然應用 -/

/-- 用 coins 這些幣值湊出 amount 的方法數。
    遞迴式：不用最大幣值的方法數 + 用了至少一個最大幣值的方法數。
    兩個遞迴呼叫一個縮短 coins、一個縮小 amount——
    用字典序 (amount, coins.length) 當量測，向 Lean 證明會終止。 -/
def countChange : Nat → List Nat → Nat
  | 0, _ => 1                       -- 剛好湊完：一種方法（都不用）
  | _, [] => 0                      -- 有錢要湊但沒幣了：0 種
  | a, coin :: rest =>
    if coin == 0 || coin > a then countChange a rest
    else countChange a rest + countChange (a - coin) (coin :: rest)
termination_by a cs => (a, cs.length)
decreasing_by
  · exact Prod.Lex.right a (by simp)
  · exact Prod.Lex.right a (by simp)
  · rename_i h
    simp at h
    exact Prod.Lex.left _ _ (by omega)

#eval countChange 100 [50, 25, 10, 5, 1]   -- 292
#eval countChange 11 [5, 1]                -- 3：5+5+1、5+1×6、1×11

/-! ## 4. 成長階

- 線性遞迴階乘：步數 Θ(n)，空間 Θ(n)
- 迭代階乘：步數 Θ(n)，空間 Θ(1)
- 樹遞迴 fib：步數 Θ(φⁿ)（φ = 黃金比），空間 Θ(n)
- countChange：步數 Θ(n·k)（k = 幣值數），空間 Θ(n)

Lean 有個免費的保險：所有 `def` 都要證明會終止（結構遞迴），
無窮迴圈在型別層面就被擋掉。 -/

/-! 重點回顧：

1. 同一個函數，遞迴與迭代版本空間成長不同
2. 迭代 = 狀態濃縮在參數裡的遞迴（TailRec）
3. 樹遞迴自然表達「分支搜索」，代價是重複計算
4. 成長階：改變演算法，比加速機器有效得多

下一章：把「過程」升級成資料——高階過程。 -/

