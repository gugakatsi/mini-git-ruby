# frozen_string_literal: true
class Blob
  attr_accessor :root, :git_file_utils

  def initialize(root)
    self.root = root
  end

  def gen_sha_and_write_to_file(type, content)
    sha = self.root.sha_utils.generate_sha_for(content, type)
    write_to_file(sha)
    sha[:sha]
  end

  def write_to_file(sha)
    # create file
    dir = ".git/objects/#{sha[:sha_prefix]}"
    path_to_write = ".git/objects/#{sha[:sha_prefix]}/#{sha[:sha_gen_filename]}"

    # write
    self.root.git_file_utils.compress_and_write(dir, path_to_write, sha[:sha_gen_source])
  end

  def read_from_file(sha)
    path = ".git/objects/#{sha[:sha_prefix]}/#{sha[:sha_gen_filename]}"
    self.root.git_file_utils.read_and_uncompress(path)
  end
end
