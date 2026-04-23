#region Script header
<#######################################################################################################################
Script:   Remove User Installed Programs
Author:   asdstevenc
Version:  1.0, January 23, 2026
This script uninstalls a specified user-installed package.

It was made due to irronious installs of a MS Store app via downloading an install exe, 
which did not require elevated access to install.

It will find the app, uninstall it, and optionally, delete the install exe as well.
It is not meant to solve the issue of users being allowed to install unauthorized programs, only remediate.

########################################################################################################################

Changelog:
1.0 (January 23, 2026)
    - Script creation.
#>
#endregion

#region Script Start

#Script variables.
$productname = "*PRODUCTNAME*" #Name of product to be removed.
$hostname = $(hostname)
$installer = "INSTALLERNAME.exe" #Optional: Specify installer name to also delete from user files.
$process = "pro.cess" #Optional: Name of process in the system, to kill it before uninstall.
$StopWatch =  [system.diagnostics.stopwatch]::StartNew() #Calls stopwatch function in Powershell to measure script runtime.
$UserApp = Get-AppxPackage $productname -AllUsers

If ( Get-Process -Name "$process" -ErrorAction SilentlyContinue ) {
    try {
        Stop-Process -Name $process -Force
    }
    catch {
        Write-Output "Failed to stop process on $hostname"
        $StopWatch.Stop()
        Write-Output "Script finished in $($StopWatch.Elapsed.TotalSeconds) seconds."
        exit 1
    }
    Write-Output "Stopped process on $hostname"
}


If ( $UserApp ) {
    Write-Output "App detected on $hostname"

    try {
        Remove-AppPackage -Package $UserApp -AllUsers
        # TODO(asdstevenc.): I think this can be made into a do while loop where it checks every x seconds if the app is uninstalled until it is uninstalled or a timeout happens, as this seems to sometimes still detect the app because it needs longer than 30s.
        Start-Sleep -Seconds 30
        $UserApp = Get-AppxPackage $productname -AllUsers
        If ( $UserApp ) {
            Write-Output "App still present."
        } 
        Else {
            Write-Output "App no longer detected on $hostname"
        }
    }
    catch {
        Write-Output "Failed to uninstall on $hostname"
        $StopWatch.Stop()
        Write-Output "Script finished in $($StopWatch.Elapsed.TotalSeconds) seconds."
        exit 1
    }
} 
Else {
    Write-Output "App not detected on $hostname"
}



$userlist = $(Get-Childitem C:\Users\)

Foreach ($user in $userlist) {
	If (Test-Path "C:\Users\$user\Downloads\$installer") {
		Write-Output "Found $installer on account $user"
		try {
			Remove-Item -Force "C:\Users\$user\Downloads\$installer"
		}
		catch {
			Write-Output "Cannot remove $installer"
		}
	}
}

#endregion