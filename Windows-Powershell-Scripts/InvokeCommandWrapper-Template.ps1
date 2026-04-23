#region Script header
<#######################################################################################################################
Script:   Powershell Invoke-Command Wrapper
Author(s):   asdstevenc

This is a wrapper to send an Invoke-Command cmdlet to remote computers. 
It is built so the Invoke-Command only runs if the computer is online, preventing waiting for Invoke-Command to timeout on an inaccessable remote machine.
It can also perform other pre/post-command functions as needed. Just add anything before and/or after the ForEach.


########################################################################################################################>
#endregion

#Change this list to your list of computers.
$Computers = "COMPUTER1",
"COMPUTER2",
"COMPUTER3"

#region Script Wrapper Start

ForEach ($Computer in $Computers) {
    If (Test-Connection -ComputerName $Computer -Count 1 -Quiet) {
        Write-Host "[" -NoNewLine; Write-Host "Online" -ForegroundColor green -NoNewLine; Write-Host "]:  " -NoNewLine; Write-Output "$Computer"
        Invoke-Command -Computer $Computer -ScriptBlock {

#endregion

#region Script



#YOUR SCRIPT HERE



#endregion

#region Script Wrapper End

            }
    }
    Else {
            Write-Host "[" -NoNewLine; Write-Host "Offline" -ForegroundColor red -NoNewLine; Write-Host "]:  " -NoNewLine; Write-Output "$Computer"
    }
}
#endregion