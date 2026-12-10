require 'sketchup'

module MySketchUpTools
  def self.selection_summary
    Sketchup.active_model.selection.each_with_object(Hash.new(0)) do |entity, counts|
      counts[entity.typename] += 1
    end
  end

  unless file_loaded?(__FILE__)
    UI.menu('Extensions').add_submenu('My SketchUp Tools').add_item('Selection Summary') do
      counts = selection_summary
      summary = counts.sort.map { |type, count| "#{type}: #{count}" }.join("\n")
      UI.messagebox(counts.empty? ? 'Select entities to see a summary.' : summary)
    end
    file_loaded(__FILE__)
  end
end
