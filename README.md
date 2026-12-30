# AI-Shell
AI-Shell is a command-line interface powered by AI. It allows you to describe tasks in natural language, and the AI will generate and execute the necessary shell commands and scripts to accomplish them. It works on any Linux system; each machine records its exact local setup in a git-ignored `SYSTEM.md` file that agents read once per session.

## Features
*   **Natural Language Commands:** Describe what you want to do in plain English.
*   **Local Execution:** All commands are executed safely within your local environment.
*   **Intelligent Tooling:** The AI can write and execute scripts (like Python) when a simple shell command is not enough.
*   **Portable Across Linux Setups:** Local machine details live in git-ignored `SYSTEM.md`, while setup-specific write-ups (`Docs/`) and reusable scripts (`scripts/`) can be committed to Git for reuse and future extension.
*   **Persistent Memory:** The agent records what was done in [MEMORY.md](MEMORY.md), so later sessions can pick up from it.

## Quick Start
1.  Open an AI harness (e.g., OpenCode, Claude Code, Codex) in this folder. Supported harnesses read the agent instructions in [AGENTS.md](AGENTS.md) automatically (`CLAUDE.md`, `ANTIGRAVITY.md` and `.github/copilot-instructions.md` point to it).
2.  Describe your task in plain English.
3.  Review the proposed commands before they run.

## Running Under sudo
If you start your harness with `sudo`, the agent runs as root, and files it writes in your home directory become owned by root. The agent is instructed to hand them back to you with [scripts/return-home-ownership.sh](scripts/return-home-ownership.sh).

If some files are still owned by root, run `/fix-home-ownership` in OpenCode (started with `sudo` in this folder). It changes the ownership of your **entire home directory** back to you, which can take a while.

## Battery Monitor
[scripts/battery-monitor.sh](scripts/battery-monitor.sh) shows a desktop notification, with a sound, when the battery falls to 20%, 10% and 5%. It uses `upower`, `notify-send` and `canberra-gtk-play`. The sound may not play if system sounds are disabled or muted.

To run it as a user service:

1.  Edit the `ExecStart=` line in [scripts/battery-monitor.service](scripts/battery-monitor.service). It is hardcoded to one user's home directory, so change it to the full path of `battery-monitor.sh` on your machine.
2.  Enable and start the service, using the full path to the `.service` file:

```sh
systemctl --user enable --now /full/path/to/scripts/battery-monitor.service
```

## VS Code Install Script
[scripts/install-vscode-linux.sh](scripts/install-vscode-linux.sh) installs Microsoft Visual Studio Code from Microsoft's official apt repository for the detected architecture and applies the `--no-sandbox` launch workaround on proot/Termux:X11 setups. See [Docs/VS Code on Ubuntu in Termux X11.md](Docs/VS%20Code%20on%20Ubuntu%20in%20Termux%20X11.md) for the setup, verification, security trade-off, and undo steps.

## Fish Prompt
[scripts/fish_prompt.fish](scripts/fish_prompt.fish) provides the custom multiline Fish prompt (grey separator line, bold light-blue full path, green `$ `). To install it on another machine:

```fish
cp scripts/fish_prompt.fish ~/.config/fish/functions/fish_prompt.fish
```

## Example of Usage 1
Here's an example of what you can do with AI-Shell. The user provided the following prompt:

> Please flatten the files in the folder `~/Documents/Novel/` and its subfolders, such that `~/Documents/Novel/More/Other - Characters.doc.docx` becomes `~/Documents/Novel, More, Other - Characters.docx` (with the ".doc.docx" extension fixed), and similarly for all files. So you can see the file has moved out of the "Novel" folder (or subfolder) and the folder names have been added as a suffixes to the file name, changing the path delimiter to ", ".

The AI-Shell then performed the following steps:
1.  Listed the files in the target directory to understand the structure.
2.  Wrote a Python script to handle the file moving, renaming, and extension fixing logic.
3.  Executed the Python script.
4.  Cleaned up the now-empty directories.
5.  Listed the files in the destination directory to verify the result.

This demonstrates the ability of AI-Shell to understand complex requests, break them down into smaller steps, and use the appropriate tools (shell commands, Python scripts) to get the job done.

### Full Example 1
Here is the full transcript of the interaction. The first part is the prompt the user wrote, and the subsequent writings are the AI doing the work, and showing it was successful.

> Please flattern the files in the folder `~/Documents/Novel/` and its subfolders, such that `~/Documents/Novel/More/Other - Characters.doc.docx` becomes `~/Documents/Novel, More, Other - Characters.docx` (with the ".doc.docx" extension fixed), and similarly for all files. So you can see the file has moved out of the "Novel" folder (or subfolder) and the folder names have been added as a suffixes to the file name, changing the path delimiter to ", ".

  ✓  ReadManyFiles  Attempting to read files from ../../Documents/Novel/**, ../../Documents/Novel/More/Other - Characters.doc.docx → Read 48 file(s)

✦ I will first list the files in the target directory to confirm the structure and then create a script to perform the renaming and flattening as requested.

  ✓  Shell find "~/Documents/Novel" -type f

```sh
... first 39 lines hidden (Ctrl+O to show) ...
~/Documents/Novel/Original/Chapter 08 - First Contact.doc.docx
~/Documents/Novel/Original/Species - Bears.doc.docx
~/Documents/Novel/Original/Other - Characters.doc.docx
~/Documents/Novel/Original/Other - Humanity.doc.docx
~/Documents/Novel/More/Converse bites.docx
~/Documents/Novel/More/Alien Speech.doc.docx
~/Documents/Novel/More/Species - Horses.doc.docx
~/Documents/Novel/More/Other - Characters.doc.docx
~/Documents/Novel - Bullet-pointed mind map.docx
```

✦ I will now create and run a Python script to flatten the files, rename them by replacing path delimiters with commas, and fix the ".doc.docx" extensions.

  ✓  WriteFile  flatten_novel.py → Accepted (+30, -0)

```python
import os
import shutil

base_dir = "~/Documents"
source_dir = os.path.join(base_dir, "Novel")

# Walk through the Novel directory
for root, dirs, files in os.walk(source_dir):
  for file in files:
    # Full path to the original file
    old_path = os.path.join(root, file)

    # Get path relative to the base_dir (Documents)
    # This will include "Novel/..."
    rel_path = os.path.relpath(old_path, base_dir)

    # Replace path separators with ", "
    new_name = rel_path.replace(os.sep, ", ")

    # Fix the extension if it's .doc.docx
    if new_name.endswith(".doc.docx"):
        new_name = new_name[:-9] + ".docx"

    # Target path is in the base_dir
    new_path = os.path.join(base_dir, new_name)

    print("")
    print(f"Moving: {old_path}")
    print(f"-> {new_path}")
    shutil.move(old_path, new_path)

print("Flattening complete.")
```

✦ I will now execute the script to move and rename the files.

  ✓  Shell python3 ~/.agents/tmp/ai-shell/flatten_novel.py

```sh
... first 58 lines hidden (Ctrl+O to show) ...

Moving: ~/Documents/Novel/Original/Species - Shadow.doc.docx
-> ~/Documents/Novel, Original, Species - Shadow.docx

Moving: ~/Documents/Novel/Original/Chapter 08 - First Contact.doc.docx
-> ~/Documents/Novel, Original, Chapter 08 - First Contact.docx

Moving: ~/Documents/Novel/Original/Species - Bears.doc.docx
-> ~/Documents/Novel, Original, Species - Bears.docx

Moving: ~/Documents/Novel/Original/Other - Characters.doc.docx
-> ~/Documents/Novel, Original, Other - Characters.docx

Moving: ~/Documents/Novel/Original/Other - Humanity.doc.docx
-> ~/Documents/Novel, Original, Other - Humanity.docx

Moving: ~/Documents/Novel/More/Converse bites.docx
-> ~/Documents/Novel, More, Converse bites.docx
```

✦ I will check for any remaining files and then remove the now-empty directories in the Novel folder.

  ✓  Shell find "~/Documents/Novel" -type f && find "~/Documents/Novel" -type d -empty -delete

✦ I will now list the files in the base directory to verify the results of the flattening and renaming.

  ✓  Shell ls "~/Documents/"

```sh
... first 16 lines hidden (Ctrl+O to show) ...
'Novel, Original, Chapter 07 - Alien Technology.docx'
'Novel, Original, Chapter 08 - First Contact.docx'
'Novel, Original, Chapter 09 - Total Annihilation.docx'
'Novel, Original, Chapter 10 - The Forge.docx'
'Novel, Original, Appendix 01 - Rat Scourge.docx'
'Novel, Original, Appendix 02 - Alien Children.docx'
'Novel, Original, Back Cover.docx'
'Novel, Original, Ideas - Concepts.docx'
'Novel, Original, Ideas - Scenes.docx'
'Novel, Thoughts, 1st Thoughts.docx'
'Novel, Thoughts, 2nd Thoughts.docx'
'Novel, Thoughts, 3rd Thoughts.docx'
'Novel, Thoughts, 4th Thoughts.docx'
'Novel, Thoughts, Additions 1.docx'
'Novel, Thoughts, Additions 2.docx'
'Novel, Thoughts, Additions 3.docx'
'Novel, Thoughts, Additions 4.docx'
'Novel, To do.docx'
```

✦ I have successfully flattened the files, renamed them by converting path delimiters to commas, and corrected the ".doc.docx" extensions.

  ✓  Shell rm ~/.agents/tmp/ai-shell/flatten_novel.py

✦ The files in ~/Documents/Novel and its subfolders have been flattened into ~/Documents/.

The folder structure was preserved in the filenames by replacing path delimiters with , , and all .doc.docx extensions were corrected to .docx. The original Novel directory and its subdirectories have been emptied and removed.

## Example of Usage 2
Here's another example of what you can do with AI-Shell. The user provided the following prompt:

> Please convert all ".docx" files in @~/Documents/ to PDF.

The AI-Shell then performed the following steps:
1.  Found all `.docx` files in the specified directory.
2.  Checked for the availability of LibreOffice.
3.  Used LibreOffice in headless mode to convert all found `.docx` files to PDF.
4.  Verified that the PDF files were created successfully.

This demonstrates the AI-Shell's ability to use external tools like LibreOffice to accomplish tasks that go beyond simple shell commands.

### Full Example 2
Here is the full transcript of the interaction.

> Please convert all ".docx" files in @~/Documents/ to PDF.

  ✓  ReadManyFiles  Attempting to read files from ../../Documents/** → Read 48 file(s) (12 ignored)

✦ I will first search for all .docx files in the specified directory to confirm the current file names.

  ✓  Shell find "~/Documents" -name "*.docx"

```sh
... first 39 lines hidden (Ctrl+O to show) ...
~/Documents/Novel, Original, Other - Timeline.docx
~/Documents/Novel, Original, Other - Characters.docx
~/Documents/Novel, Thoughts, Additions 1.docx
~/Documents/Novel, Original, Chapter 07 - Alien Technology.docx
~/Documents/Novel, Original, Chapter 02 - The Fish.docx
~/Documents/Novel, Original, Chapter 08 - First Contact.docx
~/Documents/Novel, Original, Chapter 04 - The Wilderness.docx
~/Documents/Novel, Original, Chapter 09 - Total Annihilation.docx
~/Documents/Novel, Appendix, The Unifying Axiom.docx
```

✦ I will check for the availability of LibreOffice to facilitate the file conversion.

  ✓  Shell libreoffice --version

```sh
LibreOffice 24.2.7.2 420(Build:2)
```

✦ I will use LibreOffice in headless mode to convert all .docx files in the directory to PDF format.

  ✓  Shell Convert all .docx files to PDF using LibreOffice.

```sh
... first 88 lines hidden (Ctrl+O to show) ...
Novel, Original, Chapter 02 - The Fish.pdf using filter : writer_pdf_Export
convert ~/Documents/Novel, Original, Chapter 08 - First Contact.docx as a Writer document -> ~/Documents/
Novel, Original, Chapter 08 - First Contact.pdf using filter : writer_pdf_Export
convert ~/Documents/Novel, Original, Chapter 04 - The Wilderness.docx as a Writer document -> ~/Documents/
Novel, Original, Chapter 04 - The Wilderness.pdf using filter : writer_pdf_Export
convert ~/Documents/Novel, Original, Chapter 09 - Total Annihilation.docx as a Writer document -> ~/Documents/
Novel, Original, Chapter 09 - Total Annihilation.pdf using filter : writer_pdf_Export
convert ~/Documents/Novel, Appendix, The Unifying Axiom.docx as a Writer document -> ~/Documents/Novel,
 Appendix, The Unifying Axiom.pdf using filter : writer_pdf_Export
```

✦ I'll now verify that the PDF files were correctly generated.

  ✓  Shell find "~/Documents" -name "*.pdf"

```sh
... first 40 lines hidden (Ctrl+O to show) ...
~/Documents/Novel, Original, Chapter 04 - The Wilderness.pdf
~/Documents/Novel, Original, Appendix 02 - Alien Children.pdf
~/Documents/Novel, Thoughts, Additions 4.pdf
~/Documents/Novel, Bullet-pointed mind map.pdf
~/Documents/Novel, Outlier Existence.pdf
~/Documents/Novel, Thoughts, 2nd Thoughts.pdf
~/Documents/Novel, Original, Species - Horses.pdf
~/Documents/Novel, Original, Appendix 01 - Rat Scourge.pdf
~/Documents/Novel, Original, Other - Timeline.pdf
```

✦ All .docx files in ~/Documents/ and its subdirectories have been converted to PDF.

The new PDF files are located in the same directory as the original .docx files, following the naming convention established in the previous step. The conversion was performed using LibreOffice in headless mode.

## How to Add Examples
More examples are in the [`examples/`](examples/) folder.

*   Add plain text transcripts or markdown to the `examples/` folder. Name files descriptively.
*   Include a short header line describing the goal and any assumptions (distribution, desktop session, root access).
*   Avoid including secrets, credentials, or personal data in examples.

## Safety & Privacy
*   Always inspect the commands that the agent has proposed to run.
*   Use a separate test environment when possible.
*   Do not run commands you don't understand.
