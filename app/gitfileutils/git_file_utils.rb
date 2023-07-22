# frozen_string_literal: true
class GitFileUtils
  def compress_and_write(dir, path, content)
    compressed_content = git_compress(content)

    write_raw(dir, path, compressed_content)
  end

  def write_raw(dir, path, content)
    if dir
      FileUtils.mkdir_p(dir)
      FileUtils.touch(path)

      # write
      file = File.open(path, 'w')

      file.write(content)

      file.close
      return
    end

    File.write(path, content)
  end

  def read_and_uncompress(file_path)
    content_from_file = File.read(file_path)
    git_uncompress(content_from_file)
  end

  def read_raw(path)
    File.read(path)
  end

  # Maybe ind module ?
  # consider this main.rb tree_ls_names
  #     header, contents = decompressed_content.split(/\0/, 2)
  #     contents = contents.split(/\s/)[1..]
  def git_compress(content)
    Zlib::Deflate.deflate(content)
  end

  def git_uncompress(content)
    Zlib::Inflate.inflate(content)
  end
end