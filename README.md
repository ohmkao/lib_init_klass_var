# lib_init_klass_var

> 將 class 名稱拆解後寫入 `@kla_xxx` 實例變數的 Ruby 初始化 mixin。
> Ruby initialization mixin that splits the class name and writes pieces into `@kla_xxx` instance variables.

[中文](#中文) | [English](#english)

---

## 中文

`LibInitKlassVar` 於 `initialize` 階段讀取 class 完整名稱，依 `INIT_KLAS` 對應表切片後寫入 `@kla_xxx` 實例變數。常見於需要「從 class 名稱推斷 provider / action / 層級」的 Service 類別。

「初始化三兄弟」之第三支，與 `LibInitArgType` / `LibInitOptHash` 共享 `init_initialize` 管線，可同時 include。

### 安裝

本 gem 與其三支 peer dependency 皆以 GitHub tag 安裝。在 `Gemfile` 加入：

```ruby
gem "lib_tool_var",        github: "ohmkao/lib_tool_var",        tag: "v1.0.0"
gem "lib_tool_klass",      github: "ohmkao/lib_tool_klass",      tag: "v1.0.0"
gem "lib_safe_const",      github: "ohmkao/lib_safe_const",      tag: "v1.0.0"
gem "lib_init_klass_var",  github: "ohmkao/lib_init_klass_var",  tag: "v1.0.0"
```

然後：

```bash
bundle install
```

**需要 ActiveSupport `>= 6.0`**（使用 `extract_options!` / `try` / `blank?`）。Rails 專案自動具備。

### 使用

```ruby
module ProviderV2
  module MgLiveGrand
    class DoSomethingElse
      include LibSafeConst
      include LibToolVar
      include LibToolKlass

      INIT_KLAS = {
        self: 0,
        provider: 1,
        action: -1,
        provider_action: [1, -1],
      }.freeze

      include LibInitKlassVar
    end
  end
end

svc = ProviderV2::MgLiveGrand::DoSomethingElse.new

svc.instance_variable_get(:@kla_self)             # => "ProviderV2::MgLiveGrand::DoSomethingElse"
svc.instance_variable_get(:@kla_provider)         # => :mg_live_grand
svc.instance_variable_get(:@kla_action)           # => :do_something_else
svc.instance_variable_get(:@kla_provider_action)  # => :mg_live_grand_do_something_else
```

### INIT_KLAS 對應規則

`class name` 經 `parser_klass_name(use_split: %r{/})` 拆成陣列，並在前面加上完整類名字串（`self.class.name`）後，作為切片來源：

```text
["ProviderV2::MgLiveGrand::DoSomethingElse",  # 索引 0（self）
  :provider_v2,                                # 索引 1
  :mg_live_grand,                              # 索引 2
  :do_something_else]                          # 索引 -1
```

`INIT_KLAS` 的 value 決定取法：

| Value 型別 | 行為 | 範例 |
|---|---|---|
| `Integer` | 取單一索引切片 | `self: 0` → 全名字串；`action: -1` → 最後一段 Symbol |
| `Proc` | `proc.call(var_klass_name_arr)` | `custom: proc { \|arr\| arr.last.to_s.upcase }` |
| `Array`（`[start, end]`） | 範圍切片 `join("_").to_sym` | `provider_action: [1, -1]` → `:mg_live_grand_do_something_else` |

### 自訂前綴

覆寫 `CFG_VAR_PREFIX_KLA` 改變實例變數前綴：

```ruby
class MyService
  # ... peer includes
  CFG_VAR_PREFIX_KLA = "ns"
  INIT_KLAS = { self: 0 }.freeze
  include LibInitKlassVar
end

# 產生 @ns_self 而非 @kla_self
```

### 與 LibInitArgType / LibInitOptHash 組合使用

三者共用 `init_initialize` 管線，可同時 include：

```ruby
class MyService
  include LibSafeConst
  include LibToolVar
  include LibToolKlass

  INIT_ARGS = { string: :name }.freeze
  INIT_OPTS = { verbose: false }.freeze
  INIT_KLAS = { self: 0, action: -1 }.freeze

  include LibInitArgType
  include LibInitOptHash
  include LibInitKlassVar
end

svc = MyService.new("alice", verbose: true)
# @arg_name = "alice"
# @opt_verbose = true
# @kla_self = "MyService"、@kla_action = :my_service
```

### 開發

```bash
bundle install
bundle exec rspec
```

### 授權

[MIT License](LICENSE)

### 相關

本 gem 自 [Abyss Portal](https://github.com/ohmkao/abyss_portal) 專案的 `app/lib/` 系列通用模組抽出。初始化三兄弟：
- [`lib_init_arg_type`](https://github.com/ohmkao/lib_init_arg_type)
- [`lib_init_opt_hash`](https://github.com/ohmkao/lib_init_opt_hash)
- `lib_init_klass_var`（本 gem）

---

## English

`LibInitKlassVar` reads the full class name during `initialize` and splits it according to `INIT_KLAS`, writing each slice to an `@kla_xxx` instance variable. Common in service classes that derive provider / action / namespace pieces from the class name.

Third member of the "initialization trio" — shares the `init_initialize` pipeline with `LibInitArgType` / `LibInitOptHash` and can be included together.

### Installation

Install the gem and its three peer dependencies via GitHub tag. Add to `Gemfile`:

```ruby
gem "lib_tool_var",        github: "ohmkao/lib_tool_var",        tag: "v1.0.0"
gem "lib_tool_klass",      github: "ohmkao/lib_tool_klass",      tag: "v1.0.0"
gem "lib_safe_const",      github: "ohmkao/lib_safe_const",      tag: "v1.0.0"
gem "lib_init_klass_var",  github: "ohmkao/lib_init_klass_var",  tag: "v1.0.0"
```

```bash
bundle install
```

**Requires ActiveSupport `>= 6.0`** (uses `extract_options!` / `try` / `blank?`). Rails projects have it by default.

### Usage

```ruby
module ProviderV2
  module MgLiveGrand
    class DoSomethingElse
      include LibSafeConst
      include LibToolVar
      include LibToolKlass

      INIT_KLAS = {
        self: 0,
        provider: 1,
        action: -1,
        provider_action: [1, -1],
      }.freeze

      include LibInitKlassVar
    end
  end
end

svc = ProviderV2::MgLiveGrand::DoSomethingElse.new

svc.instance_variable_get(:@kla_self)             # => "ProviderV2::MgLiveGrand::DoSomethingElse"
svc.instance_variable_get(:@kla_provider)         # => :mg_live_grand
svc.instance_variable_get(:@kla_action)           # => :do_something_else
svc.instance_variable_get(:@kla_provider_action)  # => :mg_live_grand_do_something_else
```

### INIT_KLAS Dispatch Rules

The class name is processed by `parser_klass_name(use_split: %r{/})` into an array, prepended with the full class-name string (`self.class.name`), and then used as the slice source:

```text
["ProviderV2::MgLiveGrand::DoSomethingElse",  # index 0 (self)
  :provider_v2,                                # index 1
  :mg_live_grand,                              # index 2
  :do_something_else]                          # index -1
```

| Value Type | Behavior | Example |
|---|---|---|
| `Integer` | Take a single slice | `self: 0` → full name string; `action: -1` → last Symbol |
| `Proc` | `proc.call(var_klass_name_arr)` | `custom: proc { \|arr\| arr.last.to_s.upcase }` |
| `Array` (`[start, end]`) | Range slice joined with `_`, coerced to Symbol | `provider_action: [1, -1]` → `:mg_live_grand_do_something_else` |

### Custom Prefix

Override `CFG_VAR_PREFIX_KLA`:

```ruby
class MyService
  # ... peer includes
  CFG_VAR_PREFIX_KLA = "ns"
  INIT_KLAS = { self: 0 }.freeze
  include LibInitKlassVar
end

# Produces @ns_self instead of @kla_self
```

### Combined With `LibInitArgType` / `LibInitOptHash`

All three share the `init_initialize` pipeline and may be included together:

```ruby
class MyService
  include LibSafeConst
  include LibToolVar
  include LibToolKlass

  INIT_ARGS = { string: :name }.freeze
  INIT_OPTS = { verbose: false }.freeze
  INIT_KLAS = { self: 0, action: -1 }.freeze

  include LibInitArgType
  include LibInitOptHash
  include LibInitKlassVar
end

svc = MyService.new("alice", verbose: true)
# @arg_name = "alice"
# @opt_verbose = true
# @kla_self = "MyService"; @kla_action = :my_service
```

### Development

```bash
bundle install
bundle exec rspec
```

### License

[MIT License](LICENSE)

### Origin

Extracted from the shared utility modules under `app/lib/` in the [Abyss Portal](https://github.com/ohmkao/abyss_portal) project. The initialization trio:
- [`lib_init_arg_type`](https://github.com/ohmkao/lib_init_arg_type)
- [`lib_init_opt_hash`](https://github.com/ohmkao/lib_init_opt_hash)
- `lib_init_klass_var` (this gem)
