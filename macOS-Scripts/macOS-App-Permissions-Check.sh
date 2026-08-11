#!/bin/bash

########################################################################################################################
# Script:   macOS App Permissions Check
# Author:   asdstevenc
# Version:  1.0, August 10, 2026
# This script is created to test a given app for specific permissions on macOS.
# It uses SQLite3 to access macOS's TCC database, which is the database where macOS permissions are stored.
#
#
# Documentation on SQLite3:
# https://sqlite.org/lang.html
#
########################################################################################################################


# Changelog:
#   1.0 (August 10, 2026)
#       - Script creation.


########################## MAIN VARIABLE DECLARATION #######################################




########################## Section 1: Query macOS TCC for permissions check #######################################
# Gathers permissions info for each provided app and service.
# Required variables to get this section to work:

# The location of the TCC database. There is the system one and the user one, located in ~/Library/Application\ Support/com.apple.TCC/TCC.db.
# Unless you know you need to query the user database, do not change this. Script has not been developed for user TCC database, and is not supported.
dataBase="/Library/Application Support/com.apple.TCC/TCC.db"

# App bundle ID in rDNS format. To add more, add "or" after the first app, followed by next app in the same format.
# Uses both quote types as it needs to pass along quotes to sqlite3 to be a properly formatted query.
apps='
    (client = "###APPNAMEHERE###")
    
'

# Services access needed. Same format as $apps.
# To get list of services, run sqlite3  "$dataBase" 'SELECT DISTINCT service from access'
services='
    (service = "###SERVICE1###") or
    (service = ""###SERVICE2###"")
'

#SQL query to send to sqlite3. Change as needed.
query="
    SELECT client, service, auth_value
    FROM access
    WHERE ($apps) AND ($services);
"

# Section start.

sqlResult=$(sqlite3 -readonly "$dataBase" "$query") # Set as read-only to prevent accidential modification of database.
read -a sqlArray <<< $sqlResult

########################## Section 2: Process TCC results into readable text #######################################
# Takse output from TCC database query and formats back into human readable text.
# Required variables to get this section to work:
# sqlArray=() # Already set in section 1.


# Section start.

# Currently unused. Translates database service to name used in System Preferences.
servicePermissions=(
    [kTCCServiceEndpointSecurityClient]='Endpoint Security'
    [kTCCServiceListenEvent]='Input Monitoring'
    [kTCCServicePostEvent]='Post Event'
    [kTCCServiceSystemPolicyAllFiles]='Full Disk Access'
	[kTCCServiceScreenCapture]='Screen Recording'
	[kTCCServiceRemoteDesktop]='Remote Desktop'

)

for result in ${!sqlArray[@]}; do    
    read -a appPermissions <<< $(printf "%s" "${sqlArray["$result"]}" | awk -F"|" '{print $1,$2,$3}')

    # If auth_vale is 2 or 0 translate as permitted or disabled respectively. Otherwise, display raw auth_value output.
    if [[ ${appPermissions[2]} = 2 ]]; then
        permStatus="PERMITTED"
    elif [[ ${appPermissions[2]} = 0 ]]; then
        permStatus="DENIED"
    else
        permStatus="${appPermissions[2]}"
    fi

    printf "%s %s for: %s\n" "${appPermissions[0]}" "$permStatus" "${appPermissions[1]}"

done

exit 0