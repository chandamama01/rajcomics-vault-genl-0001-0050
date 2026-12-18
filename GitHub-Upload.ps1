# ============================================================
# RAJ COMICS VAULT - GITHUB UPLOADER
# Automatic Folder Detection, Batch Upload and Saved GitHub Login
# ============================================================

$ErrorActionPreference = "Stop"

# ============================================================
# 1. CONFIGURATION
# ============================================================

$RepoPath = "D:\Comics\06_GitHub_Website_Claude\website"

$RepoUrl = "https://github.com/chandamama01/rajcomics-vault-genl-0001-0050.git"

$Branch = "main"

$GitUsername = "chandamama01"

$GitEmail = "manishchandamama01@gmail.com"

$ComicRootName = "images"

$ComicPrefix = "GENL-"

# Automatically detect first and last comic numbers.

# Number of comic folders in each Git commit
$ChunkSize = 5

# ============================================================
# 2. SETUP
# ============================================================

if (!(Test-Path $RepoPath -PathType Container)) {
    throw "Repository folder not found: $RepoPath"
}

if ($ChunkSize -lt 1) {
    throw "ChunkSize must be at least 1."
}

Set-Location $RepoPath

$ComicRoot = Join-Path $RepoPath $ComicRootName

if (!(Test-Path $ComicRoot -PathType Container)) {
    throw "Comic directory not found: $ComicRoot"
}

Write-Host "`nRAJ COMICS GITHUB UPLOADER" -ForegroundColor Cyan

Write-Host "Repository : $RepoPath"
Write-Host "GitHub     : $RepoUrl"
Write-Host "Branch     : $Branch"
Write-Host "Batch Size : $ChunkSize"
Write-Host "Prefix     : $ComicPrefix"

# ============================================================
# 3. DETECT COMIC FOLDERS AUTOMATICALLY
# ============================================================

$Pattern = '^' + [regex]::Escape($ComicPrefix) + '(\d{4})$'

$ComicFolders = @(
    Get-ChildItem -Path $ComicRoot -Directory |
    ForEach-Object {

        if ($_.Name -match $Pattern) {

            $Number = [int]$Matches[1]

            [PSCustomObject]@{
                Name   = $_.Name
                Number = $Number
                Path   = $_.FullName
            }
        }

    } |
    Sort-Object Number
)

if ($ComicFolders.Count -eq 0) {
    throw "No matching comic folders found in $ComicRoot"
}

# Automatically detect first and last numbers

$StartNumber = $ComicFolders[0].Number
$EndNumber = $ComicFolders[-1].Number

$TotalComics = $ComicFolders.Count

$TotalBatches = [math]::Ceiling($TotalComics / $ChunkSize)

Write-Host "`nComic folders detected: $TotalComics" -ForegroundColor Green

Write-Host "First number : $StartNumber"
Write-Host "Last number  : $EndNumber"
Write-Host "First folder : $($ComicFolders[0].Name)"
Write-Host "Last folder  : $($ComicFolders[-1].Name)"
Write-Host "Total batches: $TotalBatches"

# ============================================================
# 4. CHECK GIT INSTALLATION
# ============================================================

if (!(Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git is not installed or not available in PATH."
}

# ============================================================
# 5. INITIALIZE GIT
# ============================================================

if (!(Test-Path ".git" -PathType Container)) {

    git init

    if ($LASTEXITCODE -ne 0) {
        throw "Git initialization failed."
    }
}

git branch -M $Branch

if ($LASTEXITCODE -ne 0) {
    throw "Branch configuration failed."
}

# ============================================================
# 6. CONFIGURE GIT IDENTITY
# ============================================================

git config user.name $GitUsername

if ($LASTEXITCODE -ne 0) {
    throw "Git username configuration failed."
}

git config user.email $GitEmail

if ($LASTEXITCODE -ne 0) {
    throw "Git email configuration failed."
}

Write-Host "`nGit identity configured." -ForegroundColor Green

# ============================================================
# 7. CONFIGURE GITHUB CREDENTIAL MANAGER
# ============================================================

Write-Host "`nConfiguring GitHub authentication..." -ForegroundColor Cyan

# Check whether Git Credential Manager is available

$GcmCheck = git credential-manager version 2>&1

if ($LASTEXITCODE -ne 0) {
    throw "Git Credential Manager is not available. Install or update Git for Windows with Git Credential Manager, then run this script again."
}

# Use Git Credential Manager to securely save authentication

git config --global credential.helper manager

if ($LASTEXITCODE -ne 0) {
    throw "Could not configure Git Credential Manager."
}

# Set preferred GitHub account

git config --global credential.https://github.com.username $GitUsername

if ($LASTEXITCODE -ne 0) {
    throw "Could not configure the preferred GitHub username."
}

Write-Host "Git Credential Manager configured." -ForegroundColor Green
Write-Host "Preferred GitHub account: $GitUsername" -ForegroundColor Green
Write-Host "Authentication will be reused after the first successful login."

# ============================================================
# 8. CONFIGURE GITHUB REMOTE
# ============================================================

$Remotes = @(git remote)

if ($LASTEXITCODE -ne 0) {
    throw "Unable to read Git remotes."
}

if ($Remotes -contains "origin") {

    git remote set-url origin $RepoUrl

}
else {

    git remote add origin $RepoUrl

}

if ($LASTEXITCODE -ne 0) {
    throw "GitHub remote configuration failed."
}

Write-Host "GitHub remote configured." -ForegroundColor Green

# ============================================================
# 9. UPLOAD WEBSITE FILES
# README MUST ALREADY EXIST
# ============================================================

if (!(Test-Path "README.md" -PathType Leaf)) {
    throw "README.md not found. Run Create-README.ps1 first."
}

Write-Host "`nPreparing website files..." -ForegroundColor Cyan

# Add root files, excluding local PowerShell and BAT scripts

$RootFiles = @(
    Get-ChildItem -File |
    Where-Object {
        $_.Name -notmatch '\.(ps1|bat)$'
    }
)

foreach ($File in $RootFiles) {

    git add -- $File.Name

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to stage $($File.Name)"
    }
}

# Add all top-level website folders except images

$WebsiteFolders = @(
    Get-ChildItem -Directory |
    Where-Object {
        $_.Name -ne $ComicRootName
    }
)

foreach ($Folder in $WebsiteFolders) {

    git add -- $Folder.Name

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to stage $($Folder.Name)"
    }
}

# Add non-comic resources inside images, such as images/site

$OtherImageFolders = @(
    Get-ChildItem -Path $ComicRoot -Directory |
    Where-Object {
        $_.Name -notmatch $Pattern
    }
)

foreach ($Folder in $OtherImageFolders) {

    $RelativePath = "$ComicRootName/$($Folder.Name)"

    git add -- $RelativePath

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to stage $RelativePath"
    }
}

# Check for staged changes

git diff --cached --quiet
$DiffExit = $LASTEXITCODE

if ($DiffExit -eq 1) {

    git commit -m "Add README and website files"

    if ($LASTEXITCODE -ne 0) {
        throw "Website commit failed."
    }

}
elseif ($DiffExit -eq 0) {

    Write-Host "Website files are already up to date."

}
else {

    throw "Unable to check staged website changes."

}

# Verify a local commit exists

git rev-parse --verify HEAD *> $null

if ($LASTEXITCODE -ne 0) {
    throw "No local Git commit exists. Website upload cannot continue."
}

# Push website files
# First authentication may open a browser or account-selection window.
# Complete login once. Git Credential Manager should reuse it afterward.

Write-Host "`nUploading website files..." -ForegroundColor Cyan

git push -u origin $Branch

if ($LASTEXITCODE -ne 0) {
    throw "Website push failed. Comic upload cancelled."
}

Write-Host "`nWebsite files uploaded successfully." -ForegroundColor Green

# ============================================================
# 10. UPLOAD COMICS IN SMALL BATCHES
# ============================================================

for ($i = 0; $i -lt $TotalComics; $i += $ChunkSize) {

    $BatchNumber = [int]($i / $ChunkSize) + 1

    $Batch = @(
        $ComicFolders |
        Select-Object -Skip $i -First $ChunkSize
    )

    $StartName = $Batch[0].Name
    $EndName = $Batch[-1].Name

    Write-Host "`n========================================" -ForegroundColor Yellow
    Write-Host "BATCH $BatchNumber OF $TotalBatches" -ForegroundColor Yellow
    Write-Host "$StartName TO $EndName" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow

    foreach ($Folder in $Batch) {

        $RelativePath = "$ComicRootName/$($Folder.Name)"

        Write-Host "Adding: $RelativePath" -ForegroundColor Cyan

        git add -- $RelativePath

        if ($LASTEXITCODE -ne 0) {
            throw "Failed to stage $RelativePath"
        }
    }

    # Check staged changes

    git diff --cached --quiet
    $DiffExit = $LASTEXITCODE

    if ($DiffExit -eq 1) {

        git commit -m "Upload comics $StartName to $EndName"

        if ($LASTEXITCODE -ne 0) {
            throw "Commit failed for batch $BatchNumber."
        }

        Write-Host "Pushing batch $BatchNumber..." -ForegroundColor Cyan

        git push origin $Branch

        if ($LASTEXITCODE -ne 0) {
            throw "Push failed for batch $BatchNumber. Stop and resolve the issue."
        }

        Write-Host "`nBatch $BatchNumber uploaded successfully." -ForegroundColor Green

    }
    elseif ($DiffExit -eq 0) {

        Write-Host "No changes in this batch. Skipping." -ForegroundColor DarkYellow

    }
    else {

        throw "Unable to check staged changes for batch $BatchNumber."

    }
}

# ============================================================
# 11. FINAL STATUS
# ============================================================

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "GITHUB UPLOAD PROCESS COMPLETED" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

Write-Host "Comic prefix        : $ComicPrefix"
Write-Host "First comic number  : $StartNumber"
Write-Host "Last comic number   : $EndNumber"
Write-Host "Total comic folders : $TotalComics"
Write-Host "Batch size          : $ChunkSize"
Write-Host "Total batches       : $TotalBatches"
Write-Host "GitHub account      : $GitUsername"

Write-Host "`nRepository: $RepoUrl" -ForegroundColor Cyan

git status

Write-Host "`nUpload process finished." -ForegroundColor Green