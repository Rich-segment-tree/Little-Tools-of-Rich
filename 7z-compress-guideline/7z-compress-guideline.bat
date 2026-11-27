:: Please save as ANSI and Windows CRLF
:: ==============================================================================
:: 【7-Zip 常用参数速查表】
:: ==============================================================================
:: 
:: 【基本格式与级别】
:: -t7z            指定压缩格式为 7z (压缩率最高)
:: -tzip           指定压缩格式为 zip (兼容性最好)
:: -mx=0           压缩级别：仅存储，不压缩，速度最快
:: -mx=1           压缩级别：极速压缩，速度快，体积较大
:: -mx=5           压缩级别：标准压缩，速度与体积均衡
:: -mx=9           压缩级别：极限压缩，耗时最长，体积最小
:: 
:: 【算法与核心参数】
:: -m0=LZMA2       指定主压缩算法为 LZMA2 (7z默认，支持多线程)
:: -m0=LZMA        指定主压缩算法为 LZMA (经典算法，压缩率好)
:: -m0=PPMd:mem=.. 指定主算法为 PPMd (纯文本/代码极限压缩，单线程)
:: -md=32m         字典大小设为 32 MB (越大压缩率越高，越吃内存)
:: -mfb=128        单词大小设为 128 (匹配长度，针对 LZMA 算法)
:: -ms=on          固实块模式：全固实，所有文件揉成一个大块压缩
:: -ms=off         固实块模式：不固实，每个文件独立压缩
:: -ms=512m        固实块模式：指定固实块大小为 512 MB
:: 
:: 【时间戳与属性保留】
:: -mtc=on         保留文件的“创建时间”
:: -mtm=on         保留文件的“修改时间”
:: -mta=on         保留文件的“最后访问时间”
:: -sdel           压缩成功后，自动删除被压缩的源文件
:: 
:: 【性能与线程】
:: -mmt=3          使用 3 个 CPU 线程进行压缩 (支持多线程的算法有效)
:: -mmt=on         自动使用所有可用的 CPU 线程
:: -mmt=off        强制使用单线程
:: 
:: 【日志与输出控制】
:: -bb0            日志级别：静默，不输出任何内部信息
:: -bb1            日志级别：基础，显示扫描信息和错误
:: -bb2            日志级别：详细，实时显示正在处理的每一个文件
:: -bb3            日志级别：调试，显示极其详细的内部技术信息
:: -bsp1           在控制台强制显示百分比进度条
:: -y              对所有提示回答“是”(Yes)，自动覆盖已有文件
:: 
:: 【其他实用功能】
:: -p123456        为压缩包设置解压密码为 "123456"
:: -v100m          创建分卷压缩包，每卷大小为 100 MB
:: -sfx            创建自解压程序 (.exe 格式)
:: -x!*.tmp        压缩时排除所有后缀名为 .tmp 的文件
:: -wD:\temp       指定 D:\temp 作为压缩时的临时工作目录
:: ==============================================================================

@echo off
setlocal enabledelayedexpansion
chcp 936 >nul 2>&1
title 7-Zip 自定义压缩脚本

:: ==========================================
:: 1. 配置 7-Zip 的安装路径
:: ==========================================
set "SevenZip=C:\Program Files\7-Zip\7z.exe"
if not exist "%SevenZip%" (
    echo [错误] 找不到 7z.exe，请修改脚本中的路径。
    pause
    exit /b
)

:: ==========================================
:: 2. 获取输入并统计个数
:: ==========================================
if "%~1"=="" (
    echo ===================================================
    echo 请将需要压缩的文件或文件夹直接拖入此窗口，然后按回车。
    echo ===================================================
    set /p "Targets= > "
    if "!Targets!"=="" (
        echo 未输入任何内容，程序退出。
        pause
        exit /b
    )
    call "%~f0" !Targets!
    exit /b
)

:: ==========================================
:: 3. 交互式选择压缩方案
:: ==========================================
:ChooseMethod
cls
echo ===================================================
echo 当前拖入/输入的顶层目标清单:
:: 修复：给变量加上双引号，防止路径中的括号破坏 for 循环
for %%A in (%*) do (
    if exist "%%~A\" (
        echo  [文件夹] "%%~A"
    ) else (
        echo  [文 件] "%%~A"
    )
)
echo ===================================================
echo 请选择压缩方案:
echo ===================================================
echo   1. PPMd 模式 - 纯文本/代码极端压缩 [256MB字典, 32单词]
echo   2. LZMA 模式 - 经典极限压缩 [32MB字典, 128单词, 3线程]
echo   3. 极速压缩 - 极速 LZMA2 [极速等级, 16MB字典, 3线程]
echo   4. 标准 ZIP - 兼容模式 [标准压缩, 3线程]
echo   5. 自定义参数 - 手动输入您想要的参数
echo ===================================================
set "Method="
set /p "Method=请输入选项 [1-5, 直接回车默认2]: "

if "!Method!"=="" set "Method=2"

set "BaseParams="
set "SolidParam="
set "DelParam="

if "!Method!"=="1" (
    set "BaseParams=-t7z -m0=PPMd:mem=256m:o=32 -mmt=3"
    goto ConfigSolid
)
if "!Method!"=="2" (
    set "BaseParams=-t7z -m0=LZMA -mx=9 -md=32m -mfb=128 -mmt=3"
    goto ConfigSolid
)
if "!Method!"=="3" (
    set "BaseParams=-t7z -mx=1 -md=16m -mmt=3"
    set "SolidParam=-ms=on"
    goto ConfigBB
)
if "!Method!"=="4" (
    set "BaseParams=-tzip -mx=5 -mmt=3"
    goto ConfigBB
)
if "!Method!"=="5" (
    echo.
    set /p "BaseParams=请输入自定义参数 [如 -t7z -mx=5 -md=16m]: "
    goto ConfigBB
)

echo 输入无效，将使用默认方案 2...
timeout /t 2 >nul
set "Method=2"
goto ChooseMethod

:: ==========================================
:: 4. 配置固实与删除原文件 (方案 1 和 2 专属)
:: ==========================================
:ConfigSolid
echo.
echo [配置固实块] 固实块越大，压缩率越高，但解压单个文件越慢。
echo   1. 整个压缩包共享一个固实块 [-ms=on]
echo   2. 指定固实块大小 [例如 512m, 1g]
echo   3. 不固实 - 每个文件独立压缩 [-ms=off]
set "SolidChoice="
set /p "SolidChoice=请选择 [1/2/3, 直接回车默认1]: "

if "!SolidChoice!"=="" set "SolidChoice=1"
if "!SolidChoice!"=="1" set "SolidParam=-ms=on"
if "!SolidChoice!"=="2" (
    set "SolidSize="
    set /p "SolidSize=请输入固实块大小 [例如 512m]: "
    if "!SolidSize!"=="" set "SolidSize=512m"
    set "SolidParam=-ms=!SolidSize!"
)
if "!SolidChoice!"=="3" set "SolidParam=-ms=off"

:ConfigDelete
echo.
echo [是否删除原文件] 压缩成功后，是否删除被压缩的原文件？
set "DelChoice="
set /p "DelChoice=请输入 [Y/N, 直接回车默认N]: "
if /i "!DelChoice!"=="Y" set "DelParam=-sdel"

:: ==========================================
:: 4.5 配置输出详细度 (精细控制)
:: ==========================================
:ConfigBB
echo.
echo [输出详细度] 请选择控制台显示程度：
echo   0. 极简静默 - 只有一根百分比进度条 [-bsp1]
echo   1. 标准基础 - 显示扫描信息+进度条+错误 [-bb1 -bsp1]
echo   2. 详细文件 - 显示当前正在压的每一个文件 [-bb2]
echo   3. 调试模式 - 显示所有内部技术信息 [-bb3]
set "BBChoice="
set /p "BBChoice=请选择 [0/1/2/3, 直接回车默认1]: "

if "!BBChoice!"=="" set "BBChoice=1"

if "!BBChoice!"=="0" set "BBParam=-bb0 -bsp1"
if "!BBChoice!"=="1" set "BBParam=-bb1 -bsp1"
if "!BBChoice!"=="2" set "BBParam=-bb2"
if "!BBChoice!"=="3" set "BBParam=-bb3"

:: ==========================================
:: 5. 展示完整参数与含义
:: ==========================================
:ShowParams
set "Params=!BaseParams! !SolidParam! !DelParam! -mtc=on -mtm=on -mta=on !BBParam!"

echo.
echo ===================================================
echo                 当前参数配置说明
echo ===================================================

if "!Method!"=="1" echo 压缩算法: PPMd [256MB字典, 单线程]
if "!Method!"=="2" echo 压缩算法: LZMA [极限mx=9, 32MB字典, 3线程]
if "!Method!"=="3" echo 压缩算法: LZMA2 [极速mx=1, 16MB字典, 3线程]
if "!Method!"=="4" echo 压缩格式: ZIP [标准压缩]
if "!Method!"=="5" echo 自定义参数模式

if "!SolidParam!"=="-ms=on" echo 固实模式: 全固实 [-ms=on]
if "!SolidParam!"=="-ms=off" echo 固实模式: 不固实 [-ms=off]
if not "!SolidParam!"=="" if not "!SolidParam!"=="-ms=on" if not "!SolidParam!"=="-ms=off" (
    echo 固实模式: 指定大小 [!SolidParam!]
)
if "!DelParam!"=="-sdel" echo 附加选项: 压缩后删除原文件 [-sdel]

echo 时间戳: 保留全部时间 [-mtc=on -mtm=on -mta=on]

if "!BBChoice!"=="0" echo 输出详细度: 极简静默 [-bb0 -bsp1]
if "!BBChoice!"=="1" echo 输出详细度: 标准基础 [-bb1 -bsp1]
if "!BBChoice!"=="2" echo 输出详细度: 详细文件 [-bb2]
if "!BBChoice!"=="3" echo 输出详细度: 调试模式 [-bb3]

echo.
echo 完整命令行参数:
echo !Params!
echo ===================================================
pause

:: ==========================================
:: 6. 分流执行
:: ==========================================
set "Count=0"
for %%A in (%*) do set /a Count+=1

if %Count% equ 1 goto SingleTarget
if %Count% gtr 1 goto MultiTarget

:SingleTarget
:: ---- 单个目标逻辑 ----
set "OutDir=%~dp1"
if exist "%~1\" (
    set "OutName=%~nx1.7z"
) else (
    set "OutName=%~n1.7z"
)
:: ZIP 格式检测：字符串替换替代 findstr 管道，防止子进程转义问题
set "ParamsCheck=!Params!"
if not "!ParamsCheck:-tzip=!"=="!ParamsCheck!" set "OutName=!OutName:.7z=.zip!"
set "OutputFile=!OutDir!!OutName!"

echo.
echo 检测到单个目标，直接以原名称打包。
echo 输出: "!OutputFile!"
echo.
"%SevenZip%" a !Params! "!OutputFile!" "%~1"

if errorlevel 1 (
    echo.
    echo [警告] 压缩失败或被意外中断！
    if exist "!OutputFile!" (
        echo 正在清理未完成的文件: "!OutputFile!"
        del /f /q "!OutputFile!"
    )
)
goto End

:MultiTarget
:: ---- 多个目标逻辑 ----
echo.
echo ===================================================
echo 检测到多个目标。
echo ===================================================
echo 请选择压缩方式:
echo   1. 分别压缩 - 每个目标单独生成一个包，以自身命名
echo   2. 合并压缩 - 全部打包进一个包
echo   3. 取消
echo ===================================================
set "Choice="
set /p "Choice=请输入选项 [1/2/3]: "

if "!Choice!"=="1" goto MultiSeparate
if "!Choice!"=="2" goto MultiMerge
if "!Choice!"=="3" exit /b
echo 输入无效，程序退出。
pause
exit /b

:MultiSeparate
:: ---- 多个目标：分别压缩 ----
echo.
echo 正在分别压缩...
for %%I in (%*) do (
    set "OutDir=%%~dpI"
    if exist "%%~I\" (
        set "OutName=%%~nxI.7z"
    ) else (
        set "OutName=%%~nI.7z"
    )
    set "ParamsCheck=!Params!"
    if not "!ParamsCheck:-tzip=!"=="!ParamsCheck!" set "OutName=!OutName:.7z=.zip!"
    set "OutputFile=!OutDir!!OutName!"
    
    echo 正在压缩: "%%~I" -^> "!OutputFile!"
    
    "%SevenZip%" a !Params! "!OutputFile!" "%%~I"
    
    if errorlevel 1 (
        echo [警告] 压缩 "%%~I" 失败或被意外中断！
        if exist "!OutputFile!" del /f /q "!OutputFile!"
    )
)
goto End

:MultiMerge
:: ---- 多个目标：合并压缩 ----
echo.
set "CustomName="
set /p "CustomName=请输入压缩包名称 [不含扩展名, 直接回车默认使用当前时间]: "

:: 生成默认时间戳名称：使用 WMIC 避免系统区域设置导致斜杠问题
set "dt="
for /f "tokens=2 delims==" %%a in ('wmic os get localdatetime /value 2^>nul') do set "dt=%%a"
if defined dt (
    set "DefaultName=Merged_!dt:~0,4!!dt:~4,2!!dt:~6,2!_!dt:~8,2!!dt:~10,2!!dt:~12,2!"
) else (
    set "YYYY=%date:~0,4%"
    set "MM=%date:~5,2%"
    set "DD=%date:~8,2%"
    set "HH=%time:~0,2%"
    set "Min=%time:~3,2%"
    set "SS=%time:~6,2%"
    set "HH=!HH: =0!"
    set "DefaultName=Merged_!YYYY!!MM!!DD!_!HH!!Min!!SS!"
)

:: ★ 关键修复：先去双引号必须在括号外部执行，否则会导致括号匹配彻底崩溃
set "TempName=!CustomName!"
set "CustomName=!TempName:"=!"

if "!CustomName!"=="" (
    set "OutName=!DefaultName!.7z"
) else (
    rem 自动剥离用户输入的 .7z 或 .zip 后缀
    if /i "!CustomName:~-4!"==".zip" set "CustomName=!CustomName:~0,-4!"
    if /i "!CustomName:~-3!"==".7z"  set "CustomName=!CustomName:~0,-3!"
    rem 防止用户只输入后缀导致主名为空
    if "!CustomName!"=="" (
        set "OutName=!DefaultName!.7z"
    ) else (
        set "OutName=!CustomName!.7z"
    )
)

:: 如果选择的是 ZIP 格式，自动替换后缀
set "ParamsCheck=!Params!"
if not "!ParamsCheck:-tzip=!"=="!ParamsCheck!" set "OutName=!OutName:.7z=.zip!"

set "OutDir=%~dp1"
set "OutputFile=!OutDir!!OutName!"

echo.
echo 正在合并压缩...
echo 输出: "!OutputFile!"
echo.
"%SevenZip%" a !Params! "!OutputFile!" %*

if errorlevel 1 (
    echo.
    echo [警告] 压缩失败或被意外中断！
    if exist "!OutputFile!" (
        echo 正在清理未完成的文件: "!OutputFile!"
        del /f /q "!OutputFile!"
    )
)
goto End

:End
echo.
echo ===================================================
echo 操作完成！
echo ===================================================
pause