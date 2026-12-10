# FHIR IG Publisher scripts

`_fhirbuild.bat` (Windows) and `_fhirbuild.sh` (Linux and macOS) build FHIR implementation guides with the IG Publisher. There is one copy per computer, and the implementation guides do not need a copy of the script.

## TL;DR

You need one file; there is no need to clone this repository.

1. Download the build script for your system: [`_fhirbuild.bat`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.bat) (Windows) or [`_fhirbuild.sh`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.sh) (Linux, macOS). Right-click the link and choose "Save link as": a plain click shows the script instead of saving it. Or, in a terminal, in the folder where you want it:

    ```sh
    # Windows
    curl.exe -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.bat
    # Linux, macOS
    curl -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.sh && chmod +x _fhirbuild.sh
    ```

    Keep it in one place, not in each implementation guide.
2. Run it once with `update` to get the publisher.
3. Once per computer, associate the `.fhirbuild` and `.fhirbuildonce` extensions with the script:
    - Windows, simplest: right-click an implementation guide's `_ig.fhirbuild` file → **Open with** → choose `_fhirbuild.bat` → **Always**. Do this once for each of the two extensions. See [Windows: "Open with"](#windows-open-with).
    - Linux and macOS, or on Windows if you want more than double-clicking (see [when to use the install script](#the-install-script)): download the install script, [`_fhirbuild-install.bat`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild-install.bat) or [`_fhirbuild-install.sh`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild-install.sh), next to the build script ("Save link as", or `curl` as above), and run it once:

        ```sh
        # Windows
        curl.exe -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild-install.bat
        _fhirbuild-install.bat
        # Linux, macOS
        curl -fLO https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild-install.sh
        bash _fhirbuild-install.sh
        ```
4. Build: double-click the `_ig.fhirbuild` (shows the menu) or `_ig.fhirbuildonce` (just builds) file expected in the implementation guide's root folder. If it is not there, add one (see [Building](#building)).

    Or, without the file or the association, run the script in the implementation guide's folder.

## Prerequisites

The same as for any IG Publisher build: Java, Jekyll (Ruby), and for implementation guides written in FSH, SUSHI (Node.js). See the [IG Publisher documentation](https://confluence.hl7.org/display/FHIR/IG+Publisher+Documentation).

## Setup

1. Download the script for your system (links in the TL;DR) and put it somewhere, e.g. in `~/.fhir/tools/scripts` (Windows: `%USERPROFILE%\.fhir\tools\scripts`). On Linux and macOS, a downloaded script is not executable: run `chmod +x _fhirbuild.sh` once, or start it with `bash _fhirbuild.sh`.
2. Run the script with `update` to download the publisher, if it is not there yet.
3. Associate the `.fhirbuild` and `.fhirbuildonce` extensions with the script, so that double-clicking the file in an implementation guide builds it. On Windows, "Open with" is the simplest way; the install script is the other, and the only one on Linux and macOS. Without the association, the script can still be run from a terminal (see [Building](#building)).

### Windows: "Open with"

Once for each extension:

1. Right-click `_ig.fhirbuild` → **Open with** → **Choose another app**.
2. Choose **Choose an app on your PC** (Windows 10: **Look for another app on this PC**) and select `_fhirbuild.bat`.
3. Choose **Always**, or tick **Always use this app to open .fhirbuild files**.
4. Repeat for `_ig.fhirbuildonce`.

Double-clicking either file then builds. To undo it, change the default app for the extensions in Settings → Apps → Default apps. After moving the script, do it again.

### The install script

Use the install script, `_fhirbuild-install.bat` or `_fhirbuild-install.sh`, if:

- you are on Linux or macOS: "Open with" cannot do it there, as macOS only offers apps, not scripts, and Linux sees the files as plain text until their type is registered
- on Windows, you want to run the files by name with options in a command prompt (`_ig.fhirbuild nosushi`); with "Open with", the options may not be passed on, so use `_fhirbuild.bat _ig.fhirbuild nosushi` instead
- on Windows, you set up several computers or users, and want one command instead of clicking through the dialog twice, and `uninstall` to undo it

Put it next to the script and run it once. It associates both extensions with the script, where it is, for the current user, and does not need administrator rights. After moving the script, run it again. To remove the associations, run it with `uninstall`; the script and the publisher are not touched.

What it sets up:

- Windows: the file types in the registry, under `HKEY_CURRENT_USER`
- Linux: the MIME types and a desktop entry in `~/.local/share`, which open the script in a terminal
- macOS: a small app, `~/Applications/FHIR IG build.app`, which opens the script in Terminal. The first time, macOS asks to allow it to control Terminal.

## Building

Implementation guides are expected to have one of these files in their root folder:

- `_ig.fhirbuild` shows the menu: update the publisher, build, build without SUSHI, build without the terminology server, Jekyll build, clean up
- `_ig.fhirbuildonce` runs the build directly, without the menu

Double-click it to build. If the implementation guide has neither, add one.

The files can have any name; only the extension matters, and their content is not read. On Linux, the file must not be empty, as desktops such as GNOME do not recognize empty files by their extension; any text will do. The files hold no code, so they can be committed to the implementation guide's repository, and everyone who has associated the extensions can build it by double-clicking.

The script runs on the folder of the file it is given, so it also works from a terminal (`_fhirbuild.bat C:\igs\my-ig\_ig.fhirbuild`) and, on Windows, by dropping the file onto `_fhirbuild.bat`. Without a file, it runs on the current folder, so running it in the implementation guide's folder also works. Double-clicking the script itself runs it on the folder the script is in, which is not an implementation guide.

The publisher refuses implementation guide folders whose path contains a space.

### Options

From a terminal, options can be added after the file: `_fhirbuild.sh _ig.fhirbuild nosushi`, or on Windows `_fhirbuild.bat _ig.fhirbuild nosushi`. After the install script, on Windows the file can also be run by its name: `_ig.fhirbuild nosushi`. The options are `update`, `build`, `nosushi`, `notx`, `jekyll`, `clean` and `exit`; other arguments are passed to the publisher.

A `.fhirbuildonce` file always builds, so anything after it goes to the publisher: use publisher arguments there, e.g. `-no-sushi`, not these options.

## Moving from the scripts in each implementation guide

The old scripts in implementation guides (`_build.bat`, `_build.sh`, `_genonce.*`, `_gencontinuous.*`, `_updatePublisher.*`) keep working, and can be removed once everyone who builds the guide uses `_fhirbuild`. Automated builds, such as the one on build.fhir.org, do not use these scripts, so nothing changes for them.

## Publisher location

By default, the publisher is shared at `~/.fhir/tools/publisher/publisher.jar` (Windows: `%USERPROFILE%\.fhir\tools\publisher\publisher.jar`). Set `FHIR_PUBLISHER_HOME` to use another directory. The value is the directory that contains `publisher.jar`, not the path to the jar itself.

The publisher is looked up in this order:

1. `input-cache/publisher.jar` in the implementation guide, for exceptional cases
2. `../publisher.jar`, the legacy shared location
3. `$FHIR_PUBLISHER_HOME/publisher.jar`, or the default above

`update` updates the publisher where it is found, in the same order, so the version that is checked is the one that is updated. If there is none, it installs the shared publisher. It then offers to update both scripts, `_fhirbuild.bat` and `_fhirbuild.sh`, in the folder where the running script is, and the install scripts if they are there too. All downloads go to a temporary file first, so a failed download leaves the existing files as they are. On Windows, the downloads use `curl.exe`, which is part of Windows 10 (1803) and later.

## Security note

The scripts download executable code and may trigger antivirus or organizational security controls. On managed computers, some of this may be blocked:

- The install script (registering file types, or on macOS creating an app that controls Terminal) is optional and separate from the main script. On Windows, "Open with" does the same for double-clicking. Without either, run the script directly, from the folder of the implementation guide or with the path of a file in it, e.g. `_fhirbuild.bat C:\igs\my-ig\_ig.fhirbuild`.
- If the publisher download is blocked, download [`publisher.jar`](https://github.com/HL7/fhir-ig-publisher/releases/latest/download/publisher.jar) manually into one of the locations above.
- If the script update is blocked, answer N, and download [`_fhirbuild.bat`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.bat) and [`_fhirbuild.sh`](https://raw.githubusercontent.com/HL7/ig-publisher-scripts/no-local-scripts/_fhirbuild.sh) manually into the folder of the script.

A publisher in `input-cache` comes first, so opening a `.fhirbuild` file in an implementation guide you downloaded can run a jar that came with it.