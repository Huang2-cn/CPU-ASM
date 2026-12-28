@echo off
cd %~dp0
set TMP=.\temp\tmp.bin

if "%~1" == "" (
	echo 用法：make.bat 输出文件名 [nodel]
	echo 注：nodel用于保存中途文件，是可选参数。
	goto endian
	)

if not exist temp\ (
	mkdir temp
	)
	
del /f /s /q %~1>nul
.\tool\VER.exe
.\tool\nasm -f bin .\src\Loader.asm -o %TMP% -l .\temp\16.log -i .\src\include -w-label-redef-late
if not exist %TMP% (
	echo 编译发生错误
	goto endian
	)
.\tool\cut %TMP%
copy /b "%TMP%" "%~1" >nul
if %errorlevel% neq 0 (
	echo 复制文件失败！
	)
if "%~2" == "-nodel" (
	goto suc
	)
del /f /s /q %TMP% >nul
:suc
echo 成功编译！
:endian