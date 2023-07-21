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

COMMAND_OPTIONS = {}

OBJECT_TYPES = [
  'Tree',
  'Blob',
  'Commit'
]

OBJECT_MODES = {}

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
    content_from_file = File.read(file_path)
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

# Tree stuff
def write_tree(path)
  tree = write_tree_object(path)
  create_blob_object(tree[:sha_meta], "#{tree[:sha_meta][:header]}#{tree[:sha_meta][:content]}")
  puts "#{tree[:sha_meta][:sha]}"
end

def write_tree_object(dir)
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
  content_size = 0;

  Dir.glob('*', base: dir).each do |path|
    file_path = File.join(dir, path)
    isDir = File.directory?(file_path)

    gom = isDir ? write_tree_object(file_path) : git_tree_meta_from_file(file_path)
    entry_str = "#{gom[:mode]} #{gom[:name]}\0 #{[gom[:sha_meta][:sha]].pack('H*')}"
  
    content_size += gom[:sha_meta][:content].length

    entries << entry_str
  end


  # TODO write tree obj to file 
  # generate sha
  tree_sha_meta = get_sha_from(entries, "tree");
  
  return {
    content_size: content_size,
    mode: sprintf("%02d%04o", File.directory?(dir) ? 4 : 10, File.stat(dir).mode & 07777),
    type: "tree",
    name: File.basename(dir),
    sha_meta: tree_sha_meta
  }
end

def git_tree_meta_from_file(file_path)
  # Get file's mode
  # Get file's type
  # Get sha
  # Get clean filename
  is_dir = File.directory?(file_path)

  return {
    mode: sprintf("%02d%04o", is_dir ? 4 : 10, File.stat(file_path).mode & 07777),
    type: is_dir ? "tree" : "blob",
    sha_meta: get_sha_from(content_from_file(file_path)),
    name: File.basename(file_path)
  }
end

def blob_write_as_file(gom)
  # generate sha from content
  # save 
  create_blob_object(gom[:sha_meta], gom[:sha_meta][:content])
end

def tree_write_as_file(gom)
  # generate sha 
  # save
  create_blob_object(gom[:sha_meta], gom[:sha_meta][:content])
end

# end of tree stuff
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
def get_sha_from(content, type = "blob")
  header = "#{type} #{content.bytesize}\x00"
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
    content: content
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
when "write-tree"
  write_tree(".")
else
  raise RuntimeError.new("Unknown command #{ARGV}")
end
