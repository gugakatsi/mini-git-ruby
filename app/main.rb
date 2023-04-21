require 'zlib'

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

# i/o helpers
def read_from_compressed_object()
end

def write_as_compressed_object()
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
else
  raise RuntimeError.new("Unknown command #{ARGV}")
end
