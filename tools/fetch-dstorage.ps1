# PR #59 links against dstorage.lib but does not commit it. Fetch it from
# Microsoft's NuGet package and check the committed runtime DLLs against it.
$ErrorActionPreference = "Stop"
$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$work = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $work | Out-Null

$zip = Join-Path $work "dstorage.zip"
Invoke-WebRequest -UseBasicParsing -OutFile $zip -Uri "https://www.nuget.org/api/v2/package/Microsoft.Direct3D.DirectStorage/1.3.0"
Expand-Archive -LiteralPath $zip -DestinationPath $work

foreach ($name in "dstorage.dll", "dstoragecore.dll") {
    $official = (Get-FileHash (Join-Path $work "native\bin\x64\$name")).Hash
    $committed = (Get-FileHash (Join-Path $root "Dependencies\$name")).Hash
    if ($official -ne $committed) { throw "$name differs from Microsoft's NuGet 1.3.0 package." }
    Write-Host "$name matches the official package."
}

$libDir = Join-Path $root "Dependencies\DirectStorage\lib\x64"
New-Item -ItemType Directory -Force -Path $libDir | Out-Null
Copy-Item (Join-Path $work "native\lib\x64\dstorage.lib") $libDir -Force
Remove-Item -LiteralPath $work -Recurse -Force
