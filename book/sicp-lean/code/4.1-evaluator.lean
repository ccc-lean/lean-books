/-!
# 第九章：元語言抽象——寫一個直譯器

- 前一章：08.streams.lean(08-streams.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/4.1-evaluator.lean`

SICP 第四章的主張：**程式語言只是一種資料結構加上一個叫
`eval` 的函數**。這一章用 Lean 實作一個小型函數式語言——
有變數、有 lambda、有條件——親眼看著 eval/apply 的雙迴圈轉起來。
-/

/-! ## 1. 語言 = 資料結構 -/

/-- 一個小型 lambda 語言：數字、變數、加法、lambda、應用、條件。 -/
inductive Expr where
  | num  (n : Int) : Expr
  | var  (name : String) : Expr
  | add  (a b : Expr) : Expr
  | lam  (param : String) (body : Expr) : Expr
  | app  (fn arg : Expr) : Expr
  | ifz  (cond thn els : Expr) : Expr

/-- 求值結果：數字或閉包（參數 + 本體 + 捕獲的環境）。 -/
inductive Val where
  | vnum (n : Int) : Val
  | vclo (param : String) (body : Expr) (env : String → Option Val) : Val

/-- 環境：「名稱 → 值」的查詢函數（比對照表更 Lean——閉包捕環境）。 -/
abbrev Env := String → Option Val

def Env.empty : Env := fun _ => none

/-- 印結果用。 -/
def Val.toString : Val → String
  | .vnum n => s!"{n}"
  | .vclo p _ _ => s!"<λ{p}. …>"

instance : Repr Val where
  reprPrec v _ := Val.toString v

/-! ## 2. eval / apply：語言的雙迴圈 -/

/-- eval：把 Expr 化約成 Val。
    標 `partial`：直譯器會跑「任意」被直譯的程式，
    終止性屬於被直譯語言，Lean 無法（也不該）靜態保證——
    這正是「元」語言抽象的本質。 -/
partial def eval : Expr → Env → Option Val
  | .num n, _ => some (.vnum n)
  | .var x, env => env x
  | .add a b, env =>
    match eval a env, eval b env with
    | some (.vnum x), some (.vnum y) => some (.vnum (x + y))
    | _, _ => none
  | .lam p body, env => some (.vclo p body env)
  | .app fn arg, env =>
    match eval fn env, eval arg env with
    | some f, some a => apply f a
    | _, _ => none
  | .ifz c t e, env =>
    match eval c env with
    | some (.vnum 0) => eval t env
    | some (.vnum _) => eval e env
    | some (.vclo _ _ _) => none      -- 條件不是數字：型別錯誤
    | none => none
where
  -- apply：把值當函數呼叫
  apply : Val → Val → Option Val
    | .vclo p body cloEnv, argVal =>
      eval body (fun x => if x == p then some argVal else cloEnv x)
    | .vnum _, _ => none

/-! 看清楚這個結構（SICP 4.1 的核心）：

```text
eval (app f a) env = apply (eval f env) (eval a env)
apply (vclo p body env') arg = eval body (env' 加上 {p ↦ arg})
```

eval 遇到應用就轉手 apply；apply 遇到閉包就轉手 eval——
兩個函數互為對方的一部分，**語言的語意就長在這個雙迴圈上**。 -/

/-! ## 3. 試駕 -/

/-- 物件語言的運算子重載：`+` 直接組 Expr。 -/
instance : Add Expr where
  add := .add

notation "λ" p " => " e => Expr.lam p e

-- ((λx => x + 1) 41) → 42
def prog1 : Expr := .app (λ "x" => .var "x" + .num 1) (.num 41)

#eval eval prog1 Env.empty              -- some 42

-- λx => λy => x + y（柯里化）：先套 3 再套 4
def addCurry : Expr := λ "x" => λ "y" => .var "x" + .var "y"

#eval eval (.app (.app addCurry (.num 3)) (.num 4)) Env.empty
-- some 7

-- ifz：條件為 0 走 then 分支（SICP Scheme 是 #f 為假，這裡取 0 方便）
#eval eval (.ifz (.num 0) (.num 111) (.num 222)) Env.empty
-- some 111

-- 詞法作用域：λy => x 的 x 在「定義時」的環境裡查
def prog3 : Expr :=
  .app (.app (λ "x" => λ "y" => .var "x") (.num 1)) (.num 999)

#eval eval prog3 Env.empty              -- some 1：不是 999！

/-! `prog3` 回 1：閉包捕獲的是**定義時**的環境——
    詞法作用域（lexical scoping）就寫在 `vclo` 捕獲 `env` 那一行。 -/

/-! ## 4. 初始環境：讓語言可擴充 -/

/-- 全域環境：放進常數與函數定義。 -/
def envGlobal : Env := fun x =>
  match x with
  | "ten" => some (.vnum 10)
  | "inc" => some (.vclo "n" (.var "n" + .num 1) Env.empty)
  | _ => none

#eval eval (.var "ten" + .app (.var "inc") (.num 5)) envGlobal
-- some 16

/-! 語言的「標準庫」不過是一個初始環境。
    SICP 接著演示：惰性求值、非決定性求值、邏輯程式設計——
    全都是「改 eval 的某幾行」。直譯器是語言設計的實驗台。 -/

/-! 重點回顧：

1. 程式語言 = Expr 資料結構 + eval 函數
2. eval/apply 雙迴圈：應用↔閉包，語意生長的地方
3. 詞法作用域 = 閉包捕獲「定義時」的環境
4. 環境是查詢函數——閉包捕環境，正是 Lean 自己的運作方式
5. Lean 自己也是這樣被直譯/編譯的——元語言抽象是無限迴圈

終章：把這一切收攏——從 SICP 到 Lean 的型別即規格。 -/

