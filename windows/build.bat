@echo off
setlocal
set "NASM=C:\Program Files\NASM\nasm.exe"
set "LINKER=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64\link.exe"
set "SDKLIB=C:\Program Files (x86)\Windows Kits\10\Lib\10.0.26100.0\um\x64"

"%NASM%" -f win64 "%~dp0xorcrypt.asm" -o "%~dp0xorcrypt.obj" || exit /b 1
"%LINKER%" /nologo /subsystem:console /entry:main "%~dp0xorcrypt.obj" /LIBPATH:"%SDKLIB%" kernel32.lib /out:"%~dp0xorcrypt.exe" || exit /b 1
del "%~dp0xorcrypt.obj"
echo Built: %~dp0xorcrypt.exe
