# frozen_string_literal: true
class CloneCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def clone(command, argv)
    url = argv[1]
    dir = argv[2]

    puts "clone #{url} into #{dir}"
  end
end