#!/usr/bin/env bash
# JNetHack: compile with an EUC-JP execution charset using a compiler that
# only supports UTF-8 for -fexec-charset (clang).
#
# usage: jpcc.sh CC [compiler arguments...]
#
# A compile of a C source (-c ... foo.c, with the source as the last
# argument, as the Makefiles call it) first has its #include directives
# expanded (-frewrite-includes), the result is converted from UTF-8 to
# EUC-JP-MS with iconv, and that is compiled.  Since the headers are
# expanded, string literals in them are converted too.  Anything else
# (linking, assembling, ...) is passed to CC as is.

cc=$1
shift
orig=("$@")

# The source is the last argument; the others are options and their values,
# so that a value such as "-isysroot sdk.c" is never taken for the source.
case ${!#} in
[!-]*.c)
    src=${!#}
    set -- "${@:1:$#-1}"
    ;;
*)
    exec $cc "${orig[@]}"
    ;;
esac

out=
compile=
deps=
depfile=
deptarget=
pp=()   # arguments for the preprocessing step
co=()   # arguments for the compiling step
while [ $# -gt 0 ]; do
    case $1 in
    -c)
        compile=1
        ;;
    -o)
        out=$2
        shift
        ;;
    -o*)
        out=${1#-o}
        ;;
    # dependency generation is done while preprocessing
    -MF)
        depfile=$2
        shift
        ;;
    -MT|-MQ)
        deptarget=1
        pp+=("$1" "$2")
        shift
        ;;
    -MD|-MMD)
        deps=1
        pp+=("$1")
        ;;
    -M|-MM)
        # only dependencies are output, no object to compile
        exec $cc "${orig[@]}"
        ;;
    -MF?*)
        depfile=${1#-MF}
        ;;
    -MT?*|-MQ?*)
        deptarget=1
        pp+=("$1")
        ;;
    -MG|-MP)
        pp+=("$1")
        ;;
    # options with a separate value
    -I|-D|-U|-include|-imacros|-isystem|-idirafter|-iquote|-isysroot|-target|-arch|-x|-Xclang|-Xpreprocessor)
        pp+=("$1" "$2")
        co+=("$1" "$2")
        shift
        ;;
    *)
        pp+=("$1")
        co+=("$1")
        ;;
    esac
    shift
done

if [ -z "$compile" ]; then
    exec $cc "${orig[@]}"
fi
[ -n "$out" ] || out=$(basename "$src" .c).o
if [ -n "$deps" ]; then
    # name the dependency file and its target after the real object
    pp+=(-MF "${depfile:-${out%.o}.d}")
    [ -n "$deptarget" ] || pp+=(-MQ "$out")
elif [ -n "$depfile" ]; then
    pp+=(-MF "$depfile")
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/jpcc.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT

# expand only the #include directives, so that the strings in the headers
# are converted too while macros are kept for the diagnostics of the compiler
$cc "${pp[@]}" -E -frewrite-includes -o "$tmp/utf8.c" "$src" || exit 1
iconv -f UTF-8 -t EUC-JP-MS "$tmp/utf8.c" > "$tmp/euc.c" || {
    echo "jpcc.sh: $src: cannot convert to EUC-JP-MS" >&2
    exit 1
}
# the strings and comments are not UTF-8 anymore, the line markers of the
# rewritten source are a GNU extension (-pedantic), and the include paths
# are not needed anymore
$cc "${co[@]}" -Wno-invalid-source-encoding -Wno-invalid-utf8 \
    -Wno-gnu-line-marker -Wno-unused-command-line-argument \
    -c -o "$out" -x c "$tmp/euc.c"
