<#######################################################################################################################                                                                        
Contributers: asdstevenc                                                                                        
Last Modified: December 02, 2025                                                                                       

Description:




Required variables to specify:
All variables in the "Variables" section, before function declaration and script start.
If running with Package Factory, leave $program_name as is. The pipeline will change the input automatically.
########################################################################################################################>


# Variables:
$program_name = "PROGRAMNAME"
$install_location = "INSTALLLOCATION"
$shortcutFilePath = "C:\Users\Public\Desktop"
$shortcutName = "SHORTCUT.lnk"


# Functions:
#######################################
# Tests if shortcut exists & creates if not.
# Input Variables:
#   $shortcutName = "SHORTCUTNAME.lnk" - Shortcut name with .lnk extension.
#   $shortcutFilePath = "C:\Users\Public\Desktop" - Location to shortcut.
#   $shotcutTargetPath = "C:\File\Path\Here\FILE.ext" - Shortcut target path including file extension.
# Outputs:
#   $Result_shortcutCreate - Can be sent to a Write-Output at main script end.
#######################################
Function CreateShortcut{
    if(!(Test-Path "$shortcutFilePath\$shortcutName.lnk")){
        try {
            $WshShell = New-Object -COMObject WScript.Shell
            $Shortcut = $WshShell.CreateShortcut("$shortcutFilePath\$shortcutName")
            $Shortcut.TargetPath = $shotcutTargetPath
            $Shortcut.Save()
        }
        catch {
		    $Result_shortcutCreate = "[ERROR] Shortcut creation failed."
        }
        $Result_shortcutCreate = "[SUCCESS] Shortcut created."
    }
    else {
        $Result_shortcutCreate = "[NO ACTION] Shortcut already exists."
    }
    Write-Output "$Result_shortcutCreate"
}
# Script start:

if(!(Test-Path $install_location)){
	New-Item -Path $install_location -ItemType Directory
}
Copy-Item -Path "$($dirFiles)\$program_name" -Destination "$install_location"

$shotcutTargetPath = "$install_location\$program_name"
CreateShortcut