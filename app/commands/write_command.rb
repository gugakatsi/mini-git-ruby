# frozen_string_literal: true

class WriteCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def write_tree(command, argv)
    self.root.tree.write(".")
  end
end
