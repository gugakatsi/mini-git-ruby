# frozen_string_literal: true
require_relative '../commands/cat_command'
require_relative '../commands/hash_command'
require_relative '../commands/init_command'
require_relative '../commands/list_command'
require_relative '../commands/write_command'
require_relative '../commands/commit-tree-command'
require_relative '../commands/clone_command'

require_relative '../gitfileutils/git_file_utils'
require_relative '../gitfileutils/git_meta_utils'
require_relative '../gitfileutils/sha_utils'

require_relative '../gitobjects/blob'
require_relative '../gitobjects/tree'
require_relative '../gitobjects/commit'

class GitAppProcess
  attr_accessor :cat_command, :hash_command, :init_command, :list_command, :write_command,
                :commit_tree_command, :clone_command,
                :blob, :tree, :commit,
                :git_file_utils, :git_meta_utils, :sha_utils

  def initialize
    init_git_commands
    init_git_objects
    init_git_utils
  end

  def init_git_commands
    self.cat_command = CatCommand.new(self)
    self.hash_command = HashCommand.new(self)
    self.init_command = InitCommand.new(self)
    self.list_command = ListCommand.new(self)
    self.write_command = WriteCommand.new(self)
    self.commit_tree_command = CommitTreeCommand.new(self)
    self.clone_command = CloneCommand.new(self)
  end

  def init_git_objects
    self.blob = Blob.new(self)
    self.tree = Tree.new(self)
    self.commit = Commit.new(self)
  end

  def init_git_utils
    self.git_file_utils = GitFileUtils.new
    self.git_meta_utils = GitMetaUtils.new(self)
    self.sha_utils = ShaUtils.new(self)
  end
end
