
# ============================================================
# RAJ COMICS VAULT - README GENERATOR
# Automatically detects comic folders
# ============================================================

$ErrorActionPreference = "Stop"

# ============================================================
# 1. CONFIGURATION - EDIT THESE SETTINGS
# ============================================================

$RepoPath = "D:\Comics\06_GitHub_Website_Claude\website"

$ComicRootName = "images"

$ComicPrefix = "GENL-"

$StartNumber = 1

# $null = Automatically detect the highest available number
# Example: $EndNumber = 50 to restrict the range to 50
$EndNumber = $null

$CollectionName = "Raj Comics General Collection"
$Publisher = "Raj Comics"

$RepositoryName = "rajcomics-vault-genl-0001-0050"

$GitHubUsername = "chandamama01"

$WebsiteUrl = "https://$GitHubUsername.github.io/$RepositoryName/"

# ============================================================
# 2. SETUP
# ============================================================

if (!(Test-Path $RepoPath)) {
    throw "Repository folder not found: $RepoPath"
}

Set-Location $RepoPath

$ComicRoot = Join-Path $RepoPath $ComicRootName

if (!(Test-Path $ComicRoot -PathType Container)) {
    throw "Comic folder location not found: $ComicRoot"
}

Write-Host "`nRAJ COMICS README GENERATOR" -ForegroundColor Cyan

# ============================================================
# 3. DETECT COMIC FOLDERS
# ============================================================

$Pattern = '^' + [regex]::Escape($ComicPrefix) + '(\d{4})$'

$ComicFolders = @(
    Get-ChildItem -Path $ComicRoot -Directory |
    ForEach-Object {

        if ($_.Name -match $Pattern) {

            $Number = [int]$Matches[1]

            if (
                $Number -ge $StartNumber -and
                ($null -eq $EndNumber -or $Number -le $EndNumber)
            ) {
                [PSCustomObject]@{
                    Name = $_.Name
                    Number = $Number
                }
            }
        }

    } |
    Sort-Object Number
)

if ($ComicFolders.Count -eq 0) {
    throw "No matching comic folders found."
}

# ============================================================
# 4. CALCULATE COLLECTION DETAILS
# ============================================================

$TotalComics = $ComicFolders.Count

$FirstComic = $ComicFolders[0].Name
$LastComic = $ComicFolders[-1].Name

$FirstNumber = $ComicFolders[0].Number
$LastNumber = $ComicFolders[-1].Number

$ComicRange = "$FirstComic to $LastComic"

$FolderList = ($ComicFolders | ForEach-Object {
    "- $($_.Name)"
}) -join "`n"

# ============================================================
# 5. GENERATE README CONTENT
# ============================================================

$Readme = @"
# Raj Comics Vault - $CollectionName

## About This Project

Welcome to the Raj Comics Vault.

This repository is a digital catalog and archive project
dedicated to the $CollectionName.

The collection contains individual comic folders organized
by their catalog numbers.

## Collection Information

| Detail | Information |
|---|---|
| Collection Name | $CollectionName |
| Publisher | $Publisher |
| Collection Prefix | $ComicPrefix |
| Comic Range | $ComicRange |
| Total Comics | $TotalComics |
| First Comic | $FirstComic |
| Last Comic | $LastComic |
| Repository | $RepositoryName |
| Website | GitHub Pages |

## Repository Structure

- README.md - Project documentation
- index.html - Website homepage
- css/ - Website stylesheets
- js/ - Website scripts
- data/ - Comic catalog and metadata
- images/ - Comic images and website resources
- $ComicRootName/$ComicPrefix... - Individual comic folders

## Comic Folder Organization

Each comic is stored in its own folder.

The following comic folders were detected automatically:

$FolderList

## Project Features

- Organized comic collection
- Individual folders for every comic
- Automatic comic folder identification
- Structured digital archive
- GitHub version control
- GitHub Pages website support

## Website

Visit the collection:

$WebsiteUrl

## Disclaimer

Raj Comics and its associated characters, artwork,
titles and trademarks belong to their respective
rights holders.

This project is not officially affiliated with
or endorsed by Raj Comics.

Public distribution or hosting of copyrighted
comic material requires appropriate authorization.

## Collection Status

- Collection: $CollectionName
- Catalog Range: $ComicRange
- Total Comic Folders: $TotalComics
- Project Status: Digital archive organization
- README generated automatically.
"@

# ============================================================
# 6. SAVE README FILE
# ============================================================

$ReadmePath = Join-Path $RepoPath "README.md"

Set-Content -Path $ReadmePath -Value $Readme -Encoding UTF8

# ============================================================
# 7. DISPLAY RESULT
# ============================================================

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "README CREATED SUCCESSFULLY" -ForegroundColor Green
Write-Host "========================================"

Write-Host "Collection     : $CollectionName"
Write-Host "Prefix         : $ComicPrefix"
Write-Host "First Comic    : $FirstComic"
Write-Host "Last Comic     : $LastComic"
Write-Host "Total Folders  : $TotalComics"
Write-Host "README Path    : $ReadmePath"

Write-Host "`nREADME generation completed." -ForegroundColor Green
