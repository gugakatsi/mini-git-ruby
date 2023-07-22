# frozen_string_literal: true

# Provide shapes for building most basic git meta data
class GitMetaUtils
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def get_file_meta(file_path)
    is_dir = File.directory?(file_path)

    {
      mode: sprintf("%02d%04o", is_dir ? 4 : 10, File.stat(file_path).mode & 07777),
      type: is_dir ? "tree" : "blob",
      sha_meta: self.root.sha_utils.generate_sha_for(
        self.root.git_file_utils.read_raw(file_path)
      ), # FIXME
      name: File.basename(file_path) # FIXME
    }
  end

  def gen_file_meta_from_sha(sha_file_prefix, sha_filename)
    object_path = ".git/objects/#{sha_file_prefix}/#{sha_filename}"

    {
      file_path: object_path
    }
  end
end
