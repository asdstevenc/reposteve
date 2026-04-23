#region Script Header
<########################################################################################################################
Script:   Adobe Uninstall Script
Author:   asdstevenc
Version:  1.3.0, January 14, 2026
This script is created to uninstall Adobe apps which are superseded by newer versions
This script runs AdobeUninstaller, made by Adobe.


For more information on AdobeUninstaller:
https://helpx.adobe.com/ie/enterprise/using/uninstall-creative-cloud-products.html

########################################################################################################################>

<#
Changelog:
1.3.0 (January 14, 2026)
    - Final check for lingering macOS structuring. Changed any found.
    - Added some extra comments to partition sections out more clearly.
    - Added region functionality to script for easier development.
1.2.0 (January 13, 2026)
    - Change variable for uninstall tool to adobe_xml_raw as it is processed down the line.
    - Changed section 3 to use table from XML file instead of XML file itself.
    - Formatting changes to variable declaration and use.
    - Swapped from $VAR2 = "$VAR1.cond" to $VAR2 = $($VAR1.cond) to properly process variables between other variables.
    - Added dup_count variable for tracking.
1.0.0 (December 08, 2025)
    - Conversion of script from Bash to Powershell.
#>
#endRegion

########################## MAIN VARIABLE DECLARATION  #######################################
#region Main Variables
$StopWatch = [system.diagnostics.stopwatch]::StartNew() #Calls stopwatch function in Powershell to measure script runtime.
#endRegion

##########################  Section 1: Get or Verify Content  #######################################
#region Section 1
# Downloads file from server and makes it executable.
# Required variables to get this section to work:
$program = "AdobeUninstaller.exe"
$download_source = "http://SERVER/Adobe/AdobeUninstallTool/"
$save_location = "C:\Program Files\Adobe"
$expected_hash = "692A05A2828F69D9B4CD3309ADC816151E82385CD4E531D0516550BA614CE5CA" #Hash of AdobeUninstaller. Verify download integrity, but also used as "version control" in the event of an update.

#######################################
# Downloads content from a specified server and checks for file integrity.
# Specifiy the following variables for function to work:
#   download_source - Server URL or IP.
#   save_location - Where the program should be saved.
#   expected_hash - Hash value of program from server.
#   program - Name of program including file extensions.
# Outputs:
#   None. File is saved to $save_location. 
#   Note: program name will be carried over from server, so be sure $program variable matches file name.
#######################################

Function download_content{
    Invoke-WebRequest "$download_source\$program" -OutFile "$save_location\$program"
    $file = (Get-FileHash -Path "$save_location\$program")
    if ($file.Hash -ne "$expected_hash"){
        Write-Output "Downloaded file integrity failed."
        Remove-Item -Path "$save_location/$program"
        exit 1
    }
}

if (!(Test-Path -Path "$save_location\$program")){
    download_content
    $result = "downloaded"
}
elseif ((Get-FileHash -Path "$save_location\$program" | Select-Object -ExpandProperty Hash) -ne "$expected_hash") {
    Remove-Item -Path "$save_location/$program"
    download_content
    $result = "replaced due to hash mismatch"
}
else {
    $result = "already present on system"
}

Write-Output "$program was $result"
#endRegion

##########################  Section 2: Adobe Product List  #######################################
#region Section 2
# Gathers list of Adobe products installed on computer.
# Required variables to get this section to work:
$adobe_uninstaller = "$save_location\$program"
$format = "XML" #"XML" or "TABLE"

## Section start
$adobe_xml_raw = (& $adobe_uninstaller --list --format=$format)

Try {
[xml]$adobe_xml_processed = $adobe_xml_raw.Replace("AdobeUninstaller exiting with Return Code (0)", "")
}
Catch {
    Write-Error "XML file input failure."
    exit 1
}
#endRegion

##########################  Section 3: Adobe List Processing  #######################################
#region Section 3
# This section uses a ForEach loop that parses each product for a duplicate. To accomplish this, it saves the last-reviewed SAPCode and BaseVersion. 
# Once it detects a duplicate, it checks to see which one is the lower version and adds that to $working_list in the formatting required for Adobe Uninstall Tool.

# Required variables to get this section to work:
$products = $($adobe_xml_processed.UninstallXML.UninstallInfo.Products.Product)

## Section start

#These variables are created unassigned to ensure they are empty before ForEach loop runs.
$products_result = ""
$working_list = ""
$dup_count = 0

if ( ! "$products" ) {
    Write-Output "No Adobe products found"
    exit 0
}

Write-Output "Finding duplicate Adobe products..."

ForEach ($product in $products) {
    IF ( $product.SAPCode -eq $last_SAPCode -and $product.BaseVersion -gt $last_baseversion ) {
            Write-Output "(Duplicate): $($product.SAPCode) - $last_baseversion"
            $working_list += "$($product.SAPCode)#$($last_baseversion),"
            $last_baseversion = $($product.BaseVersion)
            $dup_count ++
    }
    ElseIF ( $product.SAPCode -eq $last_SAPCode -and $product.BaseVersion -lt $last_baseversion ) {
            Write-Output "(Duplicate): $($product.SAPCode) - $($product.BaseVersion)"
            $working_list += "$($product.SAPCode)#$($product.BaseVersion),"
            $last_baseversion = $($product.BaseVersion)
            $dup_count ++
    }
    ElseIF ( $product.SAPCode -ne $last_SAPCode ) {
            $last_SAPCode = $($product.SAPCode)
            $last_baseversion = $($product.BaseVersion)
    }
    Start-Sleep -Milliseconds 500
}
$products_result = $working_list.TrimEnd(",")
Write-Output "Duplicate products found: $dup_count"
#endRegion

##########################  Section 4: Adobe Product Uninstall  #######################################
#region Section 4
# Uninstalls a list of Adobe products when given a list formatted in SAPCode#ProductVersion as comma separated.
# For more information on Adobe Uninstall Tool, refer to Adobe's help guide below:
# https://helpx.adobe.com/ie/enterprise/using/uninstall-creative-cloud-products.html

# Required variables to get this section to work:
#adobe_uninstaller - Variable set in Section 2.
$uninstall_list = $products_result # Uninstall list should be provided in the format required for Uninstall Tool. It should look like "PHSP#20.1,ILST#26.4"

## Section start
if ( ! "$uninstall_list" ) {
    Write-Output "No duplicate Adobe products found"
    exit 0
}

Write-Output "Uninstalling duplicate Adobe products..."
& "$adobe_uninstaller" --products="$uninstall_list"
#endRegion

##########################  END OF SCRIPT  #######################################
#region Script End

$StopWatch.Stop()
Write-Output "--------------------------------------------------------
Script Complete.
Script finished in $($StopWatch.Elapsed.TotalSeconds) seconds.
--------------------------------------------------------"
#endRegion

exit 0