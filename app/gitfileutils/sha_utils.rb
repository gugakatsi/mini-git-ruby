# frozen_string_literal: true
class ShaUtils
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def generate_sha_for(content, git_object_type)
    header = "#{git_object_type} #{content.bytesize}\x00"
    sha_gen_source = header + content

    sha = calculate_sha(sha_gen_source)

    sha_prefix, sha_gen_filename = split_sha(sha)

    {
      sha: sha,
      sha_gen_source: sha_gen_source,
      sha_gen_filename: sha_gen_filename,
      sha_prefix: sha_prefix,
      content_header: header,
    }
  end

  def calculate_sha(source)
    Digest::SHA1.hexdigest(source)
  end

  def split_sha(sha)
    [sha.slice(0, 2), sha.slice(2, sha.size)]
  end
end
