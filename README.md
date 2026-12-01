# Mini-LISP Interpreter

使用 C++、Flex（Lex）與 Bison（Yacc）實作的 Mini-LISP 直譯器，為 Compiler Final Project 的實作成果。專案透過詞法分析與語法分析建立抽象語法樹（AST），再利用遞迴 DFS 執行程式，並以 Symbol Table 與 Environment 實作變數、函式、靜態作用域及閉包。

## Features

### Basic Features

| 功能 | 說明 |
| --- | --- |
| Syntax Validation | 偵測不符合文法的輸入，輸出 `syntax error`。 |
| Print | 支援 `print-num` 與 `print-bool`。 |
| Numerical Operations | 支援 `+`、`-`、`*`、`/`、`mod`、`>`、`<`、`=`。 |
| Logical Operations | 支援 `and`、`or`、`not`。 |
| If Expression | 根據布林條件選擇並執行對應的 expression。 |
| Variable Definition | 使用 `define` 定義變數。 |
| Anonymous Function | 使用 `fun` 建立並呼叫匿名函式。 |
| Named Function | 使用 `define` 儲存函式，再透過名稱呼叫。 |

### Bonus Features

| 功能 | 說明 |
| --- | --- |
| Recursion | 支援遞迴函式呼叫。 |
| Type Checking | 檢查 number、boolean 與 function 型別是否符合運算需求。 |
| Nested Function | 支援函式內部的 `define`、巢狀函式與 Static Scope。 |
| First-class Function & Closure | 函式可以作為參數、回傳值及變數的值，並保留定義時的環境。 |

## Project Structure

```text
Mini-LISP/
├── Token.l       # Lexical analysis
├── Parser.y      # Grammar, AST and interpreter
└── README.md     # Project documentation
```

編譯後會產生 `Parser.tab.c`、`Parser.tab.h`、`lex.yy.c` 及執行檔。

## Build and Run

### Requirements

- Flex
- GNU Bison
- g++（支援 C++11，且提供 `<bits/stdc++.h>`）

請確認原始碼檔名為 `Token.l` 與 `Parser.y`，並在專案資料夾下執行指令。

### Windows (PowerShell)

```powershell
bison -d Parser.y
flex Token.l
g++ -std=c++11 Parser.tab.c lex.yy.c -o mini.exe
.\mini.exe
```

輸入 Mini-LISP 程式後，按下 `Ctrl + Z`，再按 `Enter` 送出 EOF。也可以將程式儲存成 `test.lsp`，透過檔案執行：

```powershell
Get-Content test.lsp | .\mini.exe
```

### Linux

```bash
bison -d Parser.y
flex Token.l
g++ -std=c++11 Parser.tab.c lex.yy.c -o mini
./mini < test.lsp
```

若直接執行 `./mini` 並手動輸入，使用 `Ctrl + D` 送出 EOF。

## Implementation

### Execution Flow

```mermaid
flowchart TD
    A[Mini-LISP Source Code] --> B[Flex - Lexical Analysis]
    B -->|Tokens and semantic values| C[Bison - Syntax Analysis]
    C -->|AST| D[DFS Evaluation]
    D <-->|Variable and function lookup| E[Symbol Table and Environment]
    D --> F[Output or Error Message]
```

`main()` 先呼叫 `yyparse()` 完成語法分析，再透過 `dfs(root)` 執行整棵 AST。因此，互動式輸入必須先送出 EOF，程式才會開始執行。一般 expression 只會回傳值，必須使用 `print-num` 或 `print-bool` 才會顯示結果。

### 1. Lexical Analysis (`Token.l`)

Flex 使用 regular expressions 辨識數字、識別字、布林值、保留字、運算子與括號，並透過 `yylval` 將數值及識別字傳遞給 Parser。空白字元會被忽略，無法辨識的字元則回傳 `INVALID`。

### 2. Syntax Analysis and AST (`Parser.y`)

Bison 依照 Mini-LISP Grammar 解析 Token，並使用 semantic actions 建立 AST。每個 `Node` 以 `type` 儲存節點種類，並透過 `left`、`right` 連接子節點。

例如 `(+ 1 2 3)` 會建立以下二元樹：

```text
      PLUS
     /    \
    1     PLUS
          /  \
         2    3
```

為了在二元樹中表示多個 statement、參數及 expression，另外定義以下輔助節點：

| Node Type | 用途 |
| --- | --- |
| `SEQ` | 依序執行左右子樹，並回傳右子樹的結果。 |
| `EQUAL_EXP` | 串接等值比較的運算元。 |
| `IF_EXP` | 儲存 then 與 else 分支。 |
| `FUN_IDS` | 串接函式參數名稱。 |
| `FUN_CALL` | 儲存被呼叫的函式與實際參數。 |
| `PARAM_LIST` | 串接傳入函式的 expression。 |

函式主體支援零個或多個 `define`，最後接一個 expression。Parser 使用 `SEQ` 串接定義與最終 expression。

### 3. Evaluation and Type Checking

`dfs()` 依據 `Node.type` 選擇對應的運算，遞迴求值並回傳 `val`。`val` 可儲存數字、布林值，或函式 AST 與其定義環境。

`Node.type` 與 `val.type` 都使用整數常數表示種類。`type_name()` 將型別轉換成名稱，`check_type()` 檢查預期型別與實際型別是否相符。

### 4. Symbol Table, Static Scope and Closure

- `table`：全域 Symbol Table，使用 `unordered_map<string, val>` 儲存全域變數與函式。
- `Env`：每次呼叫函式時建立的區域環境，包含 `vars` 與指向外層環境的 `parent`。
- `local_env`：指向目前正在執行的區域環境。

查詢識別字時，先搜尋目前的區域環境，再透過 `parent` 搜尋外層環境，最後搜尋全域 `table`。

建立函式時，`result.env = local_env` 保存定義時的環境；呼叫函式時，`new_env->parent = fun.env` 將新環境連接至該定義環境，因此採用 Static Scope，而非 Dynamic Scope。

實際參數先在呼叫者的環境中求值，再切換到新的區域環境執行函式主體。函式執行完畢後恢復原本的 `local_env`。被回傳的函式仍可透過 `env` 存取先前的區域變數，因此能實作 Closure。

## Examples

以下範例可分別儲存成測試檔執行。

### Arithmetic and Logical Operations

```lisp
(print-num (+ 1 2 3))
(print-num (/ 9 2))
(print-bool (= 1 1 1))
(print-bool (and #t #f))
```

Expected output:

```text
6
4
#t
#f
```

### Variables and Functions

```lisp
(define x 10)
(define f (fun (x) (+ x 1)))
(print-num (f 20))
(print-num x)
```

Expected output:

```text
21
10
```

### Recursion

```lisp
(define fact
  (fun (n)
    (if (= n 0) 1 (* n (fact (- n 1))))))
(print-num (fact 5))
```

Expected output:

```text
120
```

### Nested Function

```lisp
(define dist-square
  (fun (x y)
    (define square (fun (x) (* x x)))
    (+ (square x) (square y))))
(print-num (dist-square 6 10))
```

Expected output:

```text
136
```

### First-class Function and Closure

```lisp
(define foo (fun (f x) (f x)))
(print-num (foo (fun (x) (- x 1)) 11))

(define add-x (fun (x) (fun (y) (+ x y))))
(define z (add-x 10))
(print-num (z 5))
```

Expected output:

```text
10
15
```

### Type Error

```lisp
(+ 1 #t)
```

Expected output:

```text
Type Error: Expect 'number' but got 'boolean'.
```

### Syntax Error

```lisp
(-)
```

Expected output:

```text
syntax error
```

## Current Limitations

- 目前使用 `int` 儲存數字，未處理整數溢位或除零例外。
- 尚未完整處理未定義識別字、同一作用域重複定義及函式參數數量不符等錯誤。
- AST、識別字字串與 Env 使用動態記憶體配置，目前尚未實作完整的記憶體回收。
- 目前支援的函式關鍵字為 `fun`，而非 `lambda`；此專案並非完整的 LISP 語言實作。

## Testing Status

先前的 PowerShell 執行紀錄已涵蓋八項基本功能及四項 Bonus，包括遞迴、巢狀函式、函式傳參及閉包。README 中的輸出為對應範例的預期結果；最新版本仍應重新編譯並執行測資，且尚未確認所有隱藏測資或錯誤訊息的精確評分格式。
