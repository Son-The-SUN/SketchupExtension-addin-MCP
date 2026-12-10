require 'sketchup'
require 'extensions'

module SketchUpExtensionMCP
  unless file_loaded?(__FILE__)
    ext = SketchupExtension.new('SketchUp Extension MCP', 'sketchup_extension_mcp/main')
    ext.description = 'Model Context Protocol server for SketchUp'
    ext.version     = '0.3.1'
    ext.copyright   = '2026'
    ext.creator     = 'Alexander Zinin'

    Sketchup.register_extension(ext, true)

    file_loaded(__FILE__)
  end
end
