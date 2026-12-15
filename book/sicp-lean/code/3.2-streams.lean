/-!
# 第八章：流——用「惰性」模擬時間

- 前一章：07.state.lean(07-state.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/3.2-streams.lean`

第七章用「改變狀態」模擬時間；這一章反其道而行：
**流（stream）把時間展開成序列**——整個系統的歷史一次給足，
不變數直接寫成序列之間的關係。關鍵技術是**惰性求值**：
下一個元素需要時才算。
-/

/-! ## 1. 自製流：尾端是個 thunk -/

/-- 流 = 一個元素 + 一個「還沒執行」的尾端。 -/
inductive CoList (α : Type) where
  | snil : CoList α
  | scons (head : α) (tail : Unit → CoList α) : CoList α
deriving Inhabited

/-- 取前 n 個元素。 -/
def take {α : Type} : Nat → CoList α → List α
  | 0, _ => []
  | _ + 1, .snil => []
  | n + 1, .scons x tail => x :: take n (tail ())

/-- 惰性 map：頭立刻算，尾端包進 thunk。 -/
def sMap {α β : Type} (f : α → β) : CoList α → CoList β
  | .snil => .snil
  | .scons x tail => .scons (f x) (fun () => sMap f (tail ()))

def sFilter {α : Type} (p : α → Bool) : CoList α → CoList α
  | .snil => .snil
  | .scons x tail =>
    if p x then .scons x (fun () => sFilter p (tail ()))
    else sFilter p (tail ())

/-! ## 2. 第一條無窮流：整數序列 -/

/-- n, n+1, n+2, …——尾端只有被 `take` 時才會展開。
    （產生器本身不終止——「持續生產」正是流的定義——
    所以標 `partial`：Lean 的總性保證讓位給生產性。） -/
partial def integersFrom (n : Nat) : CoList Nat :=
  .scons n (fun () => integersFrom (n + 1))

#eval take 10 (integersFrom 1)
-- [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

#eval take 5 (sMap (fun x => x * x) (integersFrom 1))
-- [1, 4, 9, 16, 25]

/-! `integersFrom 1` 這個值「無窮大」卻能存在記憶體裡——
    因為 tail 是閉包，只在需要時求值。**delay** 寫在型別裡：`Unit → CoList α`；
    **force** 就是呼叫 `tail ()`。 -/

/-! ## 3. 篩法：無窮的質數流 -/

/-- 埃拉托斯特尼篩：流版本的遞迴定義。
    primes = (2 … ∞) 篩掉所有已知質數的倍數。 -/
partial def sieve : CoList Nat → CoList Nat
  | .snil => .snil
  | .scons p tail =>
    .scons p (fun () => sieve (sFilter (fun x => x % p != 0) (tail ())))

def primes : CoList Nat := sieve (integersFrom 2)

#eval take 15 primes
-- [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]

/-! 注意 `primes` 用**自己**定義自己（遞迴資料）。
    這在嚴格求值下是無窮迴圈，在流之下卻完全可行——
    SICP 說這是「把程式寫成數學定義」的極致示範。 -/

/-! ## 4. 用流表達「系統的歷史」 -/

/-- 牛頓迭代求 √x：把每一步的猜測值排成流。 -/
partial def sqrtStream (x : Float) : CoList Float :=
  .scons 1.0 (fun () => sMap (fun g => (g + x / g) / 2) (sqrtStream x))

/-- 相鄰兩元素的絕對差流（aux 版避免重複展開尾端）。 -/
def adjacentDiffsAux (x : Float) : CoList Float → CoList Float
  | .snil => .snil
  | .scons y rest => .scons (y - x).abs (fun () => adjacentDiffsAux y (rest ()))

def adjacentDiffs : CoList Float → CoList Float
  | .snil => .snil
  | .scons x rest => adjacentDiffsAux x (rest ())

/-- 流版的「夠好了嗎」：找第一個相鄰差值小於 ε 的猜測。 -/
def streamLimit (ε : Float) (s : CoList Float) : Float :=
  go 1000 (adjacentDiffs s) s
where
  go : Nat → CoList Float → CoList Float → Float
    | 0, _, _ => 0
    | _, .snil, _ => 0
    | _, _, .snil => 0
    | k + 1, .scons d drest, .scons v vrest =>
      if d < ε then v else go k (drest ()) (vrest ())

#eval streamLimit 0.00001 (sqrtStream 2.0)   -- ≈ 1.41421

/-! 「收斂」這件事現在被定義成**流的性質**（相鄰差值 → 0），
    而不是迴圈裡的 if。系統行為 = 一條流的形狀。 -/

/-! ## 5. 迭代流與費氏數列 -/

/-- f 的迭代序列：x, f(x), f(f(x)), … -/
partial def iterateS (f : α → α) (x : α) : CoList α :=
  .scons x (fun () => iterateS f (f x))

#eval take 8 (iterateS (· + 3) 0)
-- [0, 3, 6, 9, 12, 15, 18, 21]

/-! 對照第七章：同是「隨時間演化」，
    狀態版用 `MyState` 把每一步折疊成現在；
    流版用 `iterateS` 把每一步**攤開**成歷史。
    「物件與狀態」vs「流」——SICP 的兩種時間觀，Lean 都能表達。 -/

/-! 重點回顧：

1. 流的尾端是 `Unit → CoList α`：delay 顯式寫進型別
2. 無窮資料可以定義、可以計算——只要別全取
3. 篩法：用「定義」而非「迴圈」產生質數
4. 系統性質（收斂、單調、週期）= 流的形狀

下一章：用 Lean 寫一個能跑 Lean 式語言的直譯器——元語言抽象。 -/

