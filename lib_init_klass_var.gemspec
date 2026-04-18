# frozen_string_literal: true

require_relative "lib/lib_init_klass_var/version"

Gem::Specification.new do |spec|
  spec.name = "lib_init_klass_var"
  spec.version = LibInitKlassVar::VERSION
  spec.authors = ["Ohm Kao"]
  spec.email = ["ohm.kao@gmail.com"]

  spec.summary = "將 class 名稱切片轉為 @kla_xxx 實例變數的初始化 mixin"
  spec.description = <<~DESC
    LibInitKlassVar 於 initialize 階段將 class 名稱拆解後按 INIT_KLAS
    對應表寫入 @kla_xxx 實例變數。支援以 Integer 取單一切片、Proc 自訂轉換、
    Array 範圍 join 為 Symbol。是「初始化三兄弟」的第三支，與
    LibInitArgType / LibInitOptHash 共享 init_initialize 管線。
  DESC
  spec.homepage = "https://github.com/ohmkao/lib_init_klass_var"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir[
    "lib/**/*",
    "README.md",
    "LICENSE",
    "CHANGELOG.md"
  ]
  spec.require_paths = ["lib"]

  # Runtime 依賴
  spec.add_dependency "activesupport", ">= 6.0"

  # Peer dependencies：lib_tool_var、lib_tool_klass、lib_safe_const 需由使用者在
  # Gemfile 直接加上（github tag 來源的 gem 無法在 gemspec 中聲明依賴，詳見 README）

  spec.add_development_dependency "rspec", "~> 3.13"
end
