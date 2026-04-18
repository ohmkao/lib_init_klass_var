# frozen_string_literal: true

require "spec_helper"

# =============================================
# 測試用類別 — LibInitKlassVar
# =============================================
module LibInitKlassVarSpec
  class SimpleService
    include LibSafeConst
    include LibToolVar
    include LibToolKlass

    INIT_KLAS = {
      self: 0,
      module_name: 1,
      action: -1,
    }.freeze

    include LibInitKlassVar
  end

  # 使用 Proc 的 INIT_KLAS
  class ProcKlasService
    include LibSafeConst
    include LibToolVar
    include LibToolKlass

    INIT_KLAS = {
      self: 0,
      custom: proc { |arr| arr.last.to_s.upcase },
    }.freeze

    include LibInitKlassVar
  end

  # 使用 Array range 的 INIT_KLAS
  class RangeKlasService
    include LibSafeConst
    include LibToolVar
    include LibToolKlass

    INIT_KLAS = {
      self: 0,
      range: [1, -1], # 第 1 到最後一個 join
    }.freeze

    include LibInitKlassVar
  end

  # 無 INIT_KLAS
  class NoKlasService
    include LibSafeConst
    include LibToolVar
    include LibToolKlass

    include LibInitKlassVar
  end
end

RSpec.describe LibInitKlassVar do
  # =============================================
  # 基本 Integer 索引取值
  # =============================================
  describe "基本解析（Integer 索引）" do
    it "self=0 取得 class name 全名" do
      svc = LibInitKlassVarSpec::SimpleService.new
      expect(svc.instance_variable_get(:@kla_self)).to be_a(String)
      expect(svc.instance_variable_get(:@kla_self)).not_to be_empty
    end

    it "action=-1 取得最後一段" do
      svc = LibInitKlassVarSpec::SimpleService.new
      expect(svc.instance_variable_get(:@kla_action)).to be_a(Symbol)
    end
  end

  # =============================================
  # Proc 取值
  # =============================================
  describe "Proc 取值" do
    it "使用 Proc 自訂轉換" do
      svc = LibInitKlassVarSpec::ProcKlasService.new
      custom = svc.instance_variable_get(:@kla_custom)
      expect(custom).to be_a(String)
      expect(custom).to eq(custom.upcase) # Proc 做了 upcase
    end
  end

  # =============================================
  # Array range 取值
  # =============================================
  describe "Array range 取值" do
    it "使用 Array [start, end] join 產生 Symbol" do
      svc = LibInitKlassVarSpec::RangeKlasService.new
      range_val = svc.instance_variable_get(:@kla_range)
      expect(range_val).to be_a(Symbol)
    end
  end

  # =============================================
  # 無 INIT_KLAS
  # =============================================
  describe "無 INIT_KLAS" do
    it "不設定任何 @kla_ 變數" do
      svc = LibInitKlassVarSpec::NoKlasService.new
      kla_vars = svc.instance_variables.select { |v| v.to_s.start_with?("@kla_") }
      expect(kla_vars).to be_empty
    end
  end

  # =============================================
  # 常數設定
  # =============================================
  describe "常數設定" do
    it "CFG_VAR_PREFIX_KLA 預設為 kla" do
      expect(LibInitKlassVar::CFG_VAR_PREFIX_KLA).to eq("kla")
    end
  end
end
