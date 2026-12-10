# test/test_system.rb — get_version handler unit + dispatch routing test.

require "minitest/autorun"
require "json"

require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/core/errors"
require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/core/compat"
require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/core/logger"
require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/handlers/dispatch"
require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/handlers/system"

class TestSystem < Minitest::Test
  def test_get_version_returns_compat_metadata
    result = SketchUpExtensionMCP::Handlers::System.get_version(nil)
    assert_kind_of Hash, result
    assert_equal SketchUpExtensionMCP::Core::Compat::SERVER_VERSION,    result[:ruby_version]
    assert_equal SketchUpExtensionMCP::Core::Compat::MIN_PYTHON,      result[:min_compatible_python]
    assert_equal %i[min_compatible_python ruby_version], result.keys.sort,
      "no upper bound: get_version must not advertise max_compatible_python"
  end

  def test_get_version_ignores_params
    result = SketchUpExtensionMCP::Handlers::System.get_version({ "foo" => "bar" })
    assert_equal SketchUpExtensionMCP::Core::Compat::SERVER_VERSION, result[:ruby_version]
  end

  def test_dispatch_routes_get_version_to_system
    req = {
      "jsonrpc" => "2.0",
      "method"  => "tools/call",
      "params"  => { "name" => "get_version", "arguments" => {} },
      "id"      => 7,
      "client_version" => SketchUpExtensionMCP::Core::Compat::MIN_PYTHON,
    }
    resp = SketchUpExtensionMCP::Handlers::Dispatch.handle(req)
    refute_nil resp["result"]
    text = resp["result"]["content"][0]["text"]
    payload = JSON.parse(text)
    assert_equal SketchUpExtensionMCP::Core::Compat::SERVER_VERSION, payload["ruby_version"]
  end
end
