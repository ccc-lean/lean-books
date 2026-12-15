/-!
# 第五章：階層式資料——序列、樹與集合

- 前一章：04.data-abstraction.lean(04-data-abstraction.lean)
- 執行：`lake env lean doc/book/sicp-lean/code/2.2-hierarchical.lean`

pair 可以疊成序列，序列可以疊成樹。這一章自製 List 的三大件
（map/filter/fold）、走訪樹、枚舉組合，最後做集合——
全程只用最原始的遞迴，看清「內建」到底是怎麼來的。
-/

/-! ## 1. 自製序列三大件 -/

inductive Lst (α : Type) where
  | nil : Lst α
  | cons (head : α) (tail : Lst α) : Lst α

def lstMap {α β : Type} (f : α → β) : Lst α → Lst β
  | .nil => .nil
  | .cons x xs => .cons (f x) (lstMap f xs)

def lstFilter {α : Type} (p : α → Bool) : Lst α → Lst α
  | .nil => .nil
  | .cons x xs => if p x then .cons x (lstFilter p xs) else lstFilter p xs

def lstAppend {α : Type} : Lst α → Lst α → Lst α
  | .nil, ys => ys
  | .cons x xs, ys => .cons x (lstAppend xs ys)

def lstLength {α : Type} : Lst α → Nat
  | .nil => 0
  | .cons _ xs => 1 + lstLength xs

def fromList {α : Type} : List α → Lst α
  | [] => .nil
  | x :: xs => .cons x (fromList xs)

def toList {α : Type} : Lst α → List α
  | .nil => []
  | .cons x xs => x :: toList xs

#eval toList (lstMap (· * 10) (fromList [1, 2, 3]))          -- [10, 20, 30]
#eval toList (lstFilter (· % 2 == 0) (fromList [1, 2, 3, 4]))  -- [2, 4]
#eval lstLength (fromList ["a", "b", "c"])                   -- 3

/-! ## 2. 樹：pair 的階層 -/

inductive Tree (α : Type) where
  | leaf : α → Tree α
  | node : Tree α → Tree α → Tree α

/-- 把樹上每個元素乘上 n。 -/
def scaleTree {α : Type} [Mul α] (n : α) : Tree α → Tree α
  | .leaf x => .leaf (n * x)
  | .node l r => .node (scaleTree n l) (scaleTree n r)

/-- 把樹攤平成序列（fringe 問題）。 -/
def fringe {α : Type} : Tree α → List α
  | .leaf x => [x]
  | .node l r => fringe l ++ fringe r

def myTree : Tree Nat := .node (.leaf 1) (.node (.leaf 2) (.leaf 3))

#eval fringe (scaleTree 10 myTree)          -- [10, 20, 30]

/-! 樹遞迴的味道：`fringe` 對兩棵子樹各自遞迴，再用 `++` 接起來。
    內建 List 就是以這種 pair 疊法為原型（2.2 節的核心圖像）。 -/

/-! ## 3. 枚舉：子集合與排列 -/

/-- 冪集：{1,2,3} 的所有子集。遞迴式：不選 x 的子集 ∪ 選了 x 的子集。 -/
def subsets {α : Type} : List α → List (List α)
  | [] => [[]]
  | x :: xs =>
    let rest := subsets xs
    rest ++ rest.map (x :: ·)

#eval subsets [1, 2, 3]
-- [[], [3], [2], [2, 3], [1], [1, 3], [1, 2], [1, 2, 3]]

/-- 把 x 插進序列的每個可能位置。 -/
def insertAll {α : Type} (x : α) : List α → List (List α)
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertAll x ys).map (fun p => y :: p)

/-- 全排列：其餘元素的排列，每個再把 x 插到每個位置。 -/
def permutations {α : Type} : List α → List (List α)
  | [] => [[]]
  | x :: xs => (permutations xs).flatMap (insertAll x)

#eval permutations [1, 2, 3]
-- [[1, 2, 3], [2, 1, 3], [2, 3, 1], [1, 3, 2], [3, 1, 2], [3, 2, 1]]

/-! ## 4. 集合：同一個介面，不同表示 -/

/-- 無序串列表示：查詢 O(n)。 -/
def elementOfSet {α : Type} [BEq α] (x : α) : List α → Bool
  | [] => false
  | y :: ys => x == y || elementOfSet x ys

def adjoinSet {α : Type} (x : α) (xs : List α) : List α := x :: xs

def unionSet {α : Type} [BEq α] (xs ys : List α) : List α :=
  xs.filter (fun x => !elementOfSet x ys) ++ ys

/-- 有序串列表示：查詢可以提前停止。 -/
def elementOfOrdSet (x : Nat) : List Nat → Bool
  | [] => false
  | y :: ys =>
    if x < y then false
    else if x == y then true
    else elementOfOrdSet x ys

def adjoinOrdSet (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys =>
    if x < y then x :: y :: ys
    else if x == y then y :: ys
    else y :: adjoinOrdSet x ys

#eval elementOfOrdSet 5 [2, 4, 6, 8]        -- false
#eval adjoinOrdSet 5 [2, 4, 6, 8]           -- [2, 4, 5, 6, 8]

/-- 二元搜尋樹表示：值存在節點上，左小右大，查詢 O(log n)——每層丟掉一半。 -/
inductive BTree where
  | empty : BTree
  | node (val : Nat) (left : BTree) (right : BTree) : BTree

def elemTree (x : Nat) : BTree → Bool
  | .empty => false
  | .node v l r =>
    if x == v then true
    else if x < v then elemTree x l
    else elemTree x r

def adjoinTree (x : Nat) : BTree → BTree
  | .empty => .node x .empty .empty
  | .node v l r =>
    if x < v then .node v (adjoinTree x l) r
    else .node v l (adjoinTree x r)

def myBTree : BTree :=
  [5, 3, 8, 1, 4].foldl (fun t x => adjoinTree x t) .empty

#eval elemTree 4 myBTree                   -- true
#eval elemTree 6 myBTree                   -- false

/-! 同一個「集合」介面，三種表示：小集合用無序串列、
經常查詢用有序串列、大量資料用搜尋樹。
**表示法選擇 = 資料抽象 + 成長階分析**（第二章的回响）。 -/

/-! ## 5. 符號資料：程式能操作的「語言」 -/

/-- 引號讓資料「不化簡」——Lean 的字串扮演 quote 的角色。 -/
def isVar (s : String) : Bool := s.startsWith "x"

#eval isVar "x1"                            -- true
#eval isVar "plus"                          -- false

/-! 重點回顧：

1. map/filter/append 全部是「對頭元素遞迴、對尾串列呼叫自己」
2. 樹 = 分叉的序列；fringe/scaleTree 是樹遞迴標準形
3. subsets/permutations：枚舉也是樹遞迴
4. 同一介面、多種表示——與第六章的泛型運算接軌

下一章：用 Lean 的型別類別把「多種表示」變成語言級功能。 -/

