@ECHO OFF
SETLOCAL EnableDelayedExpansion
:: Paths are expanded with !...!, after the line is parsed, so that characters such as & in them are kept.
:: Paths with ! are not supported.

:: _fhirbuild-install.bat: on Windows, adds the folder of _fhirbuild.bat to the user PATH (no admin rights),
:: so that _fhirbuild runs it from any terminal, e.g. in VS Code, on the current folder.
:: Optional: this can also be done by hand, and _fhirbuild.bat also works without it.
::   _fhirbuild-install.bat [install] [path of _fhirbuild.bat]   default: the _fhirbuild.bat next to this script
::   _fhirbuild-install.bat uninstall
:: Run install again after moving _fhirbuild.bat.
:: To open .fhirbuild and .fhirbuildonce files by double-clicking them, use "Open with" > _fhirbuild.bat >
:: "Always". Registering the file types here is not needed for that, so it is commented out below.

SET "action=%~1"
IF "%action%"=="" SET "action=install"
IF /I "%action%"=="install" GOTO install
IF /I "%action%"=="uninstall" GOTO uninstall
ECHO Usage: _fhirbuild-install.bat [install [path of _fhirbuild.bat] ^| uninstall]
GOTO failed


:install
SET "target=%~2"
IF "!target!"=="" SET "target=%~dp0_fhirbuild.bat"
IF NOT EXIST "!target!" (
    ECHO _fhirbuild.bat was not found at !target!.
    ECHO Give its path: _fhirbuild-install.bat install ^<path of _fhirbuild.bat^>
    GOTO failed
)
FOR %%i IN ("!target!") DO SET "script_path=%%~fi"
CALL :path_add || GOTO failed
:: File types, not needed with "Open with":
:: CALL :register .fhirbuild HL7.FHIR.IGBuild "FHIR IG build" || GOTO failed
:: CALL :register .fhirbuildonce HL7.FHIR.IGBuildOnce "FHIR IG build (once)" || GOTO failed
:: ECHO Opening a .fhirbuild file now runs !script_path! in the folder that contains the file.
:: ECHO Opening a .fhirbuildonce file runs the build directly, without the menu.
ECHO If you move _fhirbuild.bat, run install again.
PAUSE
EXIT /B 0


:uninstall
CALL :path_remove || GOTO failed
:: File types, not needed with "Open with":
:: CALL :unregister .fhirbuild HL7.FHIR.IGBuild || GOTO failed
:: CALL :unregister .fhirbuildonce HL7.FHIR.IGBuildOnce || GOTO failed
ECHO _fhirbuild.bat and the publisher are not touched.
PAUSE
EXIT /B 0


:failed
PAUSE
EXIT /B 1


:: The folder of _fhirbuild.bat in the user PATH. The folder that install added is kept in the registry,
:: so that uninstall, or install after moving the script, removes only that one. A folder that was
:: already in the PATH is left alone.

:path_add
FOR %%i IN ("!script_path!") DO SET "fb_add=%%~dpi"
SET "fb_add=!fb_add:~0,-1!"
CALL :path_marker_read
SET "fb_remove=!fb_old!"
IF /I "!fb_old!"=="!fb_add!" SET "fb_remove="
CALL :path_edit
IF ERRORLEVEL 3 GOTO path_add_failed
IF ERRORLEVEL 2 GOTO path_add_present
IF ERRORLEVEL 1 GOTO path_add_failed
REG ADD "%marker_key%" /v PathFolder /d "!fb_add!" /f > NUL
ECHO Added !fb_add! to your PATH: _fhirbuild now runs the script in new terminals.
ECHO Terminals that are open, including those in VS Code, see it after a restart of the program.
EXIT /B 0
:path_add_present
IF /I NOT "!fb_old!"=="!fb_add!" CALL :path_marker_delete
ECHO !fb_add! is already in your PATH: _fhirbuild runs the script.
EXIT /B 0
:path_add_failed
ECHO Could not add !fb_add! to your PATH.
EXIT /B 1

:path_remove
CALL :path_marker_read
IF "!fb_old!"=="" (
    ECHO The install script has not added a folder to your PATH.
    EXIT /B 0
)
SET "fb_add="
SET "fb_remove=!fb_old!"
CALL :path_edit
IF ERRORLEVEL 1 (
    ECHO Could not remove !fb_old! from your PATH.
    EXIT /B 1
)
CALL :path_marker_delete
ECHO Removed !fb_old! from your PATH.
EXIT /B 0

:path_marker_read
SET "marker_key=HKCU\Software\HL7\fhirbuild"
SET "fb_old="
FOR /F "skip=2 tokens=2,*" %%a IN ('REG QUERY "%marker_key%" /v PathFolder 2^>NUL') DO SET "fb_old=%%b"
EXIT /B 0

:path_marker_delete
REG DELETE "%marker_key%" /f > NUL 2>&1
:: HKCU\Software\HL7 too, if nothing else is in it
SET "hl7_lines=0"
FOR /F %%l IN ('REG QUERY "HKCU\Software\HL7" /s 2^>NUL') DO SET /A "hl7_lines+=1"
IF "!hl7_lines!"=="0" REG DELETE "HKCU\Software\HL7" /f > NUL 2>&1
EXIT /B 0

:: Removes the folder fb_remove from the user PATH and adds the folder fb_add, comparing folders without case
:: and trailing backslash. Edits the registry value as it is, without expanding the variables in its entries,
:: then tells Windows that the environment changed. Exit code: 0 done, 2 fb_add was already there, 1 failed.
:path_edit
SET "ps=$ErrorActionPreference='Stop';"
SET "ps=%ps% $k=[Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment');"
SET "ps=%ps% $p=[string]$k.GetValue('Path','',[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames);"
SET "ps=%ps% $n={param($d) [Environment]::ExpandEnvironmentVariables($d).TrimEnd('\')};"
SET "ps=%ps% $e=@($p.Split(';') | Where-Object {$_}); $c=$false; $r=0;"
SET "ps=%ps% if($env:fb_remove){$f=@($e | Where-Object {(& $n $_) -ne (& $n $env:fb_remove)}); if($f.Count -ne $e.Count){$e=$f; $c=$true}}"
SET "ps=%ps% if($env:fb_add){if(@($e | Where-Object {(& $n $_) -eq (& $n $env:fb_add)}).Count){$r=2}else{$e+=$env:fb_add; $c=$true}}"
SET "ps=%ps% if($c){$k.SetValue('Path',($e -join ';'),[Microsoft.Win32.RegistryValueKind]::ExpandString);"
SET "ps=%ps% [Environment]::SetEnvironmentVariable('FHIRBUILD_PATH_CHANGED','1','User');"
SET "ps=%ps% [Environment]::SetEnvironmentVariable('FHIRBUILD_PATH_CHANGED',$null,'User')}"
SET "ps=%ps% exit $r"
powershell.exe -NoProfile -NonInteractive -Command "%ps%"
EXIT /B


:: File types, not needed with "Open with". Kept for reference; see the calls above.
:: Parameters: extension, program id, description. _fhirbuild.bat tells the file types apart by their extension.
:: :register
:: REG ADD "HKCU\Software\Classes\%~2" /ve /d "%~3" /f > NUL || GOTO register_failed
:: REG ADD "HKCU\Software\Classes\%~2\shell\open\command" /ve /d "\"!script_path!\" \"%%1\" %%*" /f > NUL || GOTO register_failed
:: REG ADD "HKCU\Software\Classes\%~1" /ve /d "%~2" /f > NUL || GOTO register_failed
:: EXIT /B 0
:: :register_failed
:: ECHO Could not register the %~1 file type.
:: EXIT /B 1
::
:: Parameters: extension, program id
:: :unregister
:: Leave the extension alone if it has been associated with something else in the meantime
:: REG QUERY "HKCU\Software\Classes\%~1" /ve 2> NUL | FINDSTR /L /E /C:" %~2" > NUL
:: IF NOT ERRORLEVEL 1 REG DELETE "HKCU\Software\Classes\%~1" /f > NUL 2>&1
:: REG DELETE "HKCU\Software\Classes\%~2" /f > NUL 2>&1
:: Entries that Windows adds by itself when such a file is opened
:: REG DELETE "HKCU\Software\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "%~2_%~1" /f > NUL 2>&1
:: REG DELETE "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\%~1\OpenWithProgids" /v "%~2" /f > NUL 2>&1
:: REG QUERY "HKCU\Software\Classes\%~2" > NUL 2>&1
:: IF ERRORLEVEL 1 EXIT /B 0
:: ECHO Could not remove the %~1 association.
:: EXIT /B 1
