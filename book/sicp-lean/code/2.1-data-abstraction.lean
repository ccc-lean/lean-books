/-!
# 第四章：資料抽象——資料的意義

- 前一章：03.higher-order.lean(03-higher-order.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/2.1-data-abstraction.lean`

過程可以抽象，資料也可以：**使用者只需要「建構子」與「選擇子」，
不需要知道內部表示**。SICP 用有理數演示這件事——
本章用 Lean 重演，最後回答那個哲學問題：「資料到底是什麼？」
-/

/-! ## 1. 有理數：一個抽象屏障

先只依賴「承諾」：constructor `makeRat n d` 建 n/d，
selectors `numer`/`denom` 取分子分母。上層運算全部用承諾寫： -/

structure MyRat where
  numer : Nat
  denom : Nat

def addRat (x y : MyRat) : MyRat := { numer := x.numer * y.denom + y.numer * x.denom, denom := x.denom * y.denom }

def mulRat (x y : MyRat) : MyRat := { numer := x.numer * y.numer, denom := x.denom * y.denom }

/-! ## 2. 表示法的自由

上層沒提到「約分」這件事。表示法可以隨時改——
例如改成建構時就約分（利用 Lean 的 gcd，把不變量塞進建構子）： -/

def makeRat (n d : Nat) : MyRat :=
  match d with
  | 0 => { numer := n, denom := 1 }      -- 防呆：分母不為零
  | d + 1 =>
    let g := Nat.gcd n (d + 1)
    { numer := n / g, denom := (d + 1) / g }

#eval addRat (makeRat 1 2) (makeRat 1 4)    -- { numer := 6, denom := 8 }：未約分！
#eval mulRat (makeRat 2 3) (makeRat 3 4)    -- { numer := 6, denom := 12 }
#eval makeRat 2 4                           -- { numer := 1, denom := 2 }：makeRat 會約分

/-! 上面故意用「不約分」的原始建構子展示兩層的差別：
`addRat`/`mulRat` 寫在屏障之上，只管數學關係；
要不要約分，是屏障之下（表示法層）的選擇——
換掉 `makeRat` 就好，`addRat`/`mulRat` 一行都不用動。
這就是**抽象屏障**（abstraction barrier）。 -/

/-! ## 3. 資料到底是什麼？

SICP 的哲學時刻：如果只用「能通過某組測試的東西」定義資料，
那麼**函數也可以是資料**。用匿名函數實作 pair——
不是模擬，是真的能跑： -/

/-- 直接用「兩個投影寫進一個閉包」表示 pair（多型版本要 universe 技巧，
    這裡針對 Nat 演示）。 -/
def konsN (a b : Nat) : (Bool → Nat) :=
  fun sel => if sel then a else b

def karN (p : Bool → Nat) : Nat := p true
def kdrN (p : Bool → Nat) : Nat := p false

#eval karN (konsN 3 4)              -- 3
#eval kdrN (konsN 3 4)              -- 4

/-! `konsN 3 4` 的「資料」其實是個閉包；`karN`/`kdrN` 只是呼叫它。
   只要 karN(konsN(a,b)) = a、kdrN(konsN(a,b)) = b 成立，
   這對函數就**是** pair——資料 = 滿足公理的任何東西。 -/

/-! ## 4. Lean 的答案：歸納型別 + 抽象屏障 -/

/-- 用 inductive 定義 pair：constructor 就是資料，模式匹配就是 selector。 -/
inductive Pair (α β : Type) where
  | mk (fst : α) (snd : β) : Pair α β

def pairFst {α β : Type} : Pair α β → α
  | .mk a _ => a

def pairSnd {α β : Type} : Pair α β → β
  | .mk _ b => b

#eval pairFst (.mk 10 20)           -- 10
#eval pairSnd (.mk 10 20)           -- 20

/-! ## 5. 閉包也可以是「數字」：Church 數

把資料即函數推到底——自然數本身也能用函數表示：
zero = 不套用 f；succ n = 多套用一次。 -/

def churchZero : (Nat → Nat) → Nat → Nat := fun _ x => x
def churchSucc (n : (Nat → Nat) → Nat → Nat) : (Nat → Nat) → Nat → Nat :=
  fun f x => f (n f x)

def churchAdd (m n : (Nat → Nat) → Nat → Nat) : (Nat → Nat) → Nat → Nat :=
  fun f x => m f (n f x)

#eval churchZero (· + 1) 0                     -- 0
#eval churchSucc (churchSucc churchZero) (· + 1) 0                 -- 2
#eval churchAdd (churchSucc churchZero)
                (churchSucc (churchSucc churchZero)) (· + 1) 0     -- 3

/-! 重點回顧：

1. 資料抽象 = constructor + selector 的承諾，上層程式碼只依賴承諾
2. 表示法可以自由更換——不變量可以塞進建構子
3. 資料 = 滿足一組公理的任何東西；閉包可以當 pair、當數字
4. Lean 的 inductive 是「編譯器保證公理成立」的資料抽象

下一章：把 pair 疊成序列、把序列疊成樹——階層式資料。 -/

