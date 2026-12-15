# Settlers of Catan

A digital adaptation of **Settlers of Catan** built with the Godot Engine, featuring local offline gameplay.

## System Requirements

* **OS:** Compatible Windows desktop or laptop computer
* **Input:** Keyboard and mouse
* **Display:** Monitor or compatible display
* **Storage:** Sufficient free disk space for the extracted game files
* **Network:** Internet connection required only to download the release (no internet connection is required during regular local gameplay)

## Installation & Running the Game

1. Go to the **[Releases](../../releases)** tab of this repository and download the latest **Settlers of Catan** `.zip` file.
2. Locate the downloaded `.zip` file on your computer, right-click it, and select **Extract All...**.
3. Choose a destination folder on your computer and extract the files.
4. Open the extracted game folder and double-click the **Settlers of Catan** executable (`.exe`) to launch the game.
5. Select **Play Game** from the main menu and follow the on-screen instructions to complete the starting placement phase and begin regular gameplay.

> **Important:** Keep all accompanying game files—including the `.pck` file, if included separately—in the same folder as the `.exe` file. Moving, renaming, or deleting required files may prevent the application from launching properly.

## Building from Source

If you want to run or export the project directly from the Godot Editor:

### Prerequisites
* [Godot Engine](https://godotengine.org/download) (version 4.7.2)
* Godot Export Templates (install via **Editor > Manage Export Templates** inside Godot)

### Build & Export Steps
1. Clone or download this repository to your local machine (`git clone https://github.com/Insane-Owl/SDEV265-5AH-Catan.git`).
2. Launch the **Godot Project Manager**, click **Import**, and select the `project.godot` file inside the repository folder.
3. Once the project loads in the editor, press **F5** (or click the **Play** button in the top-right corner) to run the game directly.
4. To compile a standalone Windows executable:
   * Open **Project > Export...** from the top menu bar.
   * Select the **Windows Desktop** preset.
   * Click **Export Project...**, choose your target directory, and save the `.exe` file.

## Troubleshooting

### Game Does Not Launch
* **Verify extraction:** Make sure you fully extracted the `.zip` archive rather than launching the `.exe` from inside Windows' compressed folder preview.
* **Check game files:** Confirm that all files from the archive are present in the same folder as the `.exe` and that none were moved or deleted.
* **Check hardware:** Ensure your computer meets the Windows system requirements listed above.

### Reporting Gameplay Issues
If you encounter a bug or unexpected behavior during gameplay, please submit a report in the **[Issues](../../issues)** tab. Include a description of the problem along with what you were doing when it occurred so the development team can reproduce and address it in future releases.
