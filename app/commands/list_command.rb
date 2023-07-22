# frozen_string_literal: true
class ListCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def tree_list(command, argv)
    if is_command_option(argv[1])
      if argv[1] == "--name-only"
        self.root.tree.list_names_only(argv[2])
      end
    end
  end
end