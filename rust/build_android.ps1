$ErrorActionPreference = "Stop"
$env:PATH = "$env:USERPROFILE\.cargo\bin;$env:PATH"

$ndk = "H:\Android\Sdk\ndk\27.0.12077973\toolchains\llvm\prebuilt\windows-x86_64\bin"
$jniDir = "f:\doom\android\app\src\main\jniLibs"

$targets = @(
    @{ Triple = "aarch64-linux-android"; Abi = "arm64-v8a"; Linker = "$ndk\aarch64-linux-android24-clang.cmd" },
    @{ Triple = "x86_64-linux-android"; Abi = "x86_64"; Linker = "$ndk\x86_64-linux-android24-clang.cmd" },
    @{ Triple = "armv7-linux-androideabi"; Abi = "armeabi-v7a"; Linker = "$ndk\armv7a-linux-androideabi24-clang.cmd" }
)

Push-Location "f:\doom\rust\unscroll_core"
try {
    cargo test
    foreach ($t in $targets) {
        $triple = $t.Triple
        $envVarName = "CARGO_TARGET_" + ($triple.ToUpper() -replace "-", "_") + "_LINKER"
        Set-Item -Path "Env:$envVarName" -Value $t.Linker
        cargo build --release --target $triple
        $outDir = Join-Path $jniDir $t.Abi
        New-Item -ItemType Directory -Force -Path $outDir | Out-Null
        Copy-Item "f:\doom\rust\unscroll_core\target\$triple\release\libunscroll_core.so" (Join-Path $outDir "libunscroll_core.so") -Force
        Write-Host "Built & copied $triple -> $outDir\libunscroll_core.so"
    }
} finally {
    Pop-Location
}
