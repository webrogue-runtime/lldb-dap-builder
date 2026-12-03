Param(
    [string]$VCPKGTriplet,
    [string]$CmakeArch
)

$ErrorActionPreference = "Stop"

$env:PATH = "$env:VCPKG_ROOT;$env:PATH"

# MSVC 14.52 (VS 2026 18.12) crashes on ARM64 hosts while compiling some large
# translation units (see actions/runner-images#15328 and #15052). Pin the ARM64
# build to the preinstalled 14.44 toolset via the v143 platform toolset.
# VsDevCmd already exported VCToolsVersion/VCToolsInstallDir for 14.52, which
# would override CMake's side-by-side toolset props, so clear them first.
$ToolsetArgs = @()
if ($CmakeArch -eq "ARM64" -and $env:VCINSTALLDIR) {
    $MsvcRoot = Join-Path -Path $env:VCINSTALLDIR -ChildPath "Tools/MSVC"
    $MsvcToolset = Get-ChildItem -Path $MsvcRoot -Directory -Filter "14.44.*" -ErrorAction Ignore |
        Sort-Object Name -Descending |
        Select-Object -First 1

    if ($MsvcToolset) {
        Remove-Item Env:VCToolsVersion -ErrorAction Ignore
        Remove-Item Env:VCToolsInstallDir -ErrorAction Ignore
        $ToolsetArgs = @("-T", "v143,version=14.44")
        Write-Host "Using MSVC toolset $($MsvcToolset.Name) (v143)"
    }
    else {
        Write-Warning "MSVC 14.44 toolset not found, falling back to the default toolset"
    }
}

cp vcpkg.json llvm-project/llvm/vcpkg.json
cp vcpkg-configuration.json llvm-project/llvm/vcpkg-configuration.json

$CmakeArgs = @(
    "-B", "build"
    "-S", "llvm-project/llvm"
    "-A", $CmakeArch
) + $ToolsetArgs + @(
    "-DLLVM_COMMON_CMAKE_UTILS=C:/vcpkg/scripts/buildsystems"
    "-DVCPKG_TARGET_TRIPLET=$VCPKGTriplet"
    "-DCMAKE_TOOLCHAIN_FILE=$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
    "-DLLVM_ENABLE_PROJECTS=lldb;clang"
    "-DCLANG_ENABLE_CIR=OFF"
    "-DLLVM_ENABLE_DIA_SDK=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DLLVM_ENABLE_LIBXML2=ON"
    "-DLibXml2_FIND_VERSION_COMPLETE=OFF"
    "-DLLVM_ENABLE_ZLIB=OFF"
    "-DLLVM_ENABLE_ZSTD=OFF"
    "-DLLVM_TARGETS_TO_BUILD=WebAssembly"
    "-DLLDB_INCLUDE_TESTS=OFF"
    "-DLLDB_ENABLE_PYTHON=OFF"
    "-DLLDB_ENABLE_LIBEDIT=OFF"
    "-DLLDB_ENABLE_LIBXML2=ON"
    "-DLLDB_ENABLE_LUA=OFF"
    "-DLLDB_ENABLE_LZMA=OFF"
    "-DLLVM_ENABLE_LIBEDIT=OFF"
    "-DLLVM_ENABLE_LIBPFM=OFF"
    "-DLLVM_ENABLE_PLUGINS=OFF"
    "-DLLDB_ENABLE_CURSES=OFF"
    "-DCMAKE_BUILD_TYPE=Release"
)

cmake @CmakeArgs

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
