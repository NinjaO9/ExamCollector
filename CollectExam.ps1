$ErrorActionPreference = "Stop"

$SubmissionRoot = Join-Path $PSScriptRoot "LabFinals"

<# 
Bare minimum stuff for being able to run the sln/x.
Tbh, if we only got the .c or .h files we would probably be fine,
just use gcc or smth.

For those of you reading this, if there is a file format I am missing here
PLEASE let me know so I (or you can) edit this list.
#>
$AllowedFiles = @( 
    "*.sln",
    "*.slnx",
    "*.vcxproj",
    "*.vcxproj.filters",
    "*.c",
    "*.cpp",
    "*.h",
    "*.hpp",
    "*.txt"
)

# Discriminator to diff each student's submission
function Get-Distriminator
{
    $id = (Read-Host "Enter a discriminator (ID/Name/etc.)").Trim()

    if ($id -notmatch '^[a-zA-Z0-9_-]+$') # Checking for safe dir name w regex
    {
        throw "Invalid distriminator."
    }

    return $id
}

# Generating the submission path based on the provided discrimator
function Get-SubmissionPath
{
    param([string]$Discriminator)

    $destination = Join-Path $SubmissionRoot $Discriminator

    if (Test-Path -LiteralPath $destination)
    {
        throw "Submission already exists for $Discriminator"
    }

    return $destination
}

# Dialog for picking the sln/x file of the submission
function Get-Solution
{
    Add-Type -AssemblyName System.Windows.Forms

    $dialog = New-Object System.Windows.Forms.OpenFileDialog

    $dialog.Title = "Select solution"
    $dialog.Filter = "Visual Studio Solutions (*.sln;*slnx)|*.sln;*slnx"
    $dialog.Multiselect = $false
    $dialog.CheckFileExists = $true

    try
    {
        if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK)
        {
            throw "Canceled."
        }
        return $dialog.FileName
    }
    finally
    {
        $dialog.Dispose()
    }
}

# Copies over the files at the submission source, to the desination.
function Copy-Submission
{
    param([string]$Source, [string]$Destination)

    Write-Host "Collecting submission..." -ForegroundColor Cyan # Adding some *spice*. Que Caliente, as they say

    # Flags to help specifiy copy details. (subdir, retries, wait btwn retries, excl junctions, don't go in .vs/)
    & robocopy $Source $Destination @AllowedFiles `
        /S /R:1 /W:1 /XJ /XD .vs `
        /NJH /NJS /NDL /NFL /NP | Out-Null # Prevent random ahh outputs to terminal

    if ($LASTEXITCODE -ge 8)
    {
        throw "File transfer failed."
    }

    Write-Host "[OK] Transfer completed." -ForegroundColor Green
}

function Remove-Submission
{
    param([string]$Source)

    Write-Host "`nWARNING: ALL files and subdirectories will be deleted. (This includes files that were not collected!)" -ForegroundColor Yellow
    Write-Host "`nPlease confirm that this directory contains ONLY exam-related content." -ForegroundColor Yellow
    Write-Host "(No worries, if you feel uncomfortable using this script to handle deletion, then you can close it now and delete manually)."
    Write-Host "`nDirectory:"
    Write-Host $Source
    $confirm = Read-Host "`nDelete the above directory? (Y/N)"

    if ($confirm -ne "Y" -and $confirm -ne "y")
    {
        $confirm = Read-Host "`nWould you like to place the directory into the recycling bin for manual review? (Y/N)"
        if ($confirm -ne "Y" -and $confirm -ne "y")
        {
            Write-Host "[INFO] Original submission preserved."
            return
        }
        
        Add-Type -AssemblyName Microsoft.VisualBasic

        [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory(
            $Source,
            [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
            [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
        )

        Write-Host "[OK] Content at $Source has been moved to the Recycling Bin. Please manually delete the contents." -ForegroundColor Green

        return
    }

    Remove-Item -LiteralPath $Source -Recurse -Force

    Write-Host "[OK] Content at $Source has successfully been deleted." -ForegroundColor Green 
}

function Main
{
    try
    {
        $discriminator = Get-Distriminator
        $solution = Get-Solution
        $source = Split-Path -Parent $solution

        $destination = Get-SubmissionPath -Discriminator $discriminator

        Copy-Submission -Source $source -Destination $destination

        Write-Host "[OK] Collection complete. Please check $destination to confirm." -ForegroundColor Green

        Remove-Submission -Source $source
    }
    catch
    {
        Write-Host "[ERROR] $_" -ForegroundColor Red
        exit 1
    }
}

Main