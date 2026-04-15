# ============== METADATA ===========================================
# Script: StudentLoginName.py
# Author: Abe Luteijn
# Username: a25abelu
# Course: Script Programming. IT430G (Spring 2026)
# Assignment: Mandatory Assignment - Python 
# Last Updated: 2026-04-15
# ===================================================================

import datetime
import string
import unicodedata

# Hard-coded set of offensive five-letter sequences to be avoided in account names
OFFENSIVE_WORDS = {
    'idiot', 'annbj', 'jimha', 'susbe', 'ingfr', 'marpe', 'marsa', 'cecho'
}

def clean_name_part(name_string):
    """
    Clean and format a part of a student's name for account generation.

    This function removes spaces and hyphens, and normalizes the string, 
    converting non-ASCII letters to their ASCII base form.
    Finally, it converts the string to lowercase.

    Args:
        name_string (str): The raw first or last name string.

    Returns:
        str: The cleaned, ASCII-only, lowercase string.
    """
    # Remove spaces and hyphens from the name
    cleaned = name_string.replace(" ", "").replace("-", "")
    
    # This separates characters from their diacritics (e.g., 'ö' becomes 'o' + '¨').
    # Then we encode to ASCII, ignoring characters that cannot be converted (the diacritics),
    # and decode back to a standard string.
    # ref: https://www.geeksforgeeks.org/python/working-with-unicode-in-python/
    cleaned = unicodedata.normalize('NFKD', cleaned).encode('ascii', 'ignore').decode('ascii')
    
    # Convert the resulting string to lowercase
    return cleaned.lower()

def generate_base_suffix(first_name, last_name):
    """
    Generate the five-letter base suffix for an account name.

    The suffix consists of the first three letters of the first name and the
    first two letters of the last name. If either name is too short, it is
    padded with the character 'x'. If the resulting five-letter combination
    is on the offensive words list, the final character is altered.

    Args:
        first_name (str): The student's first name.
        last_name (str): The student's last name.

    Returns:
        str: A five-letter string to be used as the account suffix.
    """
    # Clean both name parts
    first_clean = clean_name_part(first_name)
    last_clean = clean_name_part(last_name)
    
    # If the first name is shorter than 3 characters, or the last name is shorter
    # Than 2 characters, we pad the string by appending 'x's before slicing.
    # This guarantees we always have enough characters to extract.
    first_part = (first_clean + "xxx")[:3]
    last_part = (last_clean + "xx")[:2]
    
    # Combine to form the 5-letter suffix
    # e.g. Luteijn, Abe -> abelu
    # e.g. Köhln, Bo -> boxko
    suffix = first_part + last_part
    
    # Check if the generated 5-letter suffix matches any offensive words.
    # e.g. Otterman, Idia -> idiot
    # If it does, we replace the last character with 'x'. If the last character
    # e.g. Otterman, Idia -> idiox
    # is already 'x', we use 'y' instead to ensure it changes. This keeps the
    # login name highly similar to the original generation while breaking the bad word.
    if suffix in OFFENSIVE_WORDS:
        safe_char = 'y' if suffix[-1] == 'x' else 'x'
        # Get the whole suffix, minus the last character, and append the safe_char
        suffix = suffix[:-1] + safe_char

        
    return suffix

def load_existing_accounts(filepath):
    """
    Load existing account names from a text file into a set.

    Args:
        filepath (str): The path to the text file containing existing accounts.

    Returns:
        set: A collection of existing account name strings.
    """
    # Using a set, because set cannot have duplicates
    accounts = set()
    try:
        # Read the file with UTF-8 encoding
        with open(filepath, 'r', encoding='utf-8') as file:
            for line in file:
                # Remove surrounding whitespace and newline characters
                account = line.strip()
                if account:
                    accounts.add(account)
    except FileNotFoundError:
        # If the file does not exist, print a warning but return an empty set
        # so the script can still process the new students.
        print(f"Warning: The file '{filepath}' was not found. Starting with an empty database")
        
    return accounts

def process_students(new_students_file, existing_accounts_file):
    """
    Read new students, generate unique accounts, and print the mappings.

    This function coordinates the entire process: reading existing accounts,
    determining the current year, parsing the new students file line by line,
    resolving any conflicts using a prefix letter, and outputting the result.

    Args:
        new_students_file (str): Path to the list of new students.
        existing_accounts_file (str): Path to the existing accounts database.
    """
    # Load existing accounts to prevent duplicate logins
    existing_accounts = load_existing_accounts(existing_accounts_file)
    
    # Get the last two digits of the current year using the datetime module
    # In 2026, this will return the string "26"
    current_year_str = datetime.datetime.now().strftime("%y")
    
    try:
        # Open the new students file with UTF-8 encoding
        with open(new_students_file, 'r', encoding='utf-8') as file:
            for line in file:
                # Ignore empty lines or lines with only whitespace
                line = line.strip()
                if not line:
                    continue
                
                # Names are formatted as "Last Name, First Name"
                # Split at the first comma to separate them
                if "," in line:
                    last_name, first_name = line.split(",", 1)
                    
                    # Strip any surrounding whitespace from the extracted names
                    last_name = last_name.strip()
                    first_name = first_name.strip()
                    
                    # Reconstruct the human-readable name for output printing
                    full_name = f"{fist_name} {last_name}"
                    
                    # Generate the safe 5-letter suffix for this student
                    suffix = generate_base_suffix(first_name, last_name)
                    
                    # Generate a unique login using the conflict resolution letter
                    # Loop through letters 'a' to 'z'
                    for prefix in string.ascii_lowercase:
                        # Construct the potential 8-character login name
                        login = f"{prefix}{current_year_str}{suffix}"
                        
                        # Check if the generated login is available
                        if login not in existing_accounts:
                            # Mark this login as taken for subsequent students in the same batch
                            existing_accounts.add(login)
                            
                            # Output the successful mapping
                            print(f"{full_name} -> {login}")
                            break
                    else:
                        # This executes only if the loop finishes without breaking 
                        # (all 26 letters were taken, which is unlikely)
                        print(f"Error: Unable to generate a unique login for {full_name}")
                        
    except FileNotFoundError:
        print(f"Error: The file '{new_students_file}' was not found.")

# Entry point of the script
if __name__ == "__main__":
    # Define the file names as specified in the assignment
    NEW_STUDENTS_TXT = "./data/newstudents.txt"
    EXISTING_ACCOUNTS_TXT = "./data/existingaccounts.txt"
    
    # Execute the main processing function
    process_students(NEW_STUDENTS_TXT, EXISTING_ACCOUNTS_TXT)
