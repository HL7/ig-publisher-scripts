@ECHO OFF
SETLOCAL DisableDelayedExpansion

:: _fhirbuild-install.bat: on Windows, associates .fhirbuild and .fhirbuildonce files with _fhirbuild.bat,
:: for the current user (no admin rights). Optional: _fhirbuild.bat also works without it.
::   _fhirbuild-install.bat [install] [path of _fhirbuild.bat]   default: the _fhirbuild.bat next to this script
::   _fhirbuild-install.bat uninstall
:: Opening a .fhirbuild file then runs _fhirbuild.bat on the folder of that file, with the menu;
:: a .fhirbuildonce file runs the build directly. Run install again after moving _fhirbuild.bat.

SET "action=%~1"
IF "%action%"=="" SET "action=install"
IF /I "%action%"=="install" GOTO install
IF /I "%action%"=="uninstall" GOTO uninstall
ECHO Usage: _fhirbuild-install.bat [install [path of _fhirbuild.bat] ^| uninstall]
GOTO failed


:install
SET "target=%~2"
IF "%target%"=="" SET "target=%~dp0_fhirbuild.bat"
IF NOT EXIST "%target%" (
    ECHO _fhirbuild.bat was not found at %target%.
    ECHO Give its path: _fhirbuild-install.bat install ^<path of _fhirbuild.bat^>
    GOTO failed
)
FOR %%i IN ("%target%") DO SET "script_path=%%~fi"
CALL :register .fhirbuild HL7.FHIR.IGBuild "FHIR IG build" || GOTO failed
CALL :register .fhirbuildonce HL7.FHIR.IGBuildOnce "FHIR IG build (once)" || GOTO failed
ECHO Opening a .fhirbuild file now runs %script_path% in the folder that contains the file.
ECHO Opening a .fhirbuildonce file runs the build directly, without the menu.
ECHO If you move _fhirbuild.bat, run install again.
PAUSE
EXIT /B 0


:uninstall
CALL :unregister .fhirbuild HL7.FHIR.IGBuild || GOTO failed
CALL :unregister .fhirbuildonce HL7.FHIR.IGBuildOnce || GOTO failed
ECHO Removed the .fhirbuild and .fhirbuildonce associations. _fhirbuild.bat and the publisher are not touched.
PAUSE
EXIT /B 0


:failed
PAUSE
EXIT /B 1


:: Parameters: extension, program id, description. _fhirbuild.bat tells the file types apart by their extension.
:register
REG ADD "HKCU\Software\Classes\%~2" /ve /d "%~3" /f > NUL || GOTO register_failed
REG ADD "HKCU\Software\Classes\%~2\shell\open\command" /ve /d "\"%script_path%\" \"%%1\" %%*" /f > NUL || GOTO register_failed
REG ADD "HKCU\Software\Classes\%~1" /ve /d "%~2" /f > NUL || GOTO register_failed
EXIT /B 0
:register_failed
ECHO Could not register the %~1 file type.
EXIT /B 1

:: Parameters: extension, program id
:unregister
:: Leave the extension alone if it has been associated with something else in the meantime
REG QUERY "HKCU\Software\Classes\%~1" /ve 2> NUL | FINDSTR /L /E /C:" %~2" > NUL
IF NOT ERRORLEVEL 1 REG DELETE "HKCU\Software\Classes\%~1" /f > NUL 2>&1
REG DELETE "HKCU\Software\Classes\%~2" /f > NUL 2>&1
:: Entries that Windows adds by itself when such a file is opened
REG DELETE "HKCU\Software\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "%~2_%~1" /f > NUL 2>&1
REG DELETE "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\%~1\OpenWithProgids" /v "%~2" /f > NUL 2>&1
REG QUERY "HKCU\Software\Classes\%~2" > NUL 2>&1
IF ERRORLEVEL 1 EXIT /B 0
ECHO Could not remove the %~1 association.
EXIT /B 1
