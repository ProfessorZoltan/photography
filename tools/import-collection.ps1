<#
Copies photos from a folder into the site and writes their order into collections.js.

Photos are ordered by file name, with numbers compared as numbers
(so "2.jpg" comes before "10.jpg"). To change the order afterwards,
edit the "photos" list in collections.js.

Example:
  powershell -ExecutionPolicy Bypass -File tools\import-collection.ps1 -Source "D:\photos\2026 Dec edits\Series for web" -Collection 01
#>
param(
  [Parameter(Mandatory = $true)] [string] $Source,
  [Parameter(Mandatory = $true)] [string] $Collection
)

$ErrorActionPreference = "Stop"

$siteRoot = Split-Path -Parent $PSScriptRoot
$target = Join-Path $siteRoot "photos\collection-$Collection"
$manifest = Join-Path $siteRoot "collections.js"

if (-not (Test-Path -LiteralPath $Source)) { throw "Source folder not found: $Source" }

$sourceFull = (Resolve-Path -LiteralPath $Source).Path.TrimEnd('\', '/')
if ($sourceFull -ieq $target.TrimEnd('\', '/')) {
  throw "Source is the site's own photo folder. Use a folder outside the site, or list the files in collections.js by hand."
}

$extensions = @(".jpg", ".jpeg", ".png", ".webp", ".gif")
$files = Get-ChildItem -LiteralPath $Source -File |
  Where-Object { $extensions -contains $_.Extension.ToLower() } |
  Sort-Object { [regex]::Replace($_.Name, '\d+', { $args[0].Value.PadLeft(20, '0') }) }

if ($files.Count -eq 0) { throw "No image files found in $Source" }

$text = [IO.File]::ReadAllText($manifest)
$pattern = '(?s)(id:\s*"' + [regex]::Escape($Collection) + '".*?photos:\s*\[).*?(\])'
if ($text -notmatch $pattern) {
  throw "Collection `"$Collection`" not found in collections.js. Add an entry for it first."
}

New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -LiteralPath $target -File | Where-Object { $_.Name -ne ".gitkeep" } | Remove-Item
foreach ($f in $files) { Copy-Item -LiteralPath $f.FullName -Destination $target }

$lines = $files | ForEach-Object {
  '      "' + ($_.Name -replace '\\', '\\' -replace '"', '\"') + '"'
}
$list = "`n" + ($lines -join ",`n") + "`n    "

$text = [regex]::Replace($text, $pattern, { param($m) $m.Groups[1].Value + $list + $m.Groups[2].Value }, 1)
[IO.File]::WriteAllText($manifest, $text, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Copied $($files.Count) photos to $target in this order:"
$i = 1
foreach ($f in $files) { Write-Host ("  {0,3}. {1}" -f $i, $f.Name); $i++ }
