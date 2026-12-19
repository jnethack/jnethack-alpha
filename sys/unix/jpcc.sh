#!/usr/bin/env bash
# JNetHack: compile with an EUC-JP execution charset using a compiler that
# only supports UTF-8 for -fexec-charset (clang).
#
# usage: jpcc.sh CC [compiler arguments...]
#
# A compile of a single C source (-c foo.c) is preprocessed first, the
# preprocessed text is converted from UTF-8 to EUC-JP-MS with iconv, and
# that is compiled.  Since headers are expanded by the preprocessor, string
# literals in them are converted too.  Anything else (linking, assembling,
# ...) is passed to CC as is.

cc=$1
shift
orig=("$@")

src=
out=
compile=
pp=()
co=()
while [ $# -gt 0 ]; do
    case $1 in
    -c)
        compile=1
        co+=("$1")
        ;;
    -o)
        out=$2
        shift
        ;;
    -o*)
        out=${1#-o}
        ;;
    *.c)
        if [ -n "$src" ]; then
            exec $cc "${orig[@]}"
        fi
        src=$1
        ;;
    *)
        pp+=("$1")
        co+=("$1")
        ;;
    esac
    shift
done

if [ -z "$compile" ] || [ -z "$src" ]; then
    exec $cc "${orig[@]}"
fi
[ -n "$out" ] || out=$(basename "$src" .c).o

tmp=$(mktemp -d "${TMPDIR:-/tmp}/jpcc.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT

$cc "${pp[@]}" -E -o "$tmp/utf8.i" "$src" || exit 1
iconv -f UTF-8 -t EUC-JP-MS "$tmp/utf8.i" > "$tmp/euc.i" || {
    echo "jpcc.sh: $src: cannot convert to EUC-JP-MS" >&2
    exit 1
}
$cc "${co[@]}" -Wno-invalid-source-encoding -o "$out" -x cpp-output "$tmp/euc.i"
