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

### 1. Lexical Analysis (`Token.l`)

Flex 使用 regular expressions 辨識數字、識別字、布林值、保留字、運算子與括號，並透過 `yylval` 將數值及識別字傳遞給 Parser。空白字元會被忽略，無法辨識的字元則回傳 `INVALID`。

### 2. Syntax Analysis and AST (`Parser.y`)

Bison 依照 Mini-LISP Grammar 解析 Token，並使用 semantic actions 建立 AST。每個 `Node` 以 `type` 儲存節點種類，並透過 `left`、`right` 連接子節點。


為了在二元樹中表示多個 statement、參數及 expression，另外定義以下輔助節點：

| Node Type | 用途 |
| --- | --- |
| `SEQ` | 依序執行左右子樹，並回傳右子樹的結果。 |
| `EQUAL_EXP` | 串接等值比較的運算元。 |
| `IF_EXP` | 儲存 then 與 else 分支。 |
| `FUN_IDS` | 串接函式參數名稱。 |
| `FUN_CALL` | 儲存被呼叫的函式與實際參數。 |
| `PARAM_LIST` | 串接傳入函式的 expression。 |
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

