# frozen_string_literal: true

require "active_support/core_ext/array/extract_options"
require "active_support/core_ext/object/blank"
require "active_support/core_ext/object/try"

# Peer dependencies: see README "Installation"
begin
  require "lib_tool_var"
  require "lib_tool_klass"
  require "lib_safe_const"
rescue LoadError
  raise LoadError,
        "lib_init_klass_var requires lib_tool_var, lib_tool_klass, and lib_safe_const. " \
          "See README Installation section for required Gemfile entries."
end

require_relative "lib_init_klass_var/version"

# ===-===-===-------------------------------------===-===-===
# ===-=== Summary & Description ===-===
# Name:
#   LibInitKlassVar
# Description:
#   把自己物件的名字轉換為參數用
#
# ===-=== Setup & Use ===-===
# Require File:
#   'lib_tool_klass'
# Setup:
#   include LibInitKlassVar
#   INIT_KLAS = {}
# Use:
#
# ===-=== Example ===-===
# INIT_KLAS = {
#   self: 0,
#   provider: proc { |arr| arr[2] },
#   action: -1,
#   provider_action: [2, 3],
#   array: (1..3),
# }.freeze
#
# Example:
#   -->
#     class ProviderV2::MgLiveGrand::DoSomethingElse; end
#     ==>
#       "ProviderV2::MgLiveGrand::DoSomethingElse"
#       key: 為 args 的 name [:provider_v2, :mg_live_grand, :do_something_else]
#       加上 self class name
#       ["ProviderV2::MgLiveGrand::DoSomethingElse", :provider_v2, :mg_live_grand, :do_something_else]
#
#   <--
#     @kla_self = "ProviderV2::MgLiveGrand::DoSomethingElse"
#     @kla_provider = :mg_live_grand
#     @kla_action = :do_something_else
#     @kla_provider_action = :mg_live_grand_do_something_else
#     @kla_array = [:provider_v2, :mg_live_grand, :do_something_else]
#     ==>
#       value: 自己物件名字的第幾個位置
#
# ===-===-===-------------------------------------===-===-===
module LibInitKlassVar
  def self.included(base)
    base.include(LibToolVar)
    base.include(LibToolKlass)
    alias_method :initialize, :init_initialize
    alias_method :init_klas, :klass_var
  end

  # === Usually do not need to change the settings ==
  #   ==>Converted to @kla_???
  CFG_VAR_PREFIX_KLA = "kla".freeze

  # === need setup ==
  # INIT_KLAS = {}

  def init_initialize(*args)
    # 合併 INIT_OPTS 轉換成 instance_variable + prefix
    try(:init_opts, args.extract_options!) if safe_const(:ARGS_FIRST).nil?
    # init_args(args)
    try(:init_args, args)
    # init_klas
    try(:init_klas)
    # try call method init_after
    try(:init_after)
    # meth_arg_prefix
  end

  def klass_var
    kla = safe_const(:INIT_KLAS)
    return if kla.blank?

    var_klass_name_arr = [self.class.name] + parser_klass_name(use_split: /\//)
    var_klass_name_hah = kla.each_with_object({}).each do |(key, val), hah|
      hah[key] =
        case val.class.name
        when "Proc"
          val.call(var_klass_name_arr)
        when "Array"
          var_klass_name_arr[val[0]..val[1]].join("_").to_sym
        else
          var_klass_name_arr[val]
        end
    end
    build_variable_set(var_klass_name_hah, prefix: self.class::CFG_VAR_PREFIX_KLA)
  end
end
