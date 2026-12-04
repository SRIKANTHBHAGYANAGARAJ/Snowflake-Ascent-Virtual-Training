import os
import subprocess
from dotenv import load_dotenv
import re

load_dotenv()

# Configure the repository URL and download path
DOWNLOAD_PATH = os.getenv("DOWNLOAD_PATH")
REPO_URL = os.getenv("REPO_URL")
# New variable for the GitHub Personal Access Token (PAT)
GITHUB_TOKEN = os.getenv("GITHUB_TOKEN")

def download_repo_files(repo_url, download_path, subdirectories, auto_detect=False):
    """
    Downloads specified subdirectories from a Git repository directly to the download path.
    If auto_detect is True, will first clone and detect standard directories.
    Handles authentication using a GitHub token if provided.
    """
    # 1. Modify the URL for authentication if a token is provided
    # The regex checks for a protocol and ensures a token isn't already embedded
    if GITHUB_TOKEN and not re.search(r'://.*?@', repo_url):
        # Assumes the URL is in the format 'https://github.com/owner/repo.git'
        protocol, path = repo_url.split('://', 1)
        authenticated_url = f"https://x-access-token:{GITHUB_TOKEN}@{path}"
        print("Using authenticated URL for cloning.")
        target_url = authenticated_url
    else:
        print("Downloading repository without credentials.")
        target_url = repo_url

    if not os.path.exists(download_path):
        os.makedirs(download_path)

    # Create a temporary directory for cloning
    temp_clone_dir = os.path.join(download_path, "temp_clone")
    
    # Clean up any existing temporary directory
    if os.path.exists(temp_clone_dir):
        print(f"Removing existing temporary directory: {temp_clone_dir}")
        subprocess.run(["rm", "-rf", temp_clone_dir], check=True)
    
    # Command to clone the repository to temporary directory
    sparse_checkout_command = [
        "git", "clone", "--no-checkout", "--depth=1", target_url, temp_clone_dir
    ]
    
    # Use a subprocess to run the commands
    try:
        print(f"Cloning repository: {target_url}")
        subprocess.run(sparse_checkout_command, check=True, cwd=download_path)
        
        # Auto-detect subdirectories if needed
        if auto_detect:
            # Do a full checkout first to detect structure
            print("Performing full checkout for structure detection...")
            subprocess.run(["git", "checkout"], check=True, cwd=temp_clone_dir)
            
            # Detect subdirectories
            subdirectories = auto_detect_subdirectories(temp_clone_dir)
            print(f"Will copy detected directories: {', '.join(subdirectories)}")
        else:
            # Use provided subdirectories
            if subdirectories == ["."] or not subdirectories:
                print("Performing full repository checkout")
                subprocess.run(["git", "checkout"], check=True, cwd=temp_clone_dir)
            else:
                print(f"Setting up sparse checkout for: {', '.join(subdirectories)}")
                subprocess.run(["git", "sparse-checkout", "init", "--cone"], check=True, cwd=temp_clone_dir)
                subprocess.run(["git", "sparse-checkout", "set", *subdirectories], check=True, cwd=temp_clone_dir)
                subprocess.run(["git", "checkout"], check=True, cwd=temp_clone_dir)

        print(f"Successfully downloaded subdirectories: {', '.join(subdirectories)}")
        
        # Move content to download_path
        if subdirectories == ["."] or not subdirectories:
            # Full repository download - move all contents except .git
            print("Moving entire repository contents (excluding .git)")
            subprocess.run(["find", temp_clone_dir, "-mindepth", "1", "-maxdepth", "1", "-not", "-name", ".git", "-exec", "cp", "-r", "{}", download_path, ";"], check=True)
        else:
            # Specific subdirectories - move each one
            for subdir in subdirectories:
                source_dir = os.path.join(temp_clone_dir, subdir)
                if os.path.exists(source_dir):
                    print(f"Moving {subdir} directory to {download_path}")
                    # Move entire subdirectory to download_path
                    subprocess.run(["cp", "-r", source_dir, download_path], check=True)
                else:
                    print(f"Warning: Subdirectory {subdir} not found in repository")
        
        # Clean up the temporary clone directory
        print("Cleaning up temporary clone directory...")
        subprocess.run(["rm", "-rf", temp_clone_dir], check=True)
        
        # Set proper permissions for downloaded files
        print("Setting permissions for downloaded files...")
        subprocess.run(["chmod", "-R", "755", download_path], check=True)
        subprocess.run(["find", download_path, "-type", "f", "-exec", "chmod", "644", "{}", ";"], check=True)
        
        # List the contents to verify download
        print("Final contents in download directory:")
        subprocess.run(["find", download_path, "-maxdepth", "2", "-type", "f"], check=False)
        print("Directory structure:")
        subprocess.run(["ls", "-la", download_path], check=False)
            
    except subprocess.CalledProcessError as e:
        print(f"Error during git operation: {e}")
        # Clean up temporary directory on error
        if os.path.exists(temp_clone_dir):
            subprocess.run(["rm", "-rf", temp_clone_dir], check=False)
        raise

def auto_detect_subdirectories(temp_clone_dir):
    # This function remains unchanged from the original script
    # ... (rest of the auto_detect_subdirectories function)
    # ...
    standard_dirs = [
        "notebooks",
        "streamlit", 
        "scripts",
        "_external_notebooks",
        "data",
        "models",
        "macros",
        "tests",
        "docs",
        "sql"
    ]
    
    found_dirs = []
    
    print("Auto-detecting repository structure...")
    
    for dir_name in standard_dirs:
        dir_path = os.path.join(temp_clone_dir, dir_name)
        if os.path.exists(dir_path) and os.path.isdir(dir_path):
            found_dirs.append(dir_name)
            print(f"  ✓ Found: {dir_name}/")
    
    if found_dirs:
        print(f"Auto-detected {len(found_dirs)} standard directories to download")
        return found_dirs
    else:
        print("No standard directories found, downloading entire repository")
        return ["."]

def main():
    # Get subdirectories from environment variable (comma-separated)
    subdirectories_env = os.getenv("SUBDIRECTORIES", "")
    
    if subdirectories_env:
        subdirectories_to_download = [subdir.strip() for subdir in subdirectories_env.split(",")]
        print(f"Using manual subdirectories: {subdirectories_to_download}")
        auto_detect = False
    else:
        print("No SUBDIRECTORIES specified - will auto-detect structure")
        subdirectories_to_download = None
        auto_detect = True
    
    if not REPO_URL or not DOWNLOAD_PATH:
        print("Error: REPO_URL and DOWNLOAD_PATH environment variables must be set")
        return
    
    print(f"Starting download from {REPO_URL} to {DOWNLOAD_PATH}")
    download_repo_files(REPO_URL, DOWNLOAD_PATH, subdirectories_to_download, auto_detect)

if __name__ == "__main__":
    main()