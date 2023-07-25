class Commit
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def write_commit(commit_info)
    time_object = Time.new
    offset_string = time_object.strftime("%z")

    commit_content = ""
    commit_content << "tree #{commit_info[:tree_sha]}\n"
    commit_content << "parent #{commit_info[:commit_sha]}\n"
    commit_content << "author rock away <user@gmail.com> #{time_object.to_i} #{offset_string}\n"
    commit_content << "committer rock away <user@gmail.com> #{time_object.to_i} #{offset_string}\n"
    commit_content << "\n"
    commit_content << "#{commit_info[:commit_message]}\n"

    sha = self.root.blob.gen_sha_and_write_to_file("commit", commit_content)
    puts "#{sha}"
  end
end