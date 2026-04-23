#!/bin/bash

########################################################################################################################
# Script:   Adobe Uninstall Script
# Author:   asdstevenc
# Version:  1.0.1, April 23, 2026
# This script is created to uninstall Adobe apps which are superseded by newer versions
# This script runs AdobeUninstaller, made by Adobe.
#
#
# For more information on AdobeUninstaller:
# https://helpx.adobe.com/ie/enterprise/using/uninstall-creative-cloud-products.html
#
########################################################################################################################


# ToDo:
#
#       - May need a timeout function in the event AdobeUninstaller gets stuck.
#
# Changelog:
#
#   1.0.1 (April 23, 2026)
#       - Changed using ": ' ' " for multi-line comments, as it is not a comment format.
#   1.0.0 (December 02, 2025)
#       - Cut two printf/echo dialogues used for tracking of script during testing. No longer needed, but can be reenabled if needed.
#       - Confirmed behavior works
#       - Changed curl formatting to use $download_source/$program. Users of this script should ensure the $program variable specifies the full filename (inc. extensions).
#       - Removed pre 1.0.0 changelog information. For this history please refer to a prior version.
#

########################## MAIN VARIABLE DECLARATION  #######################################
SECONDS=0 #Bash variable used to count seconds since the shell or script started. Used here for tracking runtime.

##########################  Section 1: Get or Verify Content  #######################################
# Downloads file from server and makes it executable.
# Required variables to get this section to work:
program="AdobeUninstaller"
$download_source = "http://SERVER/Adobe/AdobeUninstallTool/"
save_location="/usr/local/bin"
expected_hash="91d6eceb5ea91b6d769d5f34854b0972519ff3e9752c450a04d4fa1c39847023" #Hash of AdobeUninstaller. Verify download integrity, but also used as "version control" in the event of an update.

#printf "Verifying or downloading %s...\n" "$program"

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

download_content() {
    curl -OLs "$download_source/$program" --output-dir "$save_location"
    file_hash=$(shasum -a 256 $save_location/$program | awk '{print $1}')
    if [ "$file_hash" != "$expected_hash" ]; then
        echo "Downloaded file integrity failed."
        rm "$save_location/$program"
        exit 1
    fi
}

if [ ! -f "$save_location/$program" ]; then
    download_content
    result="downloaded"
elif [ "$(shasum -a 256 "$save_location/$program" | awk '{print $1}')" != "$expected_hash" ]; then
    rm "$save_location/$program"
    download_content
    result="replaced due to hash mismatch"
else
    result="already present on system"
fi

printf "%s was %s. Continuing...\n" "$program" "$result"

##########################  Section 2: Adobe Product List  #######################################
# Gathers list of Adobe products installed on computer.
# Required variables to get this section to work:
adobe_uninstaller="$save_location/$program"
format="XML" #"XML" or "TABLE"

if [ ! -x "$adobe_uninstaller" ]; then
    #echo "Making Adobe Uninstaller executable..."
    chmod +x "$adobe_uninstaller" 
fi
adobe_xml="$(sudo "$adobe_uninstaller" --list --format=$format)" 

##########################  Section 3: Adobe List Processing  #######################################
# This section uses a do loop. It parses each XML element and looks for one which does not have a child element. The element being searched is $ENTITY. Elements with content which is not a child element has its content saved as $CONTENT.
# With this script's function, the do while loop is looking for Adobe SAPCodes. When $ENTITY matches SAPCode, it saves $CONTENT to the $sap_code variable for reference in the next comparison.
# When the next instance of a SAPCode occurs, it is compared to $sap_code. If the SAPCodes match, the $preexisting_sapcode variable is marked true. If not, it is marked as "FALSE". Baseversions found while FALSE are saved to $base_version.
# Once $preexisting_sapcode is "TRUE" and it is on the next $ENTITY matching BaseVersion, it then checks if $CONTENT is lower or greater than $base_version. Records to STDOUT the SAPCode and version of the lower duplicate. Reset $preexisting_sapcode to FALSE and move on.
xml_file="$adobe_xml"

#######################################
# Function to assist with parsing XML files.
# Changes IFS to look for the opening and closing "<>" in XML elements.
# Credit & Information:(https://stackoverflow.com/questions/893585/how-to-parse-xml-in-bash#7052168)
#######################################
read_dom () { 
    local IFS=\>
    read -r -d \< ENTITY CONTENT
}


xml_output="$(printf %s "$xml_file" | while read_dom;
do
    if [[ "$ENTITY" = "SAPCode" && "$sap_code" = "$CONTENT" ]]; then
            preexisting_sapcode="TRUE"
    elif [[ "$ENTITY" = "SAPCode" && "$sap_code" != "$CONTENT" ]]; then
            sap_code=$CONTENT
            preexisting_sapcode="FALSE"
    elif [[ "$ENTITY" = "BaseVersion" && "$preexisting_sapcode" = "FALSE" ]]; then
            base_version=$CONTENT
    elif [[ "$ENTITY" = "BaseVersion" && "$preexisting_sapcode" = "TRUE" && "$base_version" > "$CONTENT" ]]; then
            printf "%s#%s," "$sap_code" "$CONTENT"
            base_version=$CONTENT
    elif [[ "$ENTITY" = "BaseVersion" && "$preexisting_sapcode" = "TRUE"  && "$base_version" < "$CONTENT" ]]; then
            printf "%s#%s," "$sap_code" "$base_version"
            base_version=$CONTENT
    fi
done)"

if [[ ! "$xml_output" ]]; then
    echo "No duplicate Adobe products found"
    exit 0
fi

##########################  Section 4: Adobe Product Uninstall  #######################################
# Uninstalls a list of Adobe products when given a list formatted in SAPCode#ProductVersion as comma separated.
# For more information on Adobe Uninstall Tool, refer to Adobe's help guide below:
# https://helpx.adobe.com/ie/enterprise/using/uninstall-creative-cloud-products.html

#adobe_uninstaller - Variable set in Section 3.

uninstall_list=$(printf %s "${xml_output%?}" | tr -ds ' ' '\n')
#printf "%s\n" "$uninstall_list" #Allows checking to see if the output of $uninstall_list is correctly formatted.

sudo "$adobe_uninstaller" --products="$uninstall_list"

##########################  END OF SCRIPT  #######################################

printf "Script finished in %s seconds.\n" "$SECONDS"

exit 0