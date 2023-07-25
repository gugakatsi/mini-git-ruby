require 'zlib'
require 'digest/sha1'
require 'fileutils'
require 'time'

require_relative './application/git_app_process.rb'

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
# here want init !!!

# cat-file 
# here was cat !!!!

# hash-object
# here was hash object

# tree ls
#

def tree_ls_names(argv)

end

# Tree stuff
def write_tree(path)

end

def write_tree_object(dir)

end

def git_tree_meta_from_file(file_path)
  # Get file's mode
  # Get file's type
  # Get sha
  # Get clean filename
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
end

# sha TODO rename
def get_sha_from(content, type = "blob")
end

# blob
def create_blob_object(sha, content)

end

# i/o helpers
def content_from_file(path)
end

def read_from_compressed_object(path)
end

def write_as_compressed_object(dir, path, content)
end

# command helpers
def is_command(arg)
end

def is_command_option(arg)
  return arg.start_with?("-")
end

app_process = GitAppProcess.new

# Uncomment this block to pass the first stage
#
command = ARGV[0]
case command
when "init"
  # init(ARGV)
  app_process.init_command.init_repository(ARGV)
when "clone"
  app_process.clone_command.clone('', ARGV)
when "cat-file"
  # cat(command, ARGV)
  app_process.cat_command.cat('', ARGV)
when "hash-object"
  # hash_object(command, ARGV)
  app_process.hash_command.hash('', ARGV)
when "ls-tree"
  # tree_list(command, ARGV)
  app_process.list_command.tree_list('', ARGV)
when "write-tree"
  # write_tree(".")
  app_process.write_command.write_tree('', ARGV)
when "commit-tree"
  app_process.commit_tree_command.commit_tree('', ARGV)
else
  raise RuntimeError.new("Unknown command #{ARGV}")
end
