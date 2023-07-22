# frozen_string_literal: true
class CatCommand
  attr_accessor :root

  def initialize(root)
    self.root = root
  end

  def cat(command, argv)
    if is_command_option argv[1]
      supported_option = false

      if argv[1] == "-p"
        supported_option = true
        cat_read(argv)
      elsif argv[1] == "-t"
        supported_option = true
        cat_type(argv)
      end

      if supported_option
        return
      end

      puts "unsupported option, going to default cat"
    end

    cat_default(argv)
  end

  def cat_default(argv)
    puts "executing default cat"
  end

  def cat_read(argv)
    blob_sha = argv[2]

    sha_dir, sha_filename = self.root.sha_utils.split_sha(blob_sha)
    blob_meta = self.root.git_meta_utils.gen_file_meta_from_sha(
      sha_dir,
      sha_filename
    )

    uncompressed_blob_data = self.root.git_file_utils.read_and_uncompress(blob_meta[:file_path])

    _header, _, trailer = uncompressed_blob_data.partition("\0")
    output = trailer.chomp
    print output
  end

  def cat_type(argv)
    puts "executing cat-type"
  end
end
