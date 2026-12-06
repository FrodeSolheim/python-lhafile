# LHA archive support for Python

The `lhafile` package is a python extension that handles .lha archives, with
an interfile similar to the zipfile module found in the standard library.

## Notice about the origin of this project

This project is an updated version of the project found at
http://trac.neotitans.net/wiki/lhafile - the original project is no longer
maintained.

Changes include:

- Support for Python 3.x.
- Support file notes (as found in Amiga .lha files).
- The attribute byte, the OS ID and Amiga protection bits (`LhaInfo.attribute`,
  `os_id` and `amiga_protection`; `amiga_protection()` for level 0 headers, which
  have no OS ID).
- `LhaInfo.is_dir()`, as in zipfile.
- Member names separate directories with `/` on every platform, as in zipfile
  (Windows too), also in archives from MS-DOS and Windows, which use `\`. In
  names from Amiga, UNIX and Mac OS archives, a `\` stays.
- Support for archives with ISO-8859-1 filenames.
- Fixed a bug causing crashes in lzhlib.
