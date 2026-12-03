Param(
    [string]$VCPKGTriplet,
    [string]$CmakeArch
)

$ErrorActionPreference = "Stop"

$env:PATH = "$env:VCPKG_ROOT;$env:PATH"

cmake `
    -B build_host `
    -S llvm-project/llvm `
    -DCMAKE_BUILD_TYPE=Release `
    -DLLVM_ENABLE_PROJECTS="lldb;clang" `
    -DCLANG_ENABLE_CIR=OFF `
    -DLLVM_TARGETS_TO_BUILD=WebAssembly

cmake --build build_host --target llvm-min-tblgen llvm-tblgen clang-tblgen lldb-tblgen --config Release


# $env:VCPKG_DEFAULT_TRIPLET = "arm64-windows"
# $env:VCPKG_DEFAULT_HOST_TRIPLET = "x64-windows"

cp vcpkg.json llvm-project/llvm/vcpkg.json
cp vcpkg-configuration.json llvm-project/llvm/vcpkg-configuration.json

cmake `
    -B build `
    -S llvm-project/llvm `
    -A $CmakeArch `
    -DLLVM_COMMON_CMAKE_UTILS="C:/vcpkg/scripts/buildsystems" `
    -DVCPKG_TARGET_TRIPLET="$VCPKGTriplet" `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" `
    -DLLVM_NATIVE_TOOL_DIR="$($PWD.Path)/build_host/Release/bin" `
    -DLLVM_TABLEGEN="$($PWD.Path)/build_host/Release/bin/llvm-tblgen.exe" `
    -DLLDB_TABLEGEN_EXE="$($PWD.Path)/build_host/Release/bin/lldb-tblgen.exe" `
    -DCLANG_TABLEGEN="$($PWD.Path)/build_host/Release/bin/clang-tblgen.exe" `
    -DLLVM_ENABLE_PROJECTS="lldb;clang" `
    -DCLANG_ENABLE_CIR=OFF `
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
