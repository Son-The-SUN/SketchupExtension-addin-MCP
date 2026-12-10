# sketchup_extension_mcp/sketchup_extension_mcp/helpers/units.rb
module SketchUpExtensionMCP
  module Helpers
    module Units
      MM = 25.4

      def self.mm_to_inch(v)
        v / MM
      end

      def self.inch_to_mm(v)
        v * MM
      end
    end
  end
end
