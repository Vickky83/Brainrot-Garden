<#
.SYNOPSIS
    Vérifie l'intégrité SHA-256 complète du dépôt Brainrot Garden hors dossier isolé.
.DESCRIPTION
    Compare l'empreinte SHA-256 de tous les fichiers sous C:\Users\steve\Desktop\Roblox
    (à l'exclusion stricte de C:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles)
    contre la référence verification\baseline_hashes.csv.
    Retourne le code de sortie 0 uniquement si Added=0, Removed=0 et Modified=0.
#>

[CmdletBinding()]
param(
    [string]$RepoRoot = "C:\Users\steve\Desktop\Roblox",
    [string]$BaselinePath = "",
    [string]$ExcludedDir = "C:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($BaselinePath)) {
    $BaselinePath = Join-Path $PSScriptRoot "baseline_hashes.csv"
}

if (-not (Test-Path -LiteralPath $BaselinePath)) {
    Write-Error "Fichier baseline introuvable : $BaselinePath"
    exit 2
}

$repoRootNorm = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\')
$excludedNorm = [System.IO.Path]::GetFullPath($ExcludedDir).TrimEnd('\')
$excludedPrefix = $excludedNorm + "\"

# Chargement de la baseline dans un dictionnaire indexé par chemin complet (insensible à la casse Windows)
$baselineRows = Import-Csv -LiteralPath $BaselinePath
$baselineMap = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($row in $baselineRows) {
    $baselineMap[$row.FullName] = $row
}

# Parcours des fichiers actuels hors dossier d'isolation
$sha256 = [System.Security.Cryptography.SHA256]::Create()
$currentMap = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::OrdinalIgnoreCase)

try {
    $allFiles = [System.IO.Directory]::EnumerateFiles($repoRootNorm, "*", [System.IO.SearchOption]::AllDirectories)
    foreach ($filePath in $allFiles) {
        if ($filePath.Equals($excludedNorm, [System.StringComparison]::OrdinalIgnoreCase) -or
            $filePath.StartsWith($excludedPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            continue
        }

        $stream = [System.IO.File]::OpenRead($filePath)
        try {
            $hashBytes = $sha256.ComputeHash($stream)
            $hashHex = [System.BitConverter]::ToString($hashBytes).Replace("-", "")
        }
        finally {
            $stream.Dispose()
        }

        $currentMap[$filePath] = $hashHex
    }
}
finally {
    $sha256.Dispose()
}

$added = [System.Collections.Generic.List[string]]::new()
$removed = [System.Collections.Generic.List[string]]::new()
$modified = [System.Collections.Generic.List[string]]::new()

foreach ($kvp in $currentMap.GetEnumerator()) {
    if (-not $baselineMap.ContainsKey($kvp.Key)) {
        $added.Add($kvp.Key)
    }
    else {
        $baseHash = $baselineMap[$kvp.Key].SHA256
        if (-not $kvp.Value.Equals($baseHash, [System.StringComparison]::OrdinalIgnoreCase)) {
            $modified.Add($kvp.Key)
        }
    }
}

foreach ($kvp in $baselineMap.GetEnumerator()) {
    if (-not $currentMap.ContainsKey($kvp.Key)) {
        $removed.Add($kvp.Key)
    }
}

$addedCount = $added.Count
$removedCount = $removed.Count
$modifiedCount = $modified.Count

Write-Output "=== ATTESTATION D'INTÉGRITÉ SHA-256 (ISOLATION BRAINROT GARDEN) ==="
Write-Output ("Horodatage UTC   : {0}" -f ([DateTime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ")))
Write-Output ("Racine contrôlée : {0}" -f $repoRootNorm)
Write-Output ("Dossier exclu    : {0}" -f $excludedNorm)
Write-Output ("Fichiers baseline: {0}" -f $baselineMap.Count)
Write-Output ("Fichiers actuels : {0}" -f $currentMap.Count)
Write-Output ("Added={0}, Removed={1}, Modified={2}" -f $addedCount, $removedCount, $modifiedCount)

if ($addedCount -gt 0) {
    Write-Output "--- Fichiers ajoutés hors isolation ---"
    $added | ForEach-Object { Write-Output "  + $_" }
}
if ($removedCount -gt 0) {
    Write-Output "--- Fichiers supprimés hors isolation ---"
    $removed | ForEach-Object { Write-Output "  - $_" }
}
if ($modifiedCount -gt 0) {
    Write-Output "--- Fichiers modifiés hors isolation ---"
    $modified | ForEach-Object { Write-Output "  ~ $_" }
}

if ($addedCount -eq 0 -and $removedCount -eq 0 -and $modifiedCount -eq 0) {
    Write-Output "STATUT : CONFORME (0 ajout, 0 suppression, 0 modification hors docs/preparation_animations_belles)."
    exit 0
}
else {
    Write-Output "STATUT : ÉCHEC D'INTÉGRITÉ (des fichiers hors périmètre isolé ont été modifiés)."
    exit 1
}
