# frozen_string_literal: true

class InitCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def init_repository(argv)
    Dir.mkdir(".git")
    Dir.mkdir(".git/objects")
    Dir.mkdir(".git/refs")
    self.root.git_file_utils.write_raw(nil, '.git/HEAD', "ref: refs/heads/master\n")
    puts "Initialized git directory"
  end
end