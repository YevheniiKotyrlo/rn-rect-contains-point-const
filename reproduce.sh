#!/usr/bin/env bash

# Exit 1 while a const facebook::react::Rect cannot call containsPoint, 0 once it can, 2 when another step fails.
set -u

fail_step() {
    echo "step failed: $1"
    exit 2
}

main() {
    local here compiler candidate compiler_version react_native_version output status
    here="$(cd "$(dirname "$0")" && pwd)" || fail_step "cd to the script's folder"
    cd "${here}" || fail_step "cd ${here}"
    (cd ReproducerApp && yarn install --frozen-lockfile --ignore-scripts > /dev/null 2>&1) || fail_step "yarn install in ReproducerApp"
    react_native_version="$(cd ReproducerApp && node -p "require('./node_modules/react-native/package.json').version")" ||
        fail_step "read react-native's version"

    compiler="${CXX:-}"
    if [[ -z "${compiler}" ]]; then
        for candidate in clang++ g++ c++; do
            if command -v "${candidate}" > /dev/null; then
                compiler="${candidate}"
                break
            fi
        done
    fi
    [[ -n "${compiler}" ]] || fail_step "no C++ compiler found: set CXX"
    compiler_version="$("${compiler}" --version 2>&1)" || fail_step "${compiler} --version: ${compiler_version}"
    echo "react-native ${react_native_version}, ${compiler_version%%$'\n'*}"
    cat probe/const-frame.cpp || fail_step "read probe/const-frame.cpp"

    output="$("${compiler}" -std=c++20 -fsyntax-only \
        -I ReproducerApp/node_modules/react-native/ReactCommon \
        -I ReproducerApp/node_modules/react-native/ReactCommon/react/renderer/graphics/platform/cxx \
        probe/const-frame.cpp 2>&1)"
    status=$?
    echo "${output}"
    if [[ ${status} -eq 0 ]]; then
        echo "RESULT: a const Rect calls containsPoint; exit 0"
        exit 0
    fi
    if [[ "${output}" == *containsPoint* ]]; then
        echo "RESULT: containsPoint is not const, so a const Rect cannot call it; exit 1"
        exit 1
    fi
    fail_step "probe/const-frame.cpp failed to compile for another reason"
}

main "$@"
