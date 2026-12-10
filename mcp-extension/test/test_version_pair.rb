# test/test_version_pair.rb
# T-21: у релиза плагина три Ruby-литерала версии, правящихся вручную, —
# package.rb VERSION, ext.version в загрузчике sketchup_extension_mcp.rb и
# Core::Compat::SERVER_VERSION (docs/release.md §1). Разъезд любой пары даёт
# .rbz с противоречивой самоидентификацией, и все три замкнуты на тестовом
# прогоне: здесь сверяются package.rb VERSION и SERVER_VERSION; загрузчик —
# транзитивно, через post-build-проверку внутри package.rb, которую запускает
# тест сборки. Python-сторона закрыта зеркальным
# tests/test_compat.py::test_python_version_matches_installed_metadata.
require "minitest/autorun"

require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/core/errors"
require_relative "../sketchup_extension_mcp/sketchup_extension_mcp/core/compat"

class TestVersionPair < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def server_version
    SketchUpExtensionMCP::Core::Compat::SERVER_VERSION
  end

  def test_package_rb_version_matches_server_version
    src = File.read(File.join(ROOT, "sketchup_extension_mcp", "package.rb"))
    m = src.match(/^VERSION = '([^']+)'/)
    refute_nil m, "package.rb: строка VERSION = '...' не найдена"
    assert_equal server_version, m[1],
      "package.rb VERSION (#{m[1]}) != Compat::SERVER_VERSION (#{server_version})"
  end
end
