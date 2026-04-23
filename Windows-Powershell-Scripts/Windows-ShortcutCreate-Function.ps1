#Author(s):   asdstevenc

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