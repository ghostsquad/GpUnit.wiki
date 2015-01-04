$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 'Latest'
$here = Split-Path $MyInvocation.MyCommand.Path -Parent
$rootSideBarPath = Join-PAth $here '_Sidebar.md'
$RootSideBarLines = [System.IO.File]::ReadAllLines($rootSideBarPath)

#$NewSideBarLines = @()

for($i = 0; $i -lt $RootSideBarLines.Count; $i++) {
    $line = $RootSideBarLines[$i]
    #$NewSideBarLines += $line
    if($line -match '.*\[\[(.*)\]\].*') {
        $folderNamePretty = $matches[1]
        $foldername = $folderNamePretty.toLower() -replace ' ','-'
        $fullFolderPath = Join-Path $here $foldername
        if((Test-Path $fullFolderPath)) {
            $exclusionList = "$foldername.md",'_Sidebar.md'
            if($folderName -eq 'help-topics') {
                $exclusionList += 'glossary.md', 'release-notes.md', 'Frequently-Asked-Questions.md'
            }
            $sideBarFileName = Join-Path $fullFolderPath '_Sidebar.md'
            Write-Host "Generating Sidebar $sideBarFileName"
            #$SubFolderSidebarText = [string]::Join("`n", $NewSideBarLines)
            $SubFolderSidebarText = "[_Home_](Home) > [**$folderNamePretty**]($foldername)`n`n"
            $subArticleFiles = gci $fullFolderPath -Exclude $exclusionList

            foreach($subArticleFile in $subArticleFiles) {
                $articleName = ($subArticleFile.Name -Replace '-', ' ') -Replace '.md', ''
                #this is probably not needed if files are named properly
                #$articleName = (Get-Culture).TextInfo.ToTitleCase($articleName.ToLower())
                $SubFolderSidebarText += "`n* [[$articleName]]"
            }

            #if($i + 1 -lt $RootSideBarLines.Count) {
            #    $SubFolderSidebarText += "`n"
            #    #Write-Host "i : $i"
            #    #Write-Host "rootsidebarlinescount - 1 : $($RootSideBarLines.Count - 1)"
            #    $SubFolderSidebarText += [string]::Join("`n",($RootSideBarLines[($i+1)..($RootSideBarLines.Count - 1)]))
            #}

            [System.IO.File]::WriteAllText($sideBarFileName, $SubFolderSidebarText)
        }
    }
}