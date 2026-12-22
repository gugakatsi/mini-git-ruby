
# Mini Git — Ruby

A minimal implementation of Git in Ruby, exploring the internal mechanics of version control systems, content-addressable storage, and Git's object model.

## Features

- Repository initialization and `.git` directory management
- SHA-1 object hashing
- Zlib compression and decompression
- Content-addressable object storage
- Blob creation and inspection
- Recursive directory traversal and tree serialization
- Basic commit object creation
- Command-line interface

## Supported Commands

| Command | Description |
| --- | --- |
| `init` | Initialize a Git repository |
| `hash-object` | Calculate a blob's SHA-1 hash |
| `hash-object -w` | Hash and store a blob |
| `cat-file -p` | Read stored object contents |
| `ls-tree --name-only` | List tree entry names |
| `write-tree` | Recursively construct tree objects |
| `commit-tree` | Create a basic commit object |

## Architecture

```text
app/
├── main.rb
├── application/
│   └── git_app_process.rb
├── commands/
├── gitobjects/
│   ├── blob.rb
│   ├── tree.rb
│   └── commit.rb
└── gitfileutils/
    ├── git_file_utils.rb
    ├── git_meta_utils.rb
    └── sha_utils.rb
```

The implementation separates command handling, object representation, hashing, compression, and filesystem operations.

## Object Storage

Git objects are constructed by combining an object header with its contents:

```text
<object-type> <content-size>\0<content>
```

The resulting data is hashed using SHA-1, compressed using Zlib, and stored under:

```text
.git/objects/<hash-prefix>/<remaining-hash>
```

Tree objects reference blobs and other trees, while commit objects reference a tree and a parent commit.

## Getting Started

Requires Ruby and its standard libraries.

```sh
git clone https://github.com/gugakatsi/mini-git-ruby.git

MYGIT="$(pwd)/mini-git-ruby/your_git.sh"

mkdir -p /tmp/mini-git-demo
cd /tmp/mini-git-demo

"$MYGIT" init

echo "Hello, Git!" > example.txt

"$MYGIT" hash-object -w example.txt
"$MYGIT" write-tree
```

Use a separate temporary directory when experimenting to avoid modifying an existing Git repository.

## Project Status

This is an educational implementation focused on Git's storage model and plumbing commands.

It is not intended to replace Git. Object parsing, file mode handling, and commit creation have limitations. Remote cloning, packfile decoding, staging, and branch management are not fully implemented.

## Acknowledgments

Originally developed as part of the [Build Your Own Git](https://codecrafters.io/challenges/git) challenge by CodeCrafters.
