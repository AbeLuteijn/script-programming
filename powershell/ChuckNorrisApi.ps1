# ============== METADATA ===========================================
# Script: ChuckNorrisApi.ps1
# Author: Abe Luteijn
# Username: a25abelu
# Course: Script Programming. IT430G (Spring 2026)
# Assignment: Mandatory Assignment - PowerShell
# Last Updated: 2026-04-15
# ===================================================================
<#
    .SYNOPSIS
    Retrieves a random Chuck Norris joke, censors bad words, and appends it to a database (text file).

    .DESCRIPTION
    Fetches a joke from the Chuck Norris API and filters any words that appear in the defined
    FILTER_LIST, replacing them with '*****' regardless of the original word's length.
    Successful jokes are appended to 'jokes.txt' (created if it does not exist).
    Any API errors are appended to 'jokes.log' (created if it does not exist), and the
    script exits with code 1 to signal failure.

    .EXAMPLE
    .\ChuckNorrisApi.ps1
    (linux: pwsh ./ChuckNorrisApi.ps1)
    Output: jokes.txt is created or appended with a new censored joke.

    .EXAMPLE
    .\ChuckNorrisApi.ps1  (with no internet access)
    (linux: pwsh ./ChuckNorrisApi.ps1)
    Output: jokes.log is created or appended with a timestamped error message, exit code 1.
#>


$JOKES_FILE   = "./jokes.txt"
$LOG_FILE     = "./jokes.log"
$API_ENDPOINT = "https://api.chucknorris.io/jokes/random"
$FILTER_LIST  = @("kill", "death", "gun")


function Get-Timestamp {
    # Returns the current date and time as a formatted string.
    return Get-Date -Format "yyyy-MM-dd HH:mm:ss"
}

function Write-JokeLog {
    # Appends a timestamped error message to the log file.
    # Parameter: The error message to log.
    param (
        [Parameter(Mandatory)]
        [string]$ErrorMessage
    )

    $logEntry = "[$(Get-Timestamp)] $ErrorMessage"
    # If the file does not exist, the file will be created by this CMDlet
    Add-Content -Path $LOG_FILE -Value $logEntry
}

function Invoke-JokeRequest {
    #Fetches a random Chuck Norris joke from the API.
    $response = Invoke-RestMethod -Uri $API_ENDPOINT -ErrorAction Stop

    # Returns the raw joke object returned by the API, or $null on failure.
    return $response
}

function Invoke-CensorJoke {
    # Censors any words in the joke that appear in the filter list.

    # JokeText: The raw joke string to censor.
    # FilterList: An array of words to replace with '*****'.
    param (
        [Parameter(Mandatory)]
        [string]$JokeText,

        [Parameter(Mandatory)]
        [string[]]$FilterList
    )

    # Split the joke string on spaces and loop over each word
    $censoredWords = $JokeText -split " " | ForEach-Object {
        # Grab the current word
        $currentWord = $_
        $isBadWord = $false

        # Loop over each word in the filter word list
        foreach ($filteredWord in $FilterList) {
            # If the word matches, mark it as a bad word and break out of the filterlist loop
            if ($currentWord -imatch $filteredWord) {
                $isBadWord = $true
                break
            }
        }

        # Replace the badword with ***** if it was bad, else just add the word to the censoredWords
        if ($isBadWord) { "*****" } else { $currentWord }
    }

    # Returns the censored joke string.
    return $censoredWords -join " "
}

function Save-Joke {
    # Appends a censored joke with a timestamp to the jokes file.
    # The censored joke string to save.
    param (
        [Parameter(Mandatory)]
        [string]$CensoredJoke
    )

    $jokeEntry = "[$(Get-Timestamp)]`n$CensoredJoke`n-----"
    Add-Content -Path $JOKES_FILE -Value $jokeEntry
}

# Invoking the methods
try {
    $jokeResponse  = Invoke-JokeRequest
    $censoredJoke  = Invoke-CensorJoke -JokeText $jokeResponse.value -FilterList $FILTER_LIST
    Save-Joke -CensoredJoke $censoredJoke
}
catch {
    Write-JokeLog -ErrorMessage $_.Exception.Message
    exit 1
}
