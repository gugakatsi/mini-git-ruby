class Tree
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def list(sha)
  end

  def list_names_only(sha)
    sha_prefix, sha_filename = self.root.sha_utils.split_sha(sha)
    file_meta = self.root.git_meta_utils.gen_file_meta_from_sha(sha_prefix, sha_filename)

    begin
      decompressed_content = self.root.git_file_utils.read_and_uncompress(file_meta[:file_path])

      header, contents = decompressed_content.split(/\0/, 2)
      contents = contents.split(/\s/)[1..]
      results = []

      contents.each do |content|
        result = content.split(/\0/).first
        results << result if result.ascii_only?
      end

      puts results.sort
    rescue => e
      puts "Error: #{e.message}"
    end
  end

  def write(dir)
    print get_tree_content(Dir.pwd).split(/\0/).last
  end

  def get_tree_content(dir)
    # Sketch
    # Check all files/folders in dir
    # Save dirs as Tree(s)
    # Save files as Blob(s)

    # Dir -> iterate , tree format: List of -> MODE - OBJ_TYPE - SHA1 - FILENAME  | Tree file: <>
    # File -> blob format: <> | File: <Content directly>

    # Dir - type = tree
    # File - type = blob

    # Modes
    # 040000: Directory
    # 100644: This indicates a regular non-executable file.
    # 100755: This indicates a regular executable file.
    # 120000: This indicates a symbolic link.
    # 160000: This indicates a gitlink, used for submodules.

    # Determining object mode
    # ex: permissions = File.stat(file_path).mode
    # dir ex: 40755 or < if File.directory?(file_path)>

    # Overally
    # 1. Generate Tree header like: tree [content_size]\0
    # 2. Generate/write entries < list of <mode/type/sha/filename> >
    # 3. Append entries to header: tree [content_size]\0 [entries]
    # 4. print
    tree_entries = ""
    dir_children = Dir.children(dir).sort
    dir_children.each do |f|
      next if f.start_with?(".")
      #p f
      path = "#{dir}/#{f}"
      if FileTest.directory?(path)
        binaries = [get_tree_content(path)].pack("H*")
        tree_entries << "40000 #{File.basename(path)}\0#{binaries}"
      elsif FileTest.file?(path)
        binaries = [
          self.root.blob.gen_sha_and_write_to_file("blob", self.root.git_file_utils.read_raw(path))
        ].pack("H*")
        tree_entries << "100644 #{File.basename(path)}\0#{binaries}"
      end
    end
    self.root.blob.gen_sha_and_write_to_file("tree", tree_entries)
  end
end
