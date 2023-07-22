# frozen_string_literal: true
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
    tree = get_tree_content(dir)
    self.root.blob.create_blob_object(tree[:sha_meta], "#{tree[:sha_meta][:header]}#{tree[:sha_meta][:content]}")
    puts "#{tree[:sha_meta][:sha]}"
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

    entries = ""
    content_size = 0

    Dir.glob('*', base: dir).each do |path|
      file_path = File.join(dir, path)
      is_dir = File.directory?(file_path)

      gom = is_dir ?
              self.get_tree_content(file_path)
              :
              self.root.git_meta_utils.get_file_meta(file_path)
      entry_str = "#{gom[:mode]} #{gom[:name]}\0 #{[gom[:sha_meta][:sha]].pack('H*')}"

      content_size += gom[:sha_meta][:sha_gen_source].length

      entries << entry_str
    end


    # TODO write tree obj to file
    # generate sha
    tree_sha_meta = get_sha_from(entries, "tree")

    {
      content_size: content_size,
      mode: sprintf("%02d%04o", File.directory?(dir) ? 4 : 10, File.stat(dir).mode & 07777),
      type: "tree",
      name: File.basename(dir),
      sha_meta: tree_sha_meta
    }
  end
end
