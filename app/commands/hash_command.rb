# frozen_string_literal: true
class HashCommand
  attr_accessor :root, :git_file_utils

  def initialize(root)
    self.root = root
    self.git_file_utils = root.git_file_utils
  end

  def hash(command, argv)
    content = ""
    sha = ""

    if is_command_option(argv[1])
      content = self.root.git_file_utils.read_raw(argv[2])
    else
      content = self.root.git_file_utils.read_raw(argv[1])
    end

    sha = self.root.sha_utils.generate_sha_for(content, 'blob');
    print sha[:sha]

    # handle writing
    if is_command_option(argv[1])
      if argv[1] == "-w"
        self.root.blob.write_to_file(sha)
      end
    end
  end
end