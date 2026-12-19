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
    [!-]*.c)
        if [ -n "$src" ]; then
            exec $cc "${orig[@]}"
        fi
        src=$1
        ;;
    # preprocessor-only options, with a separate argument
    -I|-D|-U|-include|-imacros|-isystem|-idirafter|-iquote)
        pp+=("$1" "$2")
        shift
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
    -MG|-MP|-I*|-D*|-U*|-MF*|-MT*|-MQ*)
        case $1 in
        -MF?*) depfile=${1#-MF} ;;
        -MT?*|-MQ?*) deptarget=1; pp+=("$1") ;;
        *) pp+=("$1") ;;
        esac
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
if [ -n "$deps" ]; then
    # name the dependency file and its target after the real object
    pp+=(-MF "${depfile:-${out%.o}.d}")
    [ -n "$deptarget" ] || pp+=(-MQ "$out")
elif [ -n "$depfile" ]; then
    pp+=(-MF "$depfile")
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/jpcc.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT

$cc "${pp[@]}" -E -o "$tmp/utf8.i" "$src" || exit 1
iconv -f UTF-8 -t EUC-JP-MS "$tmp/utf8.i" > "$tmp/euc.i" || {
    echo "jpcc.sh: $src: cannot convert to EUC-JP-MS" >&2
    exit 1
}
$cc "${co[@]}" -Wno-invalid-source-encoding -c -o "$out" -x cpp-output "$tmp/euc.i"
