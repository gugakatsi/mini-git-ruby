require 'zlib'
require 'digest/sha1'
require 'fileutils'

# You can use print statements as follows for debugging, they'll be visible when running tests.
# puts "Logs from your program will appear here!"

# command
COMMANDS = [
  'init',
  'cat-file',
  'hash-object'
]
# init 
def init(argv)
  Dir.mkdir(".git")
  Dir.mkdir(".git/objects")
  Dir.mkdir(".git/refs")
  File.write(".git/HEAD", "ref: refs/heads/master\n")
  puts "Initialized git directory"
end
# cat-file 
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
  blob_meta = get_blob_meta(blob_sha)

  compressed_object_blob = File.read(blob_meta[:file_path])
  uncompressed_blob_data = Zlib::Inflate.inflate(compressed_object_blob);

  _header, _, trailer = uncompressed_blob_data.partition("\0")
  output = trailer.chomp()
  print output
end

def cat_type(argv) 
  puts "executing cat-type"
end
# hash-object
def hash_object(command, argv)
  content = ""
  sha = ""

  if is_command_option(argv[1]) 
    content = content_from_file(argv[2])
  else
    content = content_from_file(argv[1])
  end

  sha = get_sha_from(content)
  print sha[:sha]

  if is_command_option(argv[1])
    if argv[1] == "-w"
      create_blob_object(sha, content)
    end
  end
end

# tree ls 
def tree_list(command, argv)
  if is_command_option(argv[1])
    if argv[1] == "--name-only"
      tree_ls_names(argv)
    end
  end
end

def tree_ls_names(argv)
  sha = argv[2]
  dir = ".git/objects/#{sha.slice(0, 2)}"
  file_path = "#{dir}/#{sha.slice(2, sha.size)}"
  
  begin
    content_from_file = File.binread(file_path)
    decompressed_content = Zlib::Inflate.inflate(content_from_file)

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

def escape_non_printable_characters(data)
  data.bytes.map do |byte|
    if byte >= 32 && byte < 127
      byte.chr
    else
      "\\x#{byte.to_s(16).rjust(2, '0')}"
    end
  end.join
end

def tree_ls
end

def tree_format_content
end

# meta helpers
def get_blob_meta(blob_sha)
  blob_folder_prefix = blob_sha.slice(0, 2)
  blob_filename = blob_sha.slice(2, blob_sha.size)
  object_path = ".git/objects/#{blob_folder_prefix}/#{blob_filename}"

  return {
    folder_prefix: blob_folder_prefix,
    filename: blob_filename,
    file_path: object_path
  }
end

# sha TODO rename
def get_sha_from(content)
  header = "blob #{content.bytesize}\x00"
  store = header + content
  sha = Digest::SHA1.hexdigest(store)
  prefix = sha.slice(0, 2)
  filename = sha.slice(2, sha.size)

  return {
    sha: sha,
    filename: filename,
    prefix: prefix,
    header: header,
    store: store,
  }
end

# blob
def create_blob_object(sha, content)
  # create file 
  dir = ".git/objects/#{sha[:prefix]}"
  path_to_write = ".git/objects/#{sha[:prefix]}/#{sha[:filename]}"

  # write 
  write_as_compressed_object(dir, path_to_write, sha[:store])
end

# i/o helpers
def content_from_file(path)
  return File.read(path)
end

def read_from_compressed_object(path)
end

def write_as_compressed_object(dir, path, content)
  compressed_content = Zlib::Deflate.deflate(content)

  # create dir and file
  FileUtils.mkdir_p(dir)
  FileUtils.touch(path)

  # write 
  file = File.open(path, 'w')

  file.write(compressed_content)
  
  file.close()
end

# command helpers
def is_command(arg)
end

def is_command_option(arg)
  return arg.start_with?("-")
end

# Uncomment this block to pass the first stage
#
command = ARGV[0]
case command
when "init"
  init(ARGV)
when "cat-file"
  cat(command, ARGV)
when "hash-object"
  hash_object(command, ARGV)
when "ls-tree"
  tree_list(command, ARGV)
else
  raise RuntimeError.new("Unknown command #{ARGV}")
end
