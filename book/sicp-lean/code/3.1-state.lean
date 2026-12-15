/-!
# 第七章：模組化、物件與狀態

- 前一章：06.generic-ops.lean(06-generic-ops.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/3.1-state.lean`

到這裡為止的 Lean 都是純函數：同輸入必同輸出。但「物件」的本質是
**有狀態、會隨時間改變**的東西。SICP 用 assignment 建立物件；
Lean 沒有隱式可變變數，卻有更誠實的工具：**把狀態寫在型別裡的
State monad**。本章自己造一個。
-/

/-! ## 1. 自己造 State monad -/

/-- 「帶狀態的計算」：吃舊狀態 σ，回傳 (結果, 新狀態)。 -/
def MyState (σ α : Type) := σ → (α × σ)

/-- 純值：不碰狀態。 -/
def stPure {σ α : Type} (a : α) : MyState σ α := fun s => (a, s)

/-- 串接：m1 的結果餵給 m2，狀態一路傳遞。 -/
def stBind {σ α β : Type} (m : MyState σ α) (f : α → MyState σ β) : MyState σ β :=
  fun s => let (a, s') := m s; f a s'

/-- 讀狀態。 -/
def stGet {σ : Type} : MyState σ σ := fun s => (s, s)

/-- 寫狀態。 -/
def stPut {σ : Type} (s : σ) : MyState σ Unit := fun _ => ((), s)

instance : Monad (MyState σ) where
  pure := stPure
  bind := stBind

/-- 抽出「跑一段帶狀態計算」的動作。 -/
def runMyState {σ α : Type} (m : MyState σ α) (s : σ) : α × σ := m s

/-! do 記法自動可用——因為 Monad instance 定義好了。
    狀態的「看不見的傳遞」現在顯式存在於型別 `MyState σ α` 裡。 -/

/-! ## 2. make-withdraw：經典的「提款機物件」 -/

/-- 提款：狀態是餘額 Nat，結果是本此提款後的餘額。 -/
def withdraw (amount : Nat) : MyState Nat Nat := do
  let balance ← stGet
  if amount > balance then
    return balance                          -- 餘額不足：不動
  else
    stPut (balance - amount)                -- 扣款
    return balance - amount

#eval runMyState (do
  let _ ← withdraw 10
  let _ ← withdraw 20
  withdraw 15) 100                          -- (55, 55)：100-10-20-15

#eval runMyState (do
  let _ ← withdraw 50
  withdraw 60) 100                          -- (50, 50)：第二次餘額不足

/-! `withdraw` 沒有任何全域變數，卻表達了「同一個帳戶的連續提款」——
    狀態被明寫在型別與參數裡。這就是 SICP 3.1 節 environment model
    的顯式版本：**閉包捕獲的環境，在 Lean 裡是明傳的狀態參數**。 -/

/-! ## 3. 隨機數生成器：狀態的典型應用 -/

/-- 線性同餘產生器。 -/
def nextRand (s : Nat) : Nat := (s * 1103515245 + 12345) % 2147483648

def rand : MyState Nat Nat := do
  let s ← stGet
  let s' := nextRand s
  stPut s'
  return s'

/-- 娜娜骰：把隨機數 mod 6 + 1。 -/
def rollDie : MyState Nat Nat := do
  let r ← rand
  return r % 6 + 1

#eval runMyState (do
  let a ← rollDie
  let b ← rollDie
  return a + b) 42                          -- 兩顆骰子的和

/-! ## 4. 環境模型的顯式版：閉包 = (參數, 本體, 捕獲的狀態)

SICP 用 set! 改變閉包捕獲的環境。Lean 的版本：closure 捕獲的
「環境」就是結構裡的一個欄位，更新 = 回傳新環境。 -/

/-- 計數器物件：value 是狀態，reset 歸零。 -/
structure Counter where
  value : Nat
deriving Repr

def counterInc : MyState Counter Nat := do
  let c ← stGet
  stPut { c with value := c.value + 1 }
  return c.value + 1

def counterReset : MyState Counter Unit :=
  stPut { value := 0 }

#eval runMyState (do
  let a ← counterInc
  let _ ← counterInc
  let b ← counterInc
  counterReset
  return (a, b)) { value := 0 }             -- ((1, 3), { value := 0 })：最後歸零

/-! ## 5. 對照組：IO 與 let mut -/

/-- 真正「會改變世界」的版本用 IO： -/

def demoIO : IO Unit := do
  let mut balance := 100
  balance := balance - 10
  balance := balance - 20
  IO.println s!"餘額：{balance}"

#eval demoIO                               -- 餘額：70

/-! 三種「狀態」的差別：

| 寫法 | 狀態在哪 | 適用 |
|---|---|---|
| 純遞迴參數 | 函數參數 | 演算法內部（第二章的迭代） |
| State monad | 型別 `MyState σ` | 可組合的狀態計算 |
| IO / let mut | 現實世界 | 真的會變的東西 |

Lean 的立場：**時間與身分不是語言的暗面，而是型別的明面**。
`withdraw` 的兩次呼叫「是同一個帳戶」，因為狀態被明確穿線；
純函數部分完全不受污染。 -/

/-! 重點回顧：

1. State monad = 「吃舊狀態、回傳新狀態」的函數，只是包了型別
2. do 記法讓狀態穿線隱形，但型別上仍然誠實
3. 物件 = 狀態 + 操作；帳戶、骰子、計數器都是同一模式
4. IO 是 State 的極端：整個世界當狀態

下一章：不用「改變」，也能模擬隨時間變化的系統——流。 -/

