# Installeert de Nederlandse vertaling van Professor Layton and the New World of Steam.
# Bouwt de mod uit je EIGEN exemplaar van het spel; er zitten geen spelbestanden in dit pakket.
param(
    [string]$Spelmap = '',
    [switch]$Verwijder,
    [switch]$Bewaar
)
$ErrorActionPreference = 'Stop'
$Hier = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModNaam = 'L5LT_UE-Windows_NL_P'
$RetocUrl = 'https://github.com/trumank/retoc/releases/download/v0.1.5/retoc_cli-x86_64-pc-windows-msvc.zip'
$RetocSha = 'cc036b06ad3bdcf7003690b00d82719980c374e48a95bf0654f9959148d263aa'
$SpelNaam = 'Professor Layton and the New World of Steam'

function Stap($t) { Write-Host ''; Write-Host "== $t" -ForegroundColor Cyan }
function Stop-Fout($t) { Write-Host ''; Write-Host "FOUT: $t" -ForegroundColor Red; exit 1 }

function Zoek-Spel {
    $kandidaten = New-Object System.Collections.Generic.List[string]
    $steam = $null
    foreach ($k in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam') {
        try {
            $v = Get-ItemProperty -Path $k -ErrorAction Stop
            if ($v.SteamPath) { $steam = $v.SteamPath } elseif ($v.InstallPath) { $steam = $v.InstallPath }
            if ($steam) { break }
        } catch {}
    }
    if (-not $steam) { $steam = "${env:ProgramFiles(x86)}\Steam" }
    $kandidaten.Add((Join-Path $steam "steamapps\common\$SpelNaam"))
    $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
    if (Test-Path $vdf) {
        foreach ($m in [regex]::Matches((Get-Content -Raw $vdf), '"path"\s+"([^"]+)"')) {
            $kandidaten.Add((Join-Path ($m.Groups[1].Value -replace '\\\\', '\') "steamapps\common\$SpelNaam"))
        }
    }
    foreach ($c in $kandidaten) {
        if (Test-Path (Join-Path $c 'L5LT_UE\Content\Paks\L5LT_UE-Windows.utoc')) { return $c }
    }
    return $null
}

Write-Host 'Nederlandse vertaling - Professor Layton and the New World of Steam' -ForegroundColor Yellow
Write-Host 'Fanvertaling, niet officieel. Er wordt niets aan je spelbestanden veranderd;'
Write-Host 'er komen alleen 3 nieuwe bestanden bij (L5LT_UE-Windows_NL_P.pak/.utoc/.ucas).'

if (-not $Spelmap) { $Spelmap = Zoek-Spel }
if (-not $Spelmap) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Kies de map '$SpelNaam' (daar staat L5LT_UE in)"
    if ($dlg.ShowDialog() -ne 'OK') { Stop-Fout 'Geen spelmap gekozen.' }
    $Spelmap = $dlg.SelectedPath
}
$Paks = Join-Path $Spelmap 'L5LT_UE\Content\Paks'
if (-not (Test-Path (Join-Path $Paks 'L5LT_UE-Windows.utoc'))) { Stop-Fout "Het spel staat niet in: $Spelmap" }
Write-Host "Spel gevonden: $Spelmap"

if (Get-Process -Name 'LaytonGame*' -ErrorAction SilentlyContinue) { Stop-Fout 'Het spel draait nog. Sluit het spel af en probeer opnieuw.' }

# Oude versie van de mod weghalen (alleen onze eigen 3 bestanden)
foreach ($e in 'pak', 'utoc', 'ucas') {
    $f = Join-Path $Paks "$ModNaam.$e"
    if (Test-Path $f) { Remove-Item -LiteralPath $f -Force }
}
if ($Verwijder) { Write-Host ''; Write-Host 'De Nederlandse vertaling is verwijderd.' -ForegroundColor Green; exit 0 }

Get-ChildItem -Path $env:TEMP -Directory -Filter 'LaytonNL_installatie*' -ErrorAction SilentlyContinue |
    ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
$Werk = Join-Path $env:TEMP ('LaytonNL_installatie_' + (Get-Date -Format 'yyyyMMddHHmmss'))
New-Item -ItemType Directory -Force $Werk | Out-Null

Stap 'Hulpprogramma retoc downloaden (github.com/trumank/retoc, MIT-licentie)'
$zip = Join-Path $Werk 'retoc.zip'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$oud = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
Invoke-WebRequest -Uri $RetocUrl -OutFile $zip -UseBasicParsing
$ProgressPreference = $oud
if ((Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower() -ne $RetocSha) { Stop-Fout 'Download van retoc is beschadigd (controlegetal klopt niet).' }
Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $Werk 'retoc') -Force
$Retoc = Get-ChildItem -Path (Join-Path $Werk 'retoc') -Recurse -Filter 'retoc*.exe' | Select-Object -First 1
if (-not $Retoc) { Stop-Fout 'retoc.exe niet gevonden in de download.' }
$Retoc = $Retoc.FullName

Add-Type -TypeDefinition (Get-Content -Raw -Encoding UTF8 (Join-Path $Hier 'data\LaytonNL.cs'))

$Manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $Hier 'data\manifest.json') | ConvertFrom-Json
$Orig = Join-Path $Werk 'origineel'
$Legacy = Join-Path $Werk 'legacy'

Stap 'Benodigde bestanden uit je spel lezen'
$filters = New-Object System.Collections.Generic.List[string]
$filters.Add('Content/svn_data/Data/Master/DataAsset/DA_TextMaster')
foreach ($b in ($Manifest.bestanden | ForEach-Object { $_.bron } | Sort-Object -Unique)) {
    $filters.Add(($b -replace '^L5LT_UE/', '' -replace '\.[^./]+$', ''))
}
# In porties, anders wordt de opdrachtregel te lang voor Windows
$alle = @($filters | Sort-Object -Unique)
for ($i = 0; $i -lt $alle.Count; $i += 60) {
    $args2 = @('to-legacy', '--no-shaders')
    foreach ($f in $alle[$i..([Math]::Min($i + 59, $alle.Count - 1))]) { $args2 += @('-f', $f) }
    $args2 += @($Paks, $Orig)
    & $Retoc @args2
    if ($LASTEXITCODE -ne 0) { Stop-Fout 'Uitlezen van de spelbestanden is mislukt.' }
}

Stap 'Nederlandse plaatjes maken'
$fouten = 0
foreach ($it in $Manifest.bestanden) {
    $bron = Join-Path $Orig ($it.bron -replace '/', '\')
    if (-not (Test-Path -LiteralPath $bron)) { Write-Host "  ontbreekt: $($it.bron)"; $fouten++; continue }
    $patch = $null
    if ($it.patch) { $patch = Join-Path $Hier ('data\patches\' + $it.patch) }
    $doel = Join-Path $Legacy ($it.doel -replace '/', '\')
    $r = [LaytonNL]::Maak($bron, $it.bron_sha256, [int]$it.lengte, $patch, $it.doel_sha256, $doel)
    if ($r -ne '') { Write-Host "  $($it.doel): $r"; $fouten++ }
}
if ($fouten) {
    Stop-Fout "$fouten bestand(en) wijken af van wat deze vertaling verwacht. Waarschijnlijk is het spel bijgewerkt, of staat er een andere mod in de map Paks. Kijk of er een nieuwere versie van de vertaling is."
}

Stap 'Nederlandse teksten invoegen'
$tr = New-Object 'System.Collections.Generic.Dictionary[long,string]'
foreach ($jf in (Get-ChildItem (Join-Path $Hier 'vertaling') -Filter '*.json' | Sort-Object Name)) {
    $j = Get-Content -Raw -Encoding UTF8 $jf.FullName | ConvertFrom-Json
    foreach ($p in $j.PSObject.Properties) { $tr[[long]$p.Name] = [string]$p.Value }
}
$tmIn = Join-Path $Orig 'L5LT_UE\Content\svn_data\Data\Master\DataAsset'
$tmUit = Join-Path $Legacy 'L5LT_UE\Content\svn_data\Data\Master\DataAsset'
New-Item -ItemType Directory -Force $tmUit | Out-Null
$n = [LaytonNL]::TextMaster("$tmIn\DA_TextMaster.uexp", "$tmIn\DA_TextMaster.uasset", "$tmUit\DA_TextMaster.uexp", "$tmUit\DA_TextMaster.uasset", $tr)
Write-Host "  $n teksten vertaald"

Stap 'Mod bouwen en in het spel zetten'
& $Retoc to-zen --version UE5_6 $Legacy (Join-Path $Paks "$ModNaam.utoc")
if ($LASTEXITCODE -ne 0) { Stop-Fout 'Bouwen van de mod is mislukt.' }

if (-not $Bewaar) { Remove-Item -LiteralPath $Werk -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host ''
Write-Host 'Klaar! Start het spel en kies bij Instellingen > Taal: Nederlands.' -ForegroundColor Green
Write-Host '(Nederlands staat op de plek van Deutsch; het spel moet daarna opnieuw starten.)'
