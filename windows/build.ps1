Param(
    [string]$VCPKGTriplet,
    [string]$CmakeArch
)

$ErrorActionPreference = "Stop"

$env:PATH = "$env:VCPKG_ROOT;$env:PATH"
$manifestDir = (Resolve-Path "$PSScriptRoot\..").Path

# $env:VCPKG_DEFAULT_TRIPLET = "arm64-windows"
# $env:VCPKG_DEFAULT_HOST_TRIPLET = "x64-windows"

cmake `
    -B build `
    -S llvm-project/llvm `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" `
    -DVCPKG_MANIFEST_DIR="$manifestDir" `
    -DVCPKG_TARGET_TRIPLET="$VCPKGTriplet" `
    -DLLVM_ENABLE_PROJECTS="lldb;clang" `
    -DBUILD_SHARED_LIBS=OFF `
    -DLLVM_ENABLE_LIBXML2=ON `
    -DLibXml2_FIND_VERSION_COMPLETE=OFF `
    -DLLVM_ENABLE_ZLIB=OFF `
    -DLLVM_ENABLE_ZSTD=OFF `
    -DLLVM_TARGETS_TO_BUILD=WebAssembly `
    -DLLDB_INCLUDE_TESTS=OFF `
    -DLLDB_ENABLE_PYTHON=OFF `
    -DLLDB_ENABLE_LIBEDIT=OFF `
    -DLLDB_ENABLE_LIBXML2=ON `
    -DLLDB_ENABLE_LUA=OFF `
    -DLLDB_ENABLE_LZMA=OFF `
    -DLLVM_ENABLE_LIBEDIT=OFF `
    -DLLVM_ENABLE_LIBPFM=OFF `
    -DLLVM_ENABLE_PLUGINS=OFF `
    -DLLDB_ENABLE_CURSES=OFF `
    -DCMAKE_BUILD_TYPE=Release 

if(!($LastExitCode -eq 0)) {
    exit $LastExitCode
}

cmake --build build --target lldb-dap --config Release --parallel
if(!($LastExitCode -eq 0)) {
    exit $LastExitCode
}

cmake --build build --target lldb --config Release --parallel
if(!($LastExitCode -eq 0)) {
    exit $LastExitCode
}
