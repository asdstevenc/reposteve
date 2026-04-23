<#######################################################################################################################                                                                        
Contributers: asdstevenc                                                                                         
Last Modified: December 02, 2025                                                                                       

Description:
This script uninstalls a program by grabbing its uninstall string from Registry. 
This script is expected to be used in a Deploy-Application.ps1 powershell script which is part of Intune Package Factory.
If this script is not running as part of Intune Package Factory's Deploy-Application.ps1, please retool for your enviroment.

Required variables to specify:
$DisplayName variable, and any uninstall params (if needed).

########################################################################################################################>


#Variable Declaration
$DisplayName = "REGISTRY_KEY_DISPLAYNAME_HERE"

#Gets uninstall key by searching for DisplayName matching listed name.
$UninstallKey = Get-ChildItem -Path HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall, HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall | Get-ItemProperty | Where-Object {($_.DisplayName -Like $DisplayName)} | Select-Object -Property DisplayVersion, DisplayName, PSChildName, UninstallString | Sort-Object -Property DisplayName
$RegistryKeyName = $($RegistryRecord).PSChildName #Stores Registry key name into new variable for use later.
$exeUninstall = $($UninstallKey).UninstallString #Uninstall string gathered from registry. May need to directly specify location if it contains parameters instead of just the uninstaller filepath.
$exeUninstallParams = "" #Uninstall params used in uninstalling app.

#Uninstall start.

If (!$UninstallKey) { #If variable is empty for any reason, do not continue with unininstall.
	[int32]$mainExitCode = 1618 
	Write-Error "No uninstall string found"
	exit $mainExitCode 
}

try {
	Execute-Process -Path $exeUninstall -Parameters $exeUninstallParams -Wait #Starts uninstall program with uninstall parameters for this app.
}
catch {
	[int32]$mainExitCode = 1618 
	Write-Error -Message "[ERROR] Uninstall Failed for $RegistryKeyName."
	exit $mainExitCode
}