#!/bin/bash
# Entrypoint of the pyinstaller-action-windows Docker action.
# Arguments, in the order of action.yml: path, pypi_url, pypi_index_url,
# spec, requirements.
set -euo pipefail

SRCDIR=${1:-/src}
PYPI_URL=${2:-}
PYPI_INDEX_URL=${3:-}
SPEC_FILE=${4:-}
REQUIREMENTS=${5:-}

# One wineserver for the whole run (pip, PyInstaller and their child
# processes), instead of one started and stopped by each wine call.
wineserver -p
trap 'wineserver -k 2>/dev/null || true' EXIT

# Custom package index. pip reads PIP_* variables, and wine passes the
# environment on to the Windows Python.
is_default_index() {
    case "${1%/}" in
        "" | https://pypi.org/simple | https://pypi.python.org/simple) return 0 ;;
        *) return 1 ;;
    esac
}
if ! is_default_index "$PYPI_INDEX_URL"; then
    host=${PYPI_INDEX_URL#*://}
    host=${host%%/*}
    host=${host##*@}
    host=${host%%:*}
    export PIP_INDEX_URL="$PYPI_INDEX_URL"
    export PIP_TRUSTED_HOST="$host"
    echo "Using a custom package index on ${host}"
elif [[ -n "$PYPI_URL" && "${PYPI_URL%/}" != https://pypi.org && "${PYPI_URL%/}" != https://pypi.python.org ]]; then
    echo "::warning::pypi_url is no longer used by pip; set pypi_index_url to use a custom index."
fi

cd "$SRCDIR"

echo "::group::Build environment"
python -c "import platform, PyInstaller; print('Python', platform.python_version(), '- PyInstaller', PyInstaller.__version__)"
echo "::endgroup::"

# The image's pip, setuptools and wheel are used as they are: upgrading them
# here would only slow every run down.
if [[ -n "$REQUIREMENTS" && -f "$REQUIREMENTS" ]]; then
    echo "::group::pip install -r ${REQUIREMENTS}"
    pip install --no-compile -r "$REQUIREMENTS"
    echo "::endgroup::"
elif [[ -n "$REQUIREMENTS" && "$REQUIREMENTS" != requirements.txt ]]; then
    echo "::warning::Requirements file '${REQUIREMENTS}' not found in '${SRCDIR}'."
fi

# Spec file(s): the "spec" input, else every *.spec of the source directory.
shopt -s nullglob
if [[ -n "$SPEC_FILE" && -f "$SPEC_FILE" ]]; then
    specs=("$SPEC_FILE")
else
    # shellcheck disable=SC2206  # the input may be a glob pattern
    specs=(${SPEC_FILE:-*.spec})
fi
shopt -u nullglob
if (( ${#specs[@]} == 0 )); then
    echo "::error::No .spec file found in '${SRCDIR}' (spec input: '${SPEC_FILE}')."
    exit 1
fi

for spec in "${specs[@]}"; do
    echo "::group::pyinstaller ${spec}"
    pyinstaller --clean -y --distpath ./dist/windows --workpath /tmp/pyinstaller-work "$spec"
    echo "::endgroup::"
done

# dist/archive.zip: the executables at the top of dist/windows.
shopt -s nullglob
exes=(./dist/windows/*.exe)
shopt -u nullglob
rm -f ./dist/archive.zip
if (( ${#exes[@]} > 0 )); then
    zip ./dist/archive.zip "${exes[@]}"
fi

# The container runs as root: give the results to the workspace owner.
chown -R --reference=. ./dist

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    echo "output=${SRCDIR%/}/dist/windows" >> "$GITHUB_OUTPUT"
fi
