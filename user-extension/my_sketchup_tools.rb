require 'sketchup'
require 'extensions'

module MySketchUpTools
  unless file_loaded?(__FILE__)
    extension = SketchupExtension.new('My SketchUp Tools', 'my_sketchup_tools/main')
    extension.description = 'A starter for your own SketchUp toolset.'
    extension.version = '0.1.0'
    Sketchup.register_extension(extension, true)
    file_loaded(__FILE__)
  end
end
