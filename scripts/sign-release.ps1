param(
  [Parameter(Mandatory=$true)][string]$UnsignedApk,
  [Parameter(Mandatory=$true)][string]$OutputApk
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Key = Join-Path $Root '.private-signing/oddfold-fmhy-vault.p12'
$Encrypted = Join-Path $Root '.private-signing/password.dpapi'
if (!(Test-Path -LiteralPath $Key) -or !(Test-Path -LiteralPath $Encrypted)) { throw 'Restore the original Oddfold release signing material; do not generate a different key.' }
if (!$env:JAVA_HOME -or !(Test-Path (Join-Path $env:JAVA_HOME 'bin/java.exe'))) { throw 'Set JAVA_HOME to JDK 17.' }
$Java = Join-Path $env:JAVA_HOME 'bin/java.exe'
$Sdk = $env:ANDROID_HOME
if (!$Sdk) { $Sdk = Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
$Tools = Get-ChildItem -LiteralPath (Join-Path $Sdk 'build-tools') -Directory | Sort-Object { try { [version]$_.Name } catch { [version]'0.0' } } -Descending | Select-Object -First 1
$Signer = Join-Path $Tools.FullName 'lib/apksigner.jar'
$Aligner = Join-Path $Tools.FullName 'zipalign.exe'
$OutputApk = [IO.Path]::GetFullPath($OutputApk)
$UnsignedApk = (Resolve-Path -LiteralPath $UnsignedApk).Path
if ((Test-Path -LiteralPath $OutputApk) -or $OutputApk -eq $UnsignedApk) { throw 'Choose a new output filename, leaving the existing APK intact.' }
$Aligned = Join-Path ([IO.Path]::GetDirectoryName($OutputApk)) ([IO.Path]::GetFileNameWithoutExtension($OutputApk) + '-aligned.apk')
if (Test-Path -LiteralPath $Aligned) { throw 'Temporary aligned APK already exists.' }
$Secret = Get-Content -LiteralPath $Encrypted | ConvertTo-SecureString
$Credential = [PSCredential]::new('oddfold-fmhy-vault',$Secret)
$env:FMHY_SIGNING_PASSWORD = $Credential.GetNetworkCredential().Password
try {
    & $Aligner -p 4 $UnsignedApk $Aligned
    if ($LASTEXITCODE) { throw 'zipalign failed.' }
    & $Java -jar $Signer sign --ks $Key --ks-key-alias oddfold-fmhy-vault --ks-pass env:FMHY_SIGNING_PASSWORD --key-pass env:FMHY_SIGNING_PASSWORD --out $OutputApk $Aligned
    if ($LASTEXITCODE) { throw 'APK signing failed.' }
    & $Java -jar $Signer verify --verbose --print-certs $OutputApk
    if ($LASTEXITCODE) { throw 'APK signature verification failed.' }
    & $Aligner -c -p 4 $OutputApk
    if ($LASTEXITCODE) { throw 'APK alignment verification failed.' }
    Get-FileHash -LiteralPath $OutputApk -Algorithm SHA256
} finally {
    Remove-Item Env:FMHY_SIGNING_PASSWORD -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $Aligned) { Remove-Item -LiteralPath $Aligned }
}