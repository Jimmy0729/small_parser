# Flex/Bison 計算機

使用 Flex（詞法分析器）與 Bison（語法分析器）實作的簡易計算機，支援基礎四則運算、括號與變數賦值，並能精確回報語法錯誤的行號與 token。

## 功能

- 變數賦值：`x = 運算式`
- 四則運算：`+`、`-`、`*`、`/`，支援正確優先權與左結合律
- 括號分組
- 精確的錯誤訊息（含行號）

### 輸出範例

```
x = 3 + 4        →  7
y = x * 2        →  14
z = y / (x - 1)  →  2.33333
```

```
b = undef_var    →  Line 1: undef_var is undefined
c = * 3          →  Line 2: syntax error with token "*"
```

---

## 環境需求

### macOS（Apple Silicon / Intel）

安裝 [Homebrew](https://brew.sh)，再執行：

```bash
brew install flex bison
```

> Makefile 會自動偵測 Apple Silicon（`arm64`）或 Intel，使用對應的 Homebrew 路徑。

### Linux（Ubuntu / Debian / WSL）

```bash
sudo apt update
sudo apt install flex bison gcc make
```

### Windows — MSYS2（推薦，不需虛擬機）

1. 下載並安裝 [MSYS2](https://www.msys2.org)
2. 開啟 **MSYS2 MinGW64** 終端機
3. 執行：

```bash
pacman -S flex bison mingw-w64-x86_64-gcc make
```

### Windows — WSL

從 Microsoft Store 安裝 Ubuntu，再依照上方 Linux 的步驟操作。

---

## 編譯

```bash
make
```

清除編譯產物：

```bash
make clean
```

---

## 使用方式

### 互動模式

```bash
./calc
```

每行輸入一個指令，按 `Ctrl+D`（macOS/Linux）或 `Ctrl+Z` 再按 `Enter`（Windows）結束。

### 從檔案讀取

```bash
./calc < input.txt
```

### 只看計算結果（隱藏錯誤訊息）

```bash
./calc < input.txt 2>/dev/null
```

### 只看錯誤訊息

```bash
./calc < input.txt 1>/dev/null
```

### 將所有輸出存入檔案

```bash
./calc < input.txt > output.txt 2>&1
```

---

## 輸入格式

每一行必須符合以下格式：

```
變數 = 運算式
```

| 規則 | 範例 |
|---|---|
| 變數命名規則與 C 語言識別碼相同 | `x`、`my_var`、`result1` |
| 數值為正實數 | `3`、`3.14` |
| 空白行會被忽略 | |
| 每行只能有一個賦值指令 | `x = (a + b) * c` |

### `input.txt` 範例

```
x = 3 + 4
y = x * 2
z = (y - 1) / x
result = x * (y + z)
```

---

## 錯誤訊息格式

| 情況 | 格式 | 範例 |
|---|---|---|
| 使用未定義的變數 | `Line N: 變數名 is undefined` | `Line 3: foo is undefined` |
| 語法錯誤 | `Line N: syntax error with token "T"` | `Line 2: syntax error with token "*"` |

發生錯誤後，程式會自動跳過該行並繼續解析後續行。
