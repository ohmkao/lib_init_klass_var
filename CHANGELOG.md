# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-04-18

### Added
- `include LibInitKlassVar` 為 class 注入 `init_initialize` 管線，於建構階段將 class 名稱拆解後依 `INIT_KLAS` 寫入 `@kla_xxx`
- 對應規則：
  - `Integer` → 取 class name 切片的指定索引（例：`0` 為全名字串、`1` 取第二層 Symbol、`-1` 取最後一段）
  - `Proc` → `proc.call(var_klass_name_arr)` 自訂轉換
  - `Array`（`[start, end]`）→ 取範圍並以 `_` join 成 Symbol
- `CFG_VAR_PREFIX_KLA` 預設為 `"kla"`，可覆寫改前綴
- 與 `LibInitArgType` / `LibInitOptHash` 共享 `init_initialize` 管線，可同時 include 於同一 class
- RSpec 測試覆蓋（6 examples）

### Dependencies
- **Runtime**：`activesupport >= 6.0`（使用 `Array#extract_options!` / `Object#try` / `Object#blank?`）
- **Peer dependencies**（需使用者在 Gemfile 直接 github 安裝）：
  - [`lib_tool_var`](https://github.com/ohmkao/lib_tool_var) v1.0.0+（提供 `build_variable_set`）
  - [`lib_tool_klass`](https://github.com/ohmkao/lib_tool_klass) v1.0.0+（提供 `parser_klass_name`）
  - [`lib_safe_const`](https://github.com/ohmkao/lib_safe_const) v1.0.0+（提供 `safe_const` / `safe_fetch`）

### Notes
- 本 gem 自 Abyss Portal 專案 `app/lib/lib_init_klass_var.rb` v3（2024-08-05）抽出
- 設計為 Rails 專案使用；peer gem 亦僅支援 github tag 安裝，不發布至 rubygems.org
- 完成「初始化三兄弟」收尾（搭配 `lib_init_arg_type` + `lib_init_opt_hash`）
