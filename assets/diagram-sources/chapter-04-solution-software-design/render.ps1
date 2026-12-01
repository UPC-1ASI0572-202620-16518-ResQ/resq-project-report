param(
    [Parameter(Mandatory)][string]$StructurizrDirectory,
    [Parameter(Mandatory)][string]$PlantUmlJar,
    [Parameter(Mandatory)][string]$WorkingDirectory
)
$ErrorActionPreference = 'Stop'
$sourceRoot = $PSScriptRoot
$renderRoot = [IO.Path]::GetFullPath($WorkingDirectory)
New-Item -ItemType Directory -Force -Path $renderRoot | Out-Null
$libraries = Join-Path $StructurizrDirectory 'lib/*'
& javac -proc:none -cp $libraries -d $renderRoot (Join-Path $sourceRoot 'ExportDark.java')
if ($LASTEXITCODE -ne 0) { throw 'Exporter compilation failed' }
$classPath = "$renderRoot$([IO.Path]::PathSeparator)$libraries"
$env:PLANTUML_LIMIT_SIZE = '24000'
$manifest = Get-Content (Join-Path $sourceRoot 'review-manifest.json') -Raw | ConvertFrom-Json
foreach ($diagram in $manifest.diagrams) {
    $source = Join-Path $sourceRoot $diagram.sourcePath
    $targetDirectory = Join-Path $renderRoot $diagram.context
    New-Item -ItemType Directory -Force -Path $targetDirectory | Out-Null
    $plantUml = Join-Path $targetDirectory ([IO.Path]::GetFileNameWithoutExtension($diagram.source) + '.puml')
    if ($diagram.kind -eq 'Structurizr DSL') {
        & java -cp $classPath ExportDark $source $plantUml
        if ($LASTEXITCODE -ne 0) { throw "Structurizr export failed: $source" }
    } else { Copy-Item -LiteralPath $source -Destination $plantUml }
    & java -Xmx2g -jar $PlantUmlJar -charset UTF-8 -tpng $plantUml
    if ($LASTEXITCODE -ne 0) { throw "PlantUML render failed: $source" }
    Copy-Item -LiteralPath ([IO.Path]::ChangeExtension($plantUml, '.png')) -Destination (Join-Path $sourceRoot $diagram.imagePath)
    Write-Output $diagram.png
}
