# FHIR IG Publisher scripts

`_fhirbuild.bat` (Windows) and `_fhirbuild.sh` (Linux and macOS) build FHIR implementation guides with the IG Publisher.

You download the script once per computer, and it builds every implementation guide. Nobody needs to copy the build scripts (`_build.bat`, `_genonce.bat`, `_updatePublisher.bat`, ...) into each implementation guide any more, or keep those copies up to date: the implementation guide only holds a small `_ig.fhirbuild` file, which contains no code.

## TL;DR

You need one file; there is no need to clone this repository.

1. Download the build script for your system: [`_fhirbuild.bat`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild.bat) (Windows) or [`_fhirbuild.sh`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild.sh) (Linux, macOS). The link opens the file's page on GitHub: click **Download raw file** there. Or, in a terminal, in the folder where you want it:

    ```sh
    # Windows
    curl.exe -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.bat
    # Linux, macOS
    curl -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.sh && chmod +x _fhirbuild.sh
    ```

    Keep it in one place, not in each implementation guide.
2. Run it once with `update` to get the publisher.
3. On Windows, once per computer:
    - to build by double-clicking: right-click an implementation guide's `_ig.fhirbuild` file → **Open with** → choose `_fhirbuild.bat` → **Always**. Do the same for `_ig.fhirbuildonce`. See [Windows: "Open with"](#windows-open-with).
    - to build with the command `_fhirbuild` in any terminal, e.g. in VS Code: download the install script, [`_fhirbuild-install.bat`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild-install.bat), next to the build script, and run it once. It adds the script's folder to your `PATH`. See [The `_fhirbuild` command](#the-_fhirbuild-command) to do this by hand instead.

        ```bat
        curl.exe -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild-install.bat
        _fhirbuild-install.bat
        ```
4. Build: double-click the `_ig.fhirbuild` (shows the menu) or `_ig.fhirbuildonce` (just builds) file expected in the implementation guide's root folder. If it is not there, add one (see [Building](#building)).

    Or, in a terminal in the implementation guide's folder, run `_fhirbuild` (or the script with its folder). On Linux and macOS, this is the way: `~/.fhir/tools/scripts/_fhirbuild.sh`, or `_fhirbuild.sh` if its folder is in your `PATH`.

## Prerequisites

The same as for any IG Publisher build: Java, Jekyll (Ruby), and for implementation guides written in FSH, SUSHI (Node.js). See the [IG Publisher documentation](https://confluence.hl7.org/display/FHIR/IG+Publisher+Documentation).

## Setup

1. Download the script for your system (links in the TL;DR) and put it somewhere, e.g. in `~/.fhir/tools/scripts` (Windows: `%USERPROFILE%\.fhir\tools\scripts`). On Linux and macOS, a downloaded script is not executable: run `chmod +x _fhirbuild.sh` once, or start it with `bash _fhirbuild.sh`.
2. Run the script with `update` to download the publisher, if it is not there yet.
3. On Windows, to build by double-clicking the file in an implementation guide: associate the `.fhirbuild` and `.fhirbuildonce` extensions with the script with ["Open with"](#windows-open-with).
4. To build with a short command in any terminal: add the script's folder to your `PATH` (see [The `_fhirbuild` command](#the-_fhirbuild-command)), or on Windows use the install script.

Without either, run the script with its folder from a terminal (see [Building](#building)).

### Windows: "Open with"

Once for each extension:

1. Right-click `_ig.fhirbuild` → **Open with** → **Choose another app**.
2. Choose **Choose an app on your PC** (Windows 10: **Look for another app on this PC**) and select `_fhirbuild.bat`.
3. Choose **Always**, or tick **Always use this app to open .fhirbuild files**.
4. Repeat for `_ig.fhirbuildonce`.

Double-clicking either file then builds. To undo it, change the default app for the extensions in Settings → Apps → Default apps. After moving the script, do it again.

On Linux and macOS, "Open with" cannot do this: macOS only offers apps, not scripts, and Linux sees the files as plain text.

### The `_fhirbuild` command

With the script's folder in your `PATH`, run the script by its name in the implementation guide's folder, in any terminal, including VS Code's: `_fhirbuild`, `_fhirbuild nosushi`, ... (Windows), or `_fhirbuild.sh` (Linux, macOS). It runs in the terminal itself; opening `_ig.fhirbuild` from a terminal opens a separate window, as a double-click does.

By hand, once:

- Windows: Start → **Edit environment variables for your account** → **Path** → **Edit** → **New** → the script's folder, e.g. `%USERPROFILE%\.fhir\tools\scripts` → **OK**.
- Linux and macOS: add `export PATH="$HOME/.fhir/tools/scripts:$PATH"` (with the script's folder) to `~/.bashrc` or `~/.zshrc`.

Or, on Windows, use the install script, [`_fhirbuild-install.bat`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild-install.bat): put it next to `_fhirbuild.bat` and run it once. It adds the script's folder to your user `PATH`, unless it is there already, and does not need administrator rights. After moving the script, run it again: it replaces the folder it added. `_fhirbuild-install.bat uninstall` removes the folder it added, and leaves a folder you added yourself.

Terminals that are already open, including those in VS Code, see the new `PATH` after a restart of the program.

## Building

Implementation guides are expected to have one of these files in their root folder:

- `_ig.fhirbuild` shows the menu: update the publisher, build, build without SUSHI, build without the terminology server, Jekyll build, clean up
- `_ig.fhirbuildonce` runs the build directly, without the menu

On Windows, double-click it to build. If the implementation guide has neither, add one.

The files can have any name; only the extension matters, and their content is not read. The files hold no code, so they can be committed to the implementation guide's repository, and everyone who has associated the extensions can build it by double-clicking.

The script runs on the folder of the file it is given, so it also works from a terminal (`_fhirbuild.bat C:\igs\my-ig\_ig.fhirbuild`) and, on Windows, by dropping the file onto `_fhirbuild.bat`. Without a file, it runs on the current folder, so running it in the implementation guide's folder also works. Double-clicking the script itself runs it on the folder the script is in, which is not an implementation guide. To run it without typing its folder, see [The `_fhirbuild` command](#the-_fhirbuild-command).

The publisher refuses implementation guide folders whose path contains a space.

### Options

From a terminal, options can be added after the file: `_fhirbuild.sh _ig.fhirbuild nosushi`, or on Windows `_fhirbuild.bat _ig.fhirbuild nosushi`. Without a file, they work on the current folder: `_fhirbuild.bat nosushi`. The options are `update`, `build`, `nosushi`, `notx`, `jekyll`, `clean` and `exit`; other arguments are passed to the publisher.

A `.fhirbuildonce` file always builds, so anything after it goes to the publisher: use publisher arguments there, e.g. `-no-sushi`, not these options.

## Moving from the scripts in each implementation guide

The old scripts in implementation guides (`_build.bat`, `_build.sh`, `_genonce.*`, `_gencontinuous.*`, `_updatePublisher.*`) keep working, and can be removed once everyone who builds the guide uses `_fhirbuild`. Automated builds, such as the one on build.fhir.org, do not use these scripts, so nothing changes for them.

## Publisher location

By default, the publisher is shared at `~/.fhir/tools/publisher/publisher.jar` (Windows: `%USERPROFILE%\.fhir\tools\publisher\publisher.jar`). Set `FHIR_PUBLISHER_HOME` to use another directory. The value is the directory that contains `publisher.jar`, not the path to the jar itself.

The publisher is looked up in this order:

1. `input-cache/publisher.jar` in the implementation guide, for exceptional cases
2. `../publisher.jar`, the legacy shared location
3. `$FHIR_PUBLISHER_HOME/publisher.jar`, or the default above

`update` updates the publisher where it is found, in the same order, so the version that is checked is the one that is updated. If there is none, it installs the shared publisher. It then offers to update both scripts, `_fhirbuild.bat` and `_fhirbuild.sh`, in the folder where the running script is, and `_fhirbuild-install.bat` if it is there too. All downloads go to a temporary file first, so a failed download leaves the existing files as they are. On Windows, the downloads use `curl.exe`, which is part of Windows 10 (1803) and later.

## Security note

The scripts download executable code and may trigger antivirus or organizational security controls. On managed computers, some of this may be blocked:

- The scripts do not register file types; the install script only changes your user `PATH`. If "Open with" or the install script is blocked, add the folder to your `PATH` by hand, or run the script directly, from the folder of the implementation guide or with the path of a file in it, e.g. `_fhirbuild.bat C:\igs\my-ig\_ig.fhirbuild`.
- If the publisher download is blocked, download [`publisher.jar`](https://github.com/HL7/fhir-ig-publisher/releases/latest/download/publisher.jar) manually into one of the locations above.
- If the script update is blocked, answer N, and download [`_fhirbuild.bat`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild.bat) and [`_fhirbuild.sh`](https://github.com/HL7/ig-publisher-scripts/blob/no-local-scripts/_fhirbuild.sh) manually into the folder of the script.

A publisher in `input-cache` comes first, so opening a `.fhirbuild` file in an implementation guide you downloaded can run a jar that came with it.