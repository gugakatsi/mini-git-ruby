# frozen_string_literal: true
class CommitTreeCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def commit_tree(command, argv)
    tree_sha = argv[1]
    commit_sha = argv[3]
    commit_message = argv[5]

    self.root.commit.write_commit(
      {
        "tree_sha": tree_sha,
        "commit_sha": commit_sha,
        "commit_message": commit_message
      }
    )
  end
end
