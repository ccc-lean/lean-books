/-!
# 終章：寄存器機器與型別即規格

- 前一章：[4.1-evaluator.md](4.1-evaluator.md)
- 執行：`lake env lean doc/book/sicp-lean/code/5.1-register-machines.lean`

SICP 第五章把抽象層再往下挖：任何 eval/apply 終究跑在
**寄存器機器**（register machine）上——只有寄存器、指令指標與
簡單指令。本章寫一台小小的機器跑 GCD，再證一個定理收尾：
這本書的全部故事，在 Lean 裡是**型別即規格**。
-/

/-! ## 1. 機器 = 寄存器 + 指令序列 -/

/-- 指令集：檢查後跳兩路、常數賦值、寄存器搬移、取餘、結束。 -/
inductive Instr where
  | test  (r : String) (jumpTo : String) : Instr   -- 若寄存器為 0 跳到 jumpTo
  | goto  (label : String) : Instr
  | assign (r : String) (val : Nat) : Instr        -- r := 常數
  | assignReg (r s : String) : Instr               -- r := 寄存器 s
  | assignRem (r a b : String) : Instr             -- r := a mod b
  | done : Instr

/-- 程式 = 標籤 → 指令序列。 -/
abbrev Program := List (String × List Instr)

/-- 取得標籤對應的平鋪指令位置（展開後的 pc）。 -/
def labelPos (prog : Program) (label : String) : Nat :=
  go prog 0
where
  go : Program → Nat → Nat
    | [], _ => 0
    | (l, instrs) :: rest, acc =>
      if l == label then acc else go rest (acc + instrs.length)

/-! ## 2. 執行：狀態是 (pc, 寄存器)——第七章的 State 登場 -/

/-- 機器狀態：指令指標 + 寄存器組。 -/
abbrev Machine := Nat × List (String × Nat)

def regGet (name : String) : List (String × Nat) → Nat
  | [] => 0
  | (k, v) :: rest => if k == name then v else regGet name rest

def regSet (name : String) (v : Nat) : List (String × Nat) → List (String × Nat)
  | [] => [(name, v)]
  | p :: rest => if p.1 == name then (name, v) :: rest else p :: regSet name v rest

/-- 展開程式成平鋪指令串。 -/
def flatten (prog : Program) : List Instr :=
  prog.flatMap (·.2)

/-- 跑機器：fuel 限制步數（第五章的原則：機器會轉多久由程式決定）。 -/
partial def run (prog : Program) : Machine → Nat → Machine
  | (pc, regs), 0 => (pc, regs)
  | (pc, regs), fuel + 1 =>
    let code := flatten prog
    match code[pc]? with
    | none => (pc, regs)
    | some instr =>
      match instr with
      | .test r toLabel =>
        if regGet r regs == 0 then run prog (labelPos prog toLabel, regs) fuel
        else run prog (pc + 1, regs) fuel
      | .goto toLabel => run prog (labelPos prog toLabel, regs) fuel
      | .assign r v => run prog (pc + 1, regSet r v regs) fuel
      | .assignReg r s => run prog (pc + 1, regSet r (regGet s regs) regs) fuel
      | .assignRem r a b => run prog (pc + 1, regSet r (regGet a regs % regGet b regs) regs) fuel
      | .done => (pc, regs)

/-! ## 3. GCD 機器：SICP 5.1 的例子 -/

/-- 歐幾里得輾轉相除：a、b 輾轉（經暫存器 t）直到 b 為 0——SICP 5.1 原例。 -/
def gcdMachine : Program :=
  [ ("start", [.test "b" "done",
               .assignRem "t" "a" "b",   -- t := a mod b
               .assignReg "a" "b",       -- a := b
               .assignReg "b" "t",       -- b := t
               .goto "start"]),
    ("done",  [.done]) ]

def runGcd (a b : Nat) : Nat :=
  let (_, regs) := run gcdMachine (labelPos gcdMachine "start",
                                  [("a", a), ("b", b)]) 1000
  regGet "a" regs

#eval runGcd 48 18                    -- 6
#eval runGcd 259 111                  -- 37（259 = 7×37, 111 = 3×37）

/-! eval/apply 的雙迴圈，最後變成 pc 的跳轉與寄存器的搬移——
    抽象層一路往下：語言 → 直譯器 → 機器 → 指令。
    SICP 用這條路解釋「計算是什麼」；Lean 的 compiler/VM
    也是同一條路（Lean 編譯到 IR，IR 跑在 C 上）。 -/

/-! ## 4. 收尾：型別即規格 -/

/-- 第一章（1.2 節）的遞迴階乘。 -/
def factRec (n : Nat) : Nat :=
  match n with
  | 0 => 1
  | k + 1 => (k + 1) * factRec k

/-- 迭代階乘。 -/
def factIter (n : Nat) : Nat :=
  go n 1
where
  go : Nat → Nat → Nat
    | 0, product => product
    | k + 1, product => go k (product * (k + 1))

/-- 引理：迭代版每步的狀態 (k, product) 恆滿足 product = p × k!。 -/
theorem go_eq : ∀ (k p : Nat), factIter.go k p = p * factRec k
  | 0, p => by simp [factIter.go, factRec]
  | k + 1, p => by
    simp only [factIter.go, go_eq k (p * (k + 1)), factRec]
    rw [Nat.mul_assoc]

/-- 定理：第一章的兩種階乘寫法，本來就一樣——現在是定理了。 -/
theorem factIter_eq_factRec (n : Nat) : factIter n = factRec n := by
  simp only [factIter, go_eq]
  simp

#check factIter_eq_factRec           -- 一個定理，一輩子有效

/-! SICP 教你「程序是怎麼動的」；Lean 補上最後一塊：
**程序為什麼是對的**。SICP 每個抽象屏障，在 Lean 都是一個型別；
每個介面承諾，都可以變成定理。SICP 的故事停在機器；
Lean 的故事從機器繼續往上——
「程式的構造與解釋」最後一章，是證明。 -/

/-! 全書回顧：

| SICP 章 | 本書 | Lean 對應物 |
|---|---|---|
| 1 構造過程抽象 | 1.1–1.3 | def、遞迴/迭代、高階函數 |
| 2 構造資料抽象 | 2.1–2.3 | inductive、泛型、型別類別 |
| 3 模組化、物件與狀態 | 3.1–3.2 | State monad、CoList 流 |
| 4 元語言抽象 | 4.1 | 自製 eval/apply |
| 5 寄存器機器 | 5.1 | 指令直譯迴圈 + 定理 |

資料抽象 → 抽象屏障 → 型別；
程序抽象 → 高階函數 → 泛型；
狀態 → State monad；流 → CoList；
元語言 → Expr + eval；機器 → 型別即規格。
SICP 問「如何組織複雜性」；Lean 的答案多了一個字：
**被證明的**複雜性組織。 -/
