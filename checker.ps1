Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression -EA 0
Add-Type -AssemblyName System.IO.Compression.FileSystem -EA 0
[Windows.Forms.Application]::EnableVisualStyles()
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$script:hrs = 24
$script:isAdm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$script:rpt = @{
    Crit   = New-Object 'Collections.Generic.List[string]'
    Tamper = New-Object 'Collections.Generic.List[string]'
    Warn   = New-Object 'Collections.Generic.List[string]'
}
$script:cheatRx = 'killaura|aimassist|triggerbot|autoclick|opautoclick|gsautoclick|speedautoclick|tinytask|autohotkey|keyran|macrogamer|xmouse|xmbutton|clumsy|netlimiter|lagswitch|cheatengine|extremeinjector|xenos|ghinjector|vape|slinky|drip|doomsday|exloader|celestial|nursultan|expensive|wexside|catlavan|wurst|meteor|aristois|liquidbounce|baritone|freecam|xray|anchormacro|autoanchor|crystalaura|autototem|prestige|boze|rusherhack|futureclient|selfdestruct|francium|liminar|deltaclient|haruka|avalone|whiteghost|nevermore|backtrack|fakelag'
$script:cleanRx = 'fsutil\s+usn\s+deletejournal|wevtutil\s+cl|Clear-EventLog|sc\s+(stop|config).*(SysMain|PcaSvc|DPS|EventLog|bam)|reg\s+(delete|add).*(Prefetch|bam|UserAssist|Store)|EnablePrefetcher'

function addR([string]$k, [string]$m) {
    if ($m -and -not $script:rpt[$k].Contains($m)) { [void]$script:rpt[$k].Add($m) }
}
function clearR {
    $script:rpt.Crit.Clear(); $script:rpt.Tamper.Clear(); $script:rpt.Warn.Clear()
}

$cBg     = [Drawing.Color]::FromArgb(16, 19, 26)
$cSide   = [Drawing.Color]::FromArgb(22, 26, 36)
$cCard   = [Drawing.Color]::FromArgb(28, 33, 46)
$cTerm   = [Drawing.Color]::FromArgb(11, 13, 18)
$cBtn    = [Drawing.Color]::FromArgb(40, 48, 66)
$cBlue   = [Drawing.Color]::FromArgb(46, 108, 224)
$cGreen  = [Drawing.Color]::FromArgb(34, 158, 92)
$cTeal   = [Drawing.Color]::FromArgb(24, 138, 128)
$cOrange = [Drawing.Color]::FromArgb(196, 104, 28)
$cRed    = [Drawing.Color]::FromArgb(185, 55, 65)
$cText   = [Drawing.Color]::FromArgb(232, 237, 246)
$cMuted  = [Drawing.Color]::FromArgb(150, 162, 184)

$fTitle = New-Object Drawing.Font('Segoe UI', 12, [Drawing.FontStyle]::Bold)
$fSec   = New-Object Drawing.Font('Segoe UI', 10, [Drawing.FontStyle]::Bold)
$fBtn   = New-Object Drawing.Font('Segoe UI', 9, [Drawing.FontStyle]::Bold)
$fText  = New-Object Drawing.Font('Segoe UI', 8.8)
$fMono  = New-Object Drawing.Font('Consolas', 9.2)

$script:logColors = @{
    'White'    = [Drawing.Color]::FromArgb(230, 236, 245)
    'Gray'     = [Drawing.Color]::FromArgb(148, 158, 178)
    'DarkGray' = [Drawing.Color]::FromArgb(100, 110, 128)
    'Cyan'     = [Drawing.Color]::FromArgb(86, 204, 242)
    'DarkCyan' = [Drawing.Color]::FromArgb(65, 165, 210)
    'Green'    = [Drawing.Color]::FromArgb(72, 219, 130)
    'Yellow'   = [Drawing.Color]::FromArgb(250, 204, 75)
    'Red'      = [Drawing.Color]::FromArgb(255, 95, 95)
    'Magenta'  = [Drawing.Color]::FromArgb(215, 125, 255)
}

function wLog([string]$text, [string]$color = 'White', $target = $null) {
    $box = if ($target) { $target } else { $script:rtbMain }
    $col = if ($script:logColors.ContainsKey($color)) { $script:logColors[$color] } else { $script:logColors['White'] }
    $box.SelectionStart = $box.TextLength
    $box.SelectionLength = 0
    $box.SelectionColor = $col
    $box.AppendText("$text`r`n")
    $box.ScrollToCaret()
    [Windows.Forms.Application]::DoEvents()
}

function Run-RemotePs1([string]$title, [string]$url) {
    try {
        $su = $url -replace "'",""
        $st = $title -replace "'","" -replace '"',''
        $arg = "-NoExit -ExecutionPolicy Bypass -Command `"[Net.ServicePointManager]::SecurityProtocol=3072; `$Host.UI.RawUI.WindowTitle='$st'; Write-Host 'Запуск: $st' -ForegroundColor Cyan; Invoke-Expression (Invoke-RestMethod '$su')`""
        Start-Process powershell.exe -ArgumentList $arg
    } catch {
        [Windows.Forms.MessageBox]::Show("Ошибка запуска $title`: $($_.Exception.Message)", "FEELZ SS HUB")
    }
}

function Open-Url([string]$url) {
    try { Start-Process $url } catch {
        [Windows.Forms.MessageBox]::Show("Не удалось открыть ссылку: $url", "FEELZ SS HUB")
    }
}

function New-FlatBtn([string]$txt, [int]$x, [int]$y, [int]$w, [int]$h, $bg, $fg = $null) {
    $b = New-Object Windows.Forms.Button
    $b.Text = $txt
    $b.Location = New-Object Drawing.Point($x, $y)
    $b.Size = New-Object Drawing.Size($w, $h)
    $b.FlatStyle = [Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $bg
    $b.ForeColor = if ($fg) { $fg } else { $cText }
    $b.Font = $fBtn
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    return $b
}

# ==================== ФУНКЦИИ ПРОВЕРОК ====================
function f1 {
    if (-not ('HScan3' -as [type])) {
        Add-Type 'using System;using System.Collections.Generic;using System.Diagnostics;using System.IO;using System.Runtime.InteropServices;using System.Text;using System.Threading.Tasks;public static class HScan3{delegate bool EnumWinProc(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(EnumWinProc fn,IntPtr l);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetClassName(IntPtr h,StringBuilder s,int c);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetWindowText(IntPtr h,StringBuilder s,int c);[DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out int pid);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);[DllImport("ntdll.dll")]static extern int NtQuerySystemInformation(int c,IntPtr b,int l,out int r);[DllImport("kernel32.dll")]static extern IntPtr OpenProcess(uint a,bool i,int p);[DllImport("kernel32.dll")]static extern IntPtr GetCurrentProcess();[DllImport("kernel32.dll")]static extern bool DuplicateHandle(IntPtr s,IntPtr h,IntPtr t,out IntPtr o,uint a,bool i,uint f);[DllImport("kernel32.dll")]static extern uint GetFileType(IntPtr h);[DllImport("kernel32.dll",CharSet=CharSet.Unicode)]static extern uint GetFinalPathNameByHandleW(IntPtr h,StringBuilder s,uint c,uint f);[DllImport("kernel32.dll")]static extern bool CloseHandle(IntPtr h);public static Dictionary<int,string> McWins(){var d=new Dictionary<int,string>();var cs=new StringBuilder(128);var ts=new StringBuilder(256);EnumWindows(delegate(IntPtr h,IntPtr l){cs.Clear();if(GetClassName(h,cs,cs.Capacity)>0){string cl=cs.ToString();if(cl=="GLFW30"||cl=="LWJGL"||cl=="SunAwtFrame"){ts.Clear();GetWindowText(h,ts,ts.Capacity);string ti=ts.ToString();if(cl=="SunAwtFrame"&&ti.IndexOf("Minecraft",StringComparison.OrdinalIgnoreCase)<0)return true;int pid;GetWindowThreadProcessId(h,out pid);if(pid>0){bool vis=IsWindowVisible(h);string info=(vis?"":"[ТРЕЙ/СКРЫТО] ")+cl+(ti.Length>0?": "+ti:"");if(!d.ContainsKey(pid)||(ti.Length>0&&(vis||!d[pid].Contains(": "))))d[pid]=info;}}}return true;},IntPtr.Zero);return d;}static string PathOf(IntPtr d){try{if(GetFileType(d)==1){var sb=new StringBuilder(1024);uint l=GetFinalPathNameByHandleW(d,sb,(uint)sb.Capacity,0);if(l>0&&l<sb.Capacity){string p=sb.ToString();if(p.StartsWith("\\\\?\\UNC\\"))return "\\\\"+p.Substring(8);if(p.StartsWith("\\\\?\\"))return p.Substring(4);return p;}}}finally{CloseHandle(d);}return null;}public static string[] Files(int pid){IntPtr hp=OpenProcess(0x40,false,pid);if(hp==IntPtr.Zero)return null;var res=new HashSet<string>(StringComparer.OrdinalIgnoreCase);IntPtr buf=IntPtr.Zero;try{using(var fs=new FileStream(typeof(object).Assembly.Location,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete)){IntPtr mh=fs.SafeFileHandle.DangerousGetHandle();int mp=Process.GetCurrentProcess().Id,sz=0x200000,rl=0,st=0,ps=IntPtr.Size,es=ps*3+16,ft=-1;for(int k=0;k<12;k++){buf=Marshal.AllocHGlobal(sz);st=NtQuerySystemInformation(64,buf,sz,out rl);if(st!=unchecked((int)0xC0000004))break;Marshal.FreeHGlobal(buf);buf=IntPtr.Zero;sz=Math.Max(sz*2,rl+0x100000);}if(st!=0||buf==IntPtr.Zero)return new string[0];long n=Marshal.ReadIntPtr(buf).ToInt64(),b0=buf.ToInt64()+ps*2;for(long i=0;i<n;i++){IntPtr c=new IntPtr(b0+i*es);if(Marshal.ReadIntPtr(c,ps).ToInt64()==mp&&Marshal.ReadIntPtr(c,ps*2)==mh){ft=(ushort)Marshal.ReadInt16(c,ps*3+6);break;}}if(ft<0)return new string[0];IntPtr cp=GetCurrentProcess();for(long i=0;i<n;i++){IntPtr c=new IntPtr(b0+i*es);if(Marshal.ReadIntPtr(c,ps).ToInt64()!=pid||(ushort)Marshal.ReadInt16(c,ps*3+6)!=ft)continue;uint ac=(uint)Marshal.ReadInt32(c,ps*3);IntPtr d;if(!DuplicateHandle(hp,Marshal.ReadIntPtr(c,ps*2),cp,out d,0,false,2))continue;string p=null;if(ac==0x12019f||ac==0x1a019f||ac==0x120189){IntPtr dc=d;var t=Task.Run(()=>PathOf(dc));if(t.Wait(25))p=t.Result;}else{p=PathOf(d);}if(p!=null)res.Add(p);}}}finally{if(buf!=IntPtr.Zero)Marshal.FreeHGlobal(buf);CloseHandle(hp);}var a=new string[res.Count];res.CopyTo(a);return a;}}'
    }
    $mcWins = [HScan3]::McWins()
    $w = @{}; try { gcim Win32_Process -EA Stop | % { $w[[int]$_.ProcessId] = $_.CommandLine } } catch {}
    $wd = [regex]::Escape($env:WINDIR)
    wLog "`r`n=== [1] MINECRAFT (ВСЕ КЛИЕНТЫ/ТРЕЙ), JVM, MODRINTH SHA-1 И DLL ===" 'Cyan'
    foreach ($ev in @('JAVA_TOOL_OPTIONS','_JAVA_OPTIONS','JDK_JAVA_OPTIONS')) {
        foreach ($sc in @('Process','User','Machine')) {
            $val = [Environment]::GetEnvironmentVariable($ev, $sc)
            if ($val) {
                wLog "  ! ENV [$sc] $ev = $val" 'Red'
                addR 'Crit' "Переменная окружения Java [$sc]: $ev=$val"
            }
        }
    }
    $susP = @(Get-Process -EA 0 | ? { $_.ProcessName -match $script:cheatRx -or $_.MainWindowTitle -match $script:cheatRx })
    if ($susP.Count -gt 0) {
        wLog "  ! ПОДОЗРИТЕЛЬНЫЕ ЗАПУЩЕННЫЕ ПРОЦЕССЫ ($($susP.Count)):" 'Red'
        foreach ($sp in $susP) {
            $spP = try { $sp.MainModule.FileName } catch { '' }
            wLog "    ! $($sp.ProcessName) (PID $($sp.Id)) | $($sp.MainWindowTitle) | $spP" 'Red'
            addR 'Crit' "Запущен подозрительный процесс (п.2.1): $($sp.ProcessName) [$($sp.MainWindowTitle)]"
        }
    }
    $ok = 0
    foreach ($p in (Get-Process -EA 0)) {
        $c = $w[$p.Id]
        if ($c -match 'GradleDaemon|org\.gradle\.|nogui') { continue }
        $hasWin = $mcWins.ContainsKey($p.Id)
        $winInfo = if ($hasWin) { $mcWins[$p.Id] } else { $p.MainWindowTitle }
        $isJ = $p.ProcessName -match '^java'
        $isW = ($p.MainWindowTitle -match 'Minecraft|Lunar|Badlion|Feather|LabyMod|Forge|Fabric|NeoForge|OptiFine|Cristalix|VimeWorld|Salwyrr' -and $p.MainWindowTitle -notmatch 'Launcher' -and $p.ProcessName -notmatch 'chrome|msedge|firefox|opera|yandex|brave|discord|telegram|explorer|code|obs|anydesk|rustdesk|teamviewer|powershell|cmd|wt|notepad')
        $isC = ($c -match '--gameDir|--accessToken|lwjgl|net\.minecraft|KnotClient|BootstrapLauncher|launchwrapper|TargetDirectory|EntryPoint')
        if (-not ($hasWin -or $isJ -or $isW -or $isC)) { continue }
        $f = [HScan3]::Files($p.Id)
        if ($null -eq $f) {
            if ($hasWin -or $isW -or $isC) {
                $ok = 1
                wLog "  [$($p.ProcessName) | PID $($p.Id) | $winInfo] Нет доступа (нужны права админа)" 'Red'
                addR 'Tamper' "Нет доступа к процессу $($p.ProcessName) (запусти от админа)"
            }
            continue
        }
        $hasJvmMod = $false
        if ($hasWin -and -not ($isJ -or $isC -or $isW)) {
            try { $hasJvmMod = [bool]($p.Modules | ? { $_.ModuleName -match '^(jvm|lwjgl|glfw)' } | select -First 1) } catch {}
        }
        $hasMcFile = [bool]($f | ? { $_ -match 'lwjgl|glfw|\\logs\\(?:latest|debug|fml-client-latest)\.log$|\\(?:user-)?mods(?:\\[^\\]+)?\\[^\\]+\.jar$|\\saves\\|\\resourcepacks\\|\\options\.txt$' } | select -First 1)
        if (-not ($isC -or $isW -or $hasMcFile -or ($hasWin -and ($isJ -or $hasJvmMod)))) { continue }
        $m = @(); $ej = @(); $fl = @(); $gd = $null
        $m += @($f | ? { $_ -match '\\(?:user-)?mods(?:\\[^\\]+)?\\[^\\]+\.jar$' -and $_ -notmatch '\\(?:offline\\multiver|libraries|runtime|jre[^\\]*|jdk[^\\]*|java-runtime[^\\]*|versions|assets|\.fabric\\remappedJars|\.mixin\.out)\\' } | % {
            $d = Split-Path $_ -Parent
            if ($d -match '^(.*\\(?:user-)?mods)\\\.') { $Matches[1] } else { $d }
        })
        if ($c) {
            [regex]::Matches($c, '(?:^|\s)(?:"(-(?:javaagent|agentlib|agentpath|Xbootclasspath|XX:\+DisableAttachMechanism|XX:\+EnableDynamicAgentLoading|XX:SharedArchiveFile|-patch-module|D(?:fabric|quilt|loader)\.addMods|Dfabric\.gameJarPath|Dfml\.modsDir)[^"]*)"|(-(?:javaagent|agentlib|agentpath|Xbootclasspath|XX:\+DisableAttachMechanism|XX:\+EnableDynamicAgentLoading|XX:SharedArchiveFile|-patch-module|D(?:fabric|quilt|loader)\.addMods|Dfabric\.gameJarPath|Dfml\.modsDir)(?:[^\s"]|"[^"]*")*))') | % {
                $x = "$($_.Groups[1].Value)$($_.Groups[2].Value)"
                $fl += $x
                if ($x -match '^-javaagent:"?([^"=]+)') { $ej += $Matches[1].Trim('"',' ') }
            }
            [regex]::Matches($c, '(?:"-D(?:fabric|quilt|loader)\.addMods=([^"]+)"|-D(?:fabric|quilt|loader)\.addMods=(?:"([^"]+)"|([^\s"]+))|--modsDir[=\s]+(?:"([^"]+)"|([^\s"]+))|-Dfml\.modsDir=(?:"([^"]+)"|([^\s"]+)))') | % {
                $v = "$($_.Groups[1].Value)$($_.Groups[2].Value)$($_.Groups[3].Value)$($_.Groups[4].Value)$($_.Groups[5].Value)$($_.Groups[6].Value)$($_.Groups[7].Value)"
                $v -split ';' | % {
                    $x = $_.Trim('"',' ')
                    if ($x -and $x -notmatch '\\offline\\multiver|\\libraries\\') {
                        if ($x.StartsWith('@') -and [IO.File]::Exists($x.Substring(1))) {
                            gc $x.Substring(1) -EA 0 | % { $y = $_.Trim('"',' '); if ($y -and $y -notmatch '\\offline\\multiver|\\libraries\\') { if ($y -match '\.jar$') { $m += Split-Path $y -Parent; $ej += $y } else { $m += $y } } }
                        } elseif ($x -match '\.jar$') { $m += Split-Path $x -Parent; $ej += $x } else { $m += $x }
                    }
                }
            }
        }
        $logFile = $f | ? { $_ -match '\\logs\\(?:blclient\\.*)?(?:latest|fml-client-latest)\.log$' -and $_ -notmatch 'launcher' } | select -First 1
        if (-not $logFile) { $logFile = $f | ? { $_ -match '\\logs\\(?:blclient\\.*)?[^\\]+\.log$' -and $_ -notmatch 'launcher' } | select -First 1 }
        if ($logFile -and $logFile -match '^(.*)\\logs\\') { $gd = $Matches[1] }
        if (!$gd) { $h = $f | ? { $_ -match '\\(?:saves|resourcepacks|shaderpacks|config|crash-reports|screenshots)\\|\\options\.txt$' } | select -First 1; if ($h -and $h -match '^(.*)\\(?:saves|resourcepacks|shaderpacks|config|crash-reports|screenshots|options\.txt)(?:\\|$)') { $gd = $Matches[1] } }
        if (!$gd -and $c -match '--gameDir[=\s]+(?:"([^"]+)"|(.+?)(?=\s+--|\s+-D|\s*$))') {
            $g = "$($Matches[1])$($Matches[2])".Trim('"',' ')
            if ([IO.Path]::IsPathRooted($g)) { $gd = $g }
            else {
                $cwd = $f | ? { [IO.Directory]::Exists($_) -and $_ -notmatch '\\Windows|\\System32' } | select -First 1
                if ($cwd) { try { $gd = [IO.Path]::GetFullPath((Join-Path $cwd $g)) } catch {} }
            }
        }
        if (!$gd -and $c -match '-Dminecraft\.applet\.TargetDirectory=(?:"([^"]+)"|([^\s"]+))') { $gd = "$($Matches[1])$($Matches[2])".Trim('"',' ') }
        if (!$gd) { $gd = $f | ? { $_ -notmatch '\\Windows|\\Program Files|\\Temp' -and [IO.Directory]::Exists($_) -and ([IO.File]::Exists("$_\options.txt") -or [IO.Directory]::Exists("$_\mods") -or [IO.Directory]::Exists("$_\saves") -or [IO.Directory]::Exists("$_\logs")) } | select -First 1 }
        if (!$gd -and $c -match 'library\.path=(?:"([^";]+)|([^\s";]+))') {
            $par = Split-Path "$($Matches[1])$($Matches[2])".TrimEnd('\','/') -Parent
            $gd = @("$par\minecraft","$par\.minecraft") | ? { [IO.Directory]::Exists($_) } | select -First 1
        }
        if (!$gd) { $gd = "$env:APPDATA\.minecraft" }
        $gd = $gd.Replace('/','\').TrimEnd('\')
        $m = @($m | ? { $_ } | % { $_.Replace('/','\').TrimEnd('\') } | sort -Unique)
        $gdMods = "$gd\mods"
        if ($m.Count -eq 0) { $m += $gdMods }
        elseif ([IO.Directory]::Exists($gdMods)) {
            $alreadyInGd = [bool]($m | ? { $_.StartsWith($gdMods, [StringComparison]::OrdinalIgnoreCase) } | select -First 1)
            $isDefaultMc = $gd.Equals("$env:APPDATA\.minecraft", [StringComparison]::OrdinalIgnoreCase)
            if (-not $alreadyInGd -and -not $isDefaultMc) { $m += $gdMods }
        }
        if (($c -match 'feather' -or $winInfo -match 'Feather') -and [IO.Directory]::Exists("$env:APPDATA\.feather\user-mods")) { $m += "$env:APPDATA\.feather\user-mods" }
        if (($c -match 'labymod' -or $winInfo -match 'LabyMod') -and [IO.Directory]::Exists("$gd\labymod-neo\addons")) { $m += "$gd\labymod-neo\addons" }
        $m = @($m | ? { $_ } | % { $_.Replace('/','\').TrimEnd('\') } | sort -Unique)
        $fl = @($fl | ? { $_ } | sort -Unique)
        $ok = 1
        wLog "`r`n  [$winInfo | $($p.ProcessName) | PID $($p.Id)]" 'Cyan'
        $pp = try { $p.MainModule.FileName } catch { '' }
        if ($pp) {
            $jsg = Get-AuthenticodeSignature $pp -EA 0
            $jst = if ($jsg) { $jsg.Status.ToString() } else { 'NoSig' }
            $jcn = if ($jsg -and $jsg.Status -eq 'Valid' -and $jsg.SignerCertificate.Subject -match 'CN=(?:"([^"]+)"|([^,]+))') { "$($Matches[1])$($Matches[2])" } else { $jst }
            $jcol = if ($pp -match '\\(?:Temp|Downloads|Desktop)\\' -or $jst -ne 'Valid') { 'Yellow' } else { 'Gray' }
            wLog "  BIN:  $pp  [Подпись: $jcn]" $jcol
            if ($pp -match '\\(?:Temp|Downloads|Desktop)\\') { addR 'Warn' "Процесс игры запущен из нестандартной папки: $pp" }
            if ($jst -ne 'Valid') { addR 'Warn' "Исполняемый файл игры/Java не подписан ($jst): $pp" }
        }
        wLog "  GAME: $gd" 'Gray'
        foreach ($md in $m) {
            if ([IO.Directory]::Exists($md)) {
                $mt = ([IO.DirectoryInfo]$md).LastWriteTime
                $mts = $mt.ToString('yyyy-MM-dd HH:mm:ss')
                wLog "  MODS: $md  (папка изм: $mts)" 'Green'
                if ($mt -ge (Get-Date).AddMinutes(-30)) { addR 'Warn' "Папка mods изменялась менее 30 мин назад ($mts): $md" }
                if ($script:chkOpenMods.Checked) { Start-Process explorer.exe -ArgumentList "`"$md`"" }
            } else {
                wLog "  MODS: $md (папки нет)" 'Yellow'
                if ($script:chkOpenMods.Checked -and [IO.Directory]::Exists($gd)) { Start-Process explorer.exe -ArgumentList "`"$gd`"" }
            }
        }
        if (!$c) { wLog "  ФЛАГИ: CommandLine не прочитан" 'Yellow' }
        elseif ($fl.Count -gt 0) {
            wLog "  ФЛАГИ JVM ($($fl.Count)):" 'Red'
            foreach ($fx in $fl) {
                wLog "    ! $fx" 'Red'
                if ($fx -match 'DisableAttachMechanism') { addR 'Tamper' "Флаг -XX:+DisableAttachMechanism (скрытие JVM от диагностики)" }
                elseif ($fx -notmatch 'authlib-injector|lunar') { addR 'Crit' "Подозрительный флаг JVM: $fx" }
            }
        } else { wLog "  ФЛАГИ JVM: подозрительных флагов не найдено" 'Gray' }
        if ($logFile -and [IO.File]::Exists($logFile)) {
            try {
                $fs = [IO.File]::Open($logFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
                $sr = New-Object IO.StreamReader($fs); $lt = $sr.ReadToEnd(); $sr.Close(); $fs.Close()
                $conns = @([regex]::Matches($lt, 'Connecting to ([^\r\n,]+),\s*(\d+)') | % { "$($_.Groups[1].Value):$($_.Groups[2].Value)" } | sort -Unique)
                foreach ($cn in $conns) {
                    if ($cn -match '^(127\.|192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.|localhost)') {
                        wLog "  ! ЛОГ ПРОКСИ: Connecting to $cn" 'Red'
                        addR 'Crit' "Подключение к локальному IP в latest.log (возможен прокси-чит, п.2.1): $cn"
                    }
                }
                if ($lt -match 'A Java agent has been loaded dynamically[^\r\n]*') {
                    wLog "  ! ЛОГ АГЕНТ: $($Matches[0])" 'Red'
                    addR 'Crit' "Динамическая загрузка Java-агента в latest.log: $($Matches[0])"
                }
            } catch {}
        }
        try {
            $locTcp = @(Get-NetTCPConnection -OwningProcess $p.Id -State Established -EA Stop | ? { $_.RemoteAddress -match '^(127\.|192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.)' -and $_.RemotePort -ne 443 })
            foreach ($tc in $locTcp) {
                wLog "  ! СЕТЬ ИГРЫ (локальный порт): -> $($tc.RemoteAddress):$($tc.RemotePort)" 'Yellow'
                if ($tc.RemotePort -eq 25565) { addR 'Crit' "Игра подключена к локальному 25565 (прокси-чит): $($tc.RemoteAddress):25565" }
            }
        } catch {}
        $openJars = @(@($f | ? { ($_ -match '\\(?:user-)?mods(?:\\[^\\]+)?\\[^\\]+\.jar$' -and $_ -notmatch '\\offline\\multiver\\') -or ($_ -match '\.jar$' -and $_ -notmatch '\\(?:libraries|runtime|jre[^\\]*|jdk[^\\]*|java-runtime[^\\]*|offline\\multiver|versions|assets|natives|bin|\.fabric\\remappedJars|\.mixin\.out)\\') }) + $ej | ? { $_ } | % { $_.Replace('/','\') } | sort -Unique)
        $openSet = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($oj in $openJars) { [void]$openSet.Add($oj) }
        $diskJars = @()
        foreach ($md in $m) {
            if ([IO.Directory]::Exists($md)) {
                $diskJars += @(gci $md -Filter '*.jar' -File -Force -Recurse -Depth 1 -EA 0 | ? { $_.FullName -notmatch '\\\.fabric\\|\\\.cache\\' } | % { $_.FullName })
            }
        }
        $allJars = @($openJars + $diskJars | ? { $_ } | sort -Unique)
        $sha1 = [Security.Cryptography.SHA1]::Create()
        $rows = @()
        try {
            foreach ($j in $allJars) {
                $isOpen = $openSet.Contains($j)
                $inM = $false
                foreach ($md in $m) { if ($j.StartsWith($md + '\', [StringComparison]::OrdinalIgnoreCase)) { $inM = $true; break } }
                $flags = @(); $url = ''; $hash = ''; $modId = ''
                if ([IO.File]::Exists($j)) {
                    $fi = [IO.FileInfo]$j
                    try {
                        $hfs = [IO.File]::Open($j, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
                        try { $hash = ([BitConverter]::ToString($sha1.ComputeHash($hfs)) -replace '-','').ToLower() } finally { $hfs.Close() }
                    } catch {}
                    if ($fi.Name -match $script:cheatRx) { $flags += 'ИМЯ-ЧИТА'; addR 'Crit' "Мод/JAR с чит-именем: $($fi.Name)" }
                    try {
                        $zi = gc $j -Stream Zone.Identifier -EA 0 | ? { $_ -match '^HostUrl=(.+)' } | select -First 1
                        if ($zi -and $zi -match '^HostUrl=(.+)') { $url = $Matches[1].Trim() }
                    } catch {}
                    try {
                        $zfs = [IO.File]::Open($j, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
                        $z = New-Object IO.Compression.ZipArchive($zfs, [IO.Compression.ZipArchiveMode]::Read)
                        try {
                            $mf = $z.GetEntry('META-INF/MANIFEST.MF')
                            if ($mf) {
                                $sr = New-Object IO.StreamReader($mf.Open()); $mft = $sr.ReadToEnd(); $sr.Close()
                                if ($mft -match '(?m)^(Premain-Class|Agent-Class):') { $flags += "AGENT($($Matches[1]))"; addR 'Crit' "Внутри $($fi.Name) найден $($Matches[1]) (Java-агент!)" }
                            }
                            foreach ($me in @('fabric.mod.json','quilt.mod.json','META-INF/neoforge.mods.toml','META-INF/mods.toml','mcmod.info')) {
                                $ent = $z.GetEntry($me)
                                if ($ent) {
                                    $sr = New-Object IO.StreamReader($ent.Open()); $mt = $sr.ReadToEnd(); $sr.Close()
                                    if ($me -match '\.json$' -and $mt -match '"id"\s*:\s*"([^"]+)"') { $modId = $Matches[1]; break }
                                    elseif ($me -match '\.toml$' -and $mt -match 'modId\s*=\s*"([^"]+)"') { $modId = $Matches[1]; break }
                                    elseif ($me -eq 'mcmod.info' -and $mt -match '"modid"\s*:\s*"([^"]+)"') { $modId = $Matches[1]; break }
                                }
                            }
                            $jij = @($z.Entries | ? { $_.FullName -match '^META-INF/jars/.+\.jar$' })
                            $emb = @($z.Entries | ? { $_.FullName -match '\.(dll|exe)$' -and $_.FullName -notmatch 'lwjgl|jna|sqlite|jansi|native' })
                            if ($emb.Count -gt 0) { $flags += "ВЛОЖЕН-BIN($($emb.Count))"; addR 'Warn' "Внутри $($fi.Name) лежат .dll/.exe ($($emb.Count) шт)" }
                            $hit = $z.Entries | ? { $_.FullName -match $script:cheatRx } | select -First 1
                            if ($hit) { $flags += "СИГНАТУРА($($hit.Name))"; addR 'Crit' "Внутри $($fi.Name) найден класс/файл чита: $($hit.FullName)" }
                            if ($jij.Count -gt 0) { $flags += "JiJ:$($jij.Count)" }
                        } finally { $z.Dispose(); $zfs.Close() }
                    } catch {}
                    if ($isOpen -and -not $inM) { addR 'Crit' "JAR загружен ВНЕ папки mods: $($fi.FullName)" }
                    $rows += [pscustomobject]@{ T=$fi.LastWriteTime; D=$fi.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'); S=[math]::Round($fi.Length/1KB,1); N=$fi.Name; P=$fi.FullName; In=$inM; Open=$isOpen; Ex=$true; Fl=($flags -join ', '); Url=$url; H=$hash; Id=$modId; Mr=$null }
                } else {
                    addR 'Crit' "Загруженный JAR уже УДАЛЁН с диска: $j"
                    $rows += [pscustomobject]@{ T=[datetime]::MaxValue; D='УДАЛЁН/НЕТ ФАЙЛА'; S=0; N=$j; P=$j; In=$false; Open=$true; Ex=$false; Fl='УДАЛЁН'; Url=''; H=''; Id=''; Mr=$null }
                }
            }
        } finally { $sha1.Dispose() }
        $mrApiOk = $false; $mrFound = 0; $mrUnk = 0
        $hashes = @($rows | ? { $_.H } | % { $_.H } | sort -Unique)
        if ($hashes.Count -gt 0) {
            $mrMap = @{}; $mrProj = @{}
            try {
                for ($i = 0; $i -lt $hashes.Count; $i += 100) {
                    $chunk = $hashes[$i..([math]::Min($i + 99, $hashes.Count - 1))]
                    $body = '{"hashes":[' + (($chunk | % { '"' + $_ + '"' }) -join ',') + '],"algorithm":"sha1"}'
                    $resp = Invoke-RestMethod -Uri 'https://api.modrinth.com/v2/version_files' -Method Post -ContentType 'application/json' -Headers @{'User-Agent'='FeelzSSHub/3.0'} -Body $body -TimeoutSec 10 -EA Stop
                    if ($resp) { foreach ($prop in $resp.PSObject.Properties) { $mrMap[$prop.Name.ToLower()] = $prop.Value.project_id } }
                }
                $mrApiOk = $true
                $pids = @($mrMap.Values | ? { $_ } | sort -Unique)
                if ($pids.Count -gt 0) {
                    for ($i = 0; $i -lt $pids.Count; $i += 100) {
                        $pChunk = $pids[$i..([math]::Min($i + 99, $pids.Count - 1))]
                        $pJson = '[' + (($pChunk | % { '"' + $_ + '"' }) -join ',') + ']'
                        $pResp = Invoke-RestMethod -Uri ('https://api.modrinth.com/v2/projects?ids=' + [uri]::EscapeDataString($pJson)) -Method Get -Headers @{'User-Agent'='FeelzSSHub/3.0'} -TimeoutSec 10 -EA Stop
                        foreach ($pr in @($pResp)) { if ($pr.id) { $mrProj[$pr.id] = $pr.title } }
                    }
                }
                foreach ($r in $rows) {
                    if ($r.H -and $mrMap.ContainsKey($r.H)) {
                        $pidMr = $mrMap[$r.H]
                        $r.Mr = if ($mrProj.ContainsKey($pidMr)) { $mrProj[$pidMr] } else { $pidMr }
                        $mrFound++
                    } elseif ($r.Ex) { $mrUnk++ }
                }
            } catch { $mrApiOk = $false }
        }
        $rows = @($rows | sort T -Descending)
        $mrHdr = if ($hashes.Count -eq 0) { '' } elseif ($mrApiOk) { " | Modrinth SHA-1: OK=$mrFound, НЕ НАЙДЕНО=$mrUnk" } else { ' | Modrinth API недоступен' }
        wLog "  МОДЫ И JAR ($($rows.Count), сверху свежие$mrHdr):" 'Yellow'
        if ($mrApiOk -and $mrUnk -gt 0) { addR 'Warn' "Не найдены по SHA-1 в Modrinth: $mrUnk из $($hashes.Count) .jar (проверь на подмену/CurseForge)" }
        if ($rows.Count -eq 0) { wLog "    (нет загруженных .jar модов)" 'Gray' }
        else {
            foreach ($r in $rows) {
                $mrTag = if ($r.Mr) { " [Modrinth OK: $($r.Mr)]" } elseif ($mrApiOk -and $r.Ex) { $idPart = if ($r.Id) { " | id:$($r.Id)" } else { '' }; " [НЕ В MODRINTH$idPart]" } else { '' }
                $stTag = if ($r.Ex -and -not $r.Open) { ' [НА ДИСКЕ]' } else { '' }
                $ftxt = if ($r.Fl) { " [$($r.Fl)]" } else { '' }
                $utxt = if ($r.Url -and $r.Url -notmatch 'modrinth\.com|curseforge\.com|forgecdn\.net') { " (URL: $($r.Url))" } else { '' }
                if (!$r.Ex -or $r.Fl -match 'AGENT|СИГНАТУРА|ИМЯ-ЧИТА') { wLog "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$ftxt$utxt" 'Red' }
                elseif ($r.Open -and !$r.In) { wLog "    $($r.D) | $($r.S) KB | $($r.N) [ВНЕ MODS: $($r.P)]$mrTag$ftxt$utxt" 'Red' }
                elseif (($mrApiOk -and -not $r.Mr) -or $r.Fl -match 'ВЛОЖЕН-BIN' -or $utxt) { wLog "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$stTag$ftxt$utxt" 'Yellow' }
                else { wLog "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$stTag$ftxt" 'Green' }
            }
        }
        $dlErr = $false; $dls = @()
        try {
            $jr = $null
            if ($pp -and $p.ProcessName -match '^java') { $bd = Split-Path $pp -Parent; $jr = if ((Split-Path $bd -Leaf) -eq 'bin') { Split-Path $bd -Parent } else { $bd } }
            $jvmDll = $p.Modules | ? { $_.ModuleName -eq 'jvm.dll' } | select -First 1
            if ($jvmDll -and [IO.File]::Exists($jvmDll.FileName)) {
                $jvSig = Get-AuthenticodeSignature $jvmDll.FileName -EA 0
                if (-not $jvSig -or $jvSig.Status -ne 'Valid') {
                    wLog "  ! JVM.DLL НЕ ПОДПИСАН: $($jvmDll.FileName)" 'Red'
                    addR 'Crit' "jvm.dll не имеет валидной подписи (кастомная JVM): $($jvmDll.FileName)"
                }
            }
            $hijack = @($p.Modules | ? { $_.ModuleName -match '^(version|winmm|dbghelp|dwmapi|wininet|profapi)\.dll$' -and $_.FileName -notmatch "^$wd\\(?:System32|SysWOW64)\\" })
            foreach ($hj in $hijack) {
                wLog "  ! ПОДМЕНА СИСТЕМНОЙ DLL: $($hj.FileName)" 'Red'
                addR 'Crit' "Системная DLL загружена не из System32 (DLL Hijacking): $($hj.FileName)"
            }
            $dls = @($p.Modules | % { $_.FileName } | ? {
                $_ -and $_ -ne $pp -and $_ -notmatch '\.exe$' -and $_ -notmatch "^$wd\\(?:System32|SysWOW64|WinSxS|Microsoft\.NET|assembly)\\" -and (-not ($jr -and $_.StartsWith($jr + '\', [StringComparison]::OrdinalIgnoreCase))) -and $_ -notmatch '\\(?:Program Files(?: \(x86\))?|ProgramData)\\(?:NVIDIA Corporation|AMD|ATI Technologies|Intel)\\' -and $_ -notmatch '\\(?:nvoglv|nvapi|nvcuda|nvspcap|nvwgf2um|nvldumdx|atio6axx|atidxx|amdxc|amdhdl|igxelpicd|ig75icd|ig9icd|ig11icd|igc|igd10|igd12|vulkan-1)[^\\]*\.dll$'
            } | sort -Unique | % {
                $dp = $_
                if ([IO.File]::Exists($dp)) {
                    $fi = [IO.FileInfo]$dp; $sg = Get-AuthenticodeSignature $dp -EA 0; $v = ($sg -and $sg.Status -eq 'Valid')
                    $cn = if ($v -and $sg.SignerCertificate -and $sg.SignerCertificate.Subject -match 'CN=(?:"([^"]+)"|([^,]+))') { "$($Matches[1])$($Matches[2])" } elseif ($sg) { $sg.Status.ToString() } else { 'NoSig' }
                    $nat = ($dp -match '\\natives\\|\\Temp\\(?:lwjgl|jna)')
                    $pr = if ($v) { 3 } elseif ($nat) { 2 } else { 1 }
                    if ($pr -eq 1) { addR 'Crit' "Неподписанная DLL в процессе игры: $dp" }
                    [pscustomobject]@{ Pr=$pr; T=$fi.LastWriteTime; D=$fi.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'); S=[math]::Round($fi.Length/1KB,1); P=$dp; C=$cn; Ex=$true }
                } else {
                    addR 'Crit' "DLL в процессе игры уже УДАЛЕНА с диска: $dp"
                    [pscustomobject]@{ Pr=0; T=[datetime]::MaxValue; D='УДАЛЁН/НЕТ ФАЙЛА'; S=0; P=$dp; C='УДАЛЁН'; Ex=$false }
                }
            } | sort @{E='Pr';A=$true},@{E='T';D=$true})
        } catch { $dlErr = $true }
        if ($dlErr) { wLog "  DLL МОДУЛИ: не удалось прочитать" 'Yellow' }
        else {
            wLog "  DLL МОДУЛИ ($($dls.Count), сторонние/неподписанные):" 'Yellow'
            if ($dls.Count -eq 0) { wLog "    (сторонних DLL не найдено)" 'Gray' }
            else {
                foreach ($d in $dls) {
                    if (!$d.Ex) { wLog "    [$($d.D)] $($d.P)" 'Red' }
                    elseif ($d.Pr -eq 1) { wLog "    [НЕ ПОДПИСАН: $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" 'Red' }
                    elseif ($d.Pr -eq 2) { wLog "    [NATIVES | $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" 'Yellow' }
                    else { wLog "    [Подпись: $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" 'Gray' }
                }
            }
        }
    }
    if (!$ok) { wLog "  Запущенный Minecraft не найден" 'Yellow'; addR 'Warn' "Запущенный процесс Minecraft не найден (возможно игра закрыта)" }
}

function f2 {
    $cut = (Get-Date).AddHours(-$script:hrs); $ext = '^\.(exe|dll|jar|bat|cmd|ps1)$'; $sh = New-Object -ComObject WScript.Shell
    wLog "`r`n=== [2] ФАЙЛЫ, МАКРОСЫ, ПОДМЕНА РАСШИРЕНИЙ И PREFETCH ($($script:hrs)ч) ===" 'Cyan'
    wLog "  -- RECENT --" 'DarkCyan'
    $rec = @(gci "$env:APPDATA\Microsoft\Windows\Recent" -Filter '*.lnk' -Force -EA 0 | ? { $_.LastWriteTime -ge $cut } | sort LastWriteTime -Descending | % {
        $t = try { $sh.CreateShortcut($_.FullName).TargetPath } catch { '' }
        if ($t -match '\.(exe|dll|jar|bat|rar|zip|7z)$' -or $_.Name -match '\.(exe|dll|jar|bat)\.lnk$') {
            [pscustomobject]@{ D=$_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'); N=$_.Name; T=$t; Ex=($t -and [IO.File]::Exists($t)) }
        }
    })
    if (!$rec) { wLog "    (пусто)" 'Gray' }
    else {
        foreach ($r in $rec) {
            $lbl = if ($r.T) { $r.T } else { $r.N }
            if (!$r.Ex) { wLog "    $($r.D) | [УДАЛЁН] $lbl" 'Red'; if ($lbl -match '\.(exe|dll|jar)$') { addR 'Warn' "Recent: открывался и удалён файл $lbl" } }
            else { wLog "    $($r.D) | $lbl" 'White' }
        }
    }
    wLog "  -- КОРЗИНА --" 'DarkCyan'
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value; $rb = @(); $rbMod = @()
    [IO.DriveInfo]::GetDrives() | ? { $_.DriveType -eq 'Fixed' -and $_.IsReady } | % {
        $d = $_.Name; $rd = Join-Path $d ('$Recycle.Bin\' + $sid)
        if ([IO.Directory]::Exists($rd)) {
            $di = [IO.DirectoryInfo]$rd
            if ($di.LastWriteTime -ge $cut) {
                $rbMod += "$d изм: $($di.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
                if ($di.LastWriteTime -ge (Get-Date).AddMinutes(-60)) { addR 'Warn' "Корзина на $d изменялась/очищалась недавно ($($di.LastWriteTime.ToString('HH:mm:ss')))" }
            }
            gci $rd -Filter '$I*' -Force -EA 0 | % {
                try {
                    $b = [IO.File]::ReadAllBytes($_.FullName)
                    if ($b.Length -ge 28) {
                        $v = [BitConverter]::ToInt64($b, 0); $sz = [BitConverter]::ToInt64($b, 8); $dt = [datetime]::FromFileTime([BitConverter]::ToInt64($b, 16))
                        $op = if ($v -eq 2) { $l = [BitConverter]::ToInt32($b, 24); if ($l -gt 0 -and (28 + $l * 2) -le $b.Length) { [Text.Encoding]::Unicode.GetString($b, 28, $l * 2) } else { '' } } else { [Text.Encoding]::Unicode.GetString($b, 24, $b.Length - 24) }
                        $op = $op.Split([char]0)[0]
                        if ($dt -ge $cut -and $op -match '\.(exe|dll|jar|bat|ahk|mcf|amc2)$') { $rb += [pscustomobject]@{ T=$dt; D=$dt.ToString('yyyy-MM-dd HH:mm:ss'); S=[math]::Round($sz/1KB,1); P=$op } }
                    }
                } catch {}
            }
        }
    }
    if ($rbMod) { wLog "    Корзина менялась: $($rbMod -join '; ')" 'Yellow' }
    $rb = @($rb | sort T -Descending)
    if (!$rb) { wLog "    (нет удалённых .exe/.dll/.jar)" 'Gray' }
    else { foreach ($r in $rb) { wLog "    $($r.D) | $($r.S) KB | $($r.P)" 'Red'; addR 'Warn' "В корзине ($($r.D)): $($r.P)" } }
    $dl = (gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -EA 0).'{374DE290-123F-4565-9164-39C4925E467B}'
    $dl = if ($dl) { [Environment]::ExpandEnvironmentVariables($dl) } else { "$env:USERPROFILE\Downloads" }
    $desk = [Environment]::GetFolderPath('Desktop')
    $tg = Join-Path $dl 'Telegram Desktop'
    $scanDirs = @($dl, $tg, $desk, $env:TEMP, "$env:WINDIR\Temp") | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique
    foreach ($sec in @(@{N='DOWNLOADS / TELEGRAM / DESKTOP';P=@($dl,$tg,$desk)},@{N='TEMP';P=@($env:TEMP,"$env:WINDIR\Temp")})) {
        wLog "  -- $($sec.N) --" 'DarkCyan'
        $res = @()
        foreach ($dir in ($sec.P | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique)) {
            $res += @(gci $dir -File -Force -Recurse -Depth 2 -EA 0 | ? { $_.Extension -match $ext -and ($_.LastWriteTime -ge $cut -or $_.CreationTime -ge $cut) } | % {
                $tm = if ($_.LastWriteTime -gt $_.CreationTime) { $_.LastWriteTime } else { $_.CreationTime }
                $tag = if ($_.LastWriteTime -lt $cut) { ' [созд, изм:' + $_.LastWriteTime.ToString('yyyy-MM-dd') + ']' } else { '' }
                $nat = ($_.FullName -match '\\(?:lwjgl|jna-|jline)[^\\]*\\.*\.dll$' -and $_.FullName -notmatch 'JNativeHook')
                if ($_.Name -match 'JNativeHook') { addR 'Crit' "Найден JNativeHook в Temp (автокликер, п.2.1): $($_.FullName)" }
                elseif ($_.Name -match $script:cheatRx) { addR 'Crit' "Файл с чит-именем: $($_.FullName)" }
                [pscustomobject]@{ T=$tm; D=$tm.ToString('yyyy-MM-dd HH:mm:ss'); S=[math]::Round($_.Length/1KB,1); P=$_.FullName; Tag=$tag; Nat=$nat }
            })
        }
        $res = @($res | sort T -Descending)
        if (!$res) { wLog "    (пусто)" 'Gray' }
        else {
            foreach ($r in $res | select -First 35) {
                if ($r.Nat) { wLog "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" 'DarkGray' }
                elseif ($r.P -match 'JNativeHook|\.jar$' -or $r.P -match $script:cheatRx) { wLog "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" 'Red' }
                else { wLog "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" 'Yellow' }
            }
        }
    }
    $rarDirs = @(gci $env:TEMP -Directory -Force -EA 0 | ? { $_.Name -match '^(Rar\$|7zO)' -and $_.LastWriteTime -ge $cut })
    if ($rarDirs) { wLog "    ! Запуск прямо из архива в Temp ($($rarDirs.Count)): $(($rarDirs.Name) -join ', ')" 'Yellow'; addR 'Warn' "Запуск файлов напрямую из архива (Rar$/7zO в Temp)" }
    wLog "  -- МАКРОСЫ (п.2.1) И ПОДМЕНА РАСШИРЕНИЙ (MZ/PK) --" 'DarkCyan'
    $macRx = '\.(mcf|amc2|gmac|cuecfg|ma32aiy|msmacro|ahk|mcr)$|^(record\.ini|sequence\.dat|macro_list\.dat|custom_macro_list\.dat)$'
    $macs = @()
    foreach ($md in (@($dl,$desk,"$env:USERPROFILE\Documents",$env:APPDATA,$env:LOCALAPPDATA) | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique)) {
        $macs += @(gci $md -File -Force -Recurse -Depth 2 -EA 0 | ? { $_.Name -match $macRx } | % { $_.FullName })
    }
    $macs = @($macs | sort -Unique)
    if ($macs) { foreach ($mf in $macs | select -First 15) { wLog "    ! МАКРОС/СКРИПТ: $mf" 'Red'; addR 'Crit' "Найден файл макроса/скрипта (п.2.1): $mf" } }
    else { wLog "    Файлы макросов (.mcf/.amc2/.gmac/.ahk и др.): не найдены" 'Gray' }
    $spoof = @()
    foreach ($sd in $scanDirs) {
        gci $sd -File -Force -Recurse -Depth 2 -EA 0 | ? { $_.Length -ge 4096 -and ($_.LastWriteTime -ge $cut -or $_.CreationTime -ge $cut) } | % {
            try {
                $fs = [IO.File]::OpenRead($_.FullName); $b = New-Object byte[] 2; $n = $fs.Read($b, 0, 2); $fs.Close()
                if ($n -eq 2) {
                    $h = [Text.Encoding]::ASCII.GetString($b); $e = $_.Extension.ToLower()
                    if ($h -eq 'MZ' -and $e -notin '.exe','.dll','.sys','.scr','.cpl','.ocx','.node','.pyd','.tmp','.msi','.mui','.efi','.crdownload','.part') { $spoof += "EXE/DLL -> $($_.FullName)"; addR 'Crit' "Скрытый EXE/DLL с подменённым расширением: $($_.FullName)" }
                    elseif ($h -eq 'PK' -and $_.Length -ge 10240 -and $e -notin '.zip','.jar','.docx','.xlsx','.pptx','.apk','.mcpack','.mrpack','.litemod','.xpi','.nupkg','.vsix','.odt','.ods','.epub','.crdownload','.part','.tmp') { $spoof += "ZIP/JAR -> $($_.FullName)"; addR 'Warn' "Скрытый ZIP/JAR с подменённым расширением: $($_.FullName)" }
                }
            } catch {}
        }
    }
    if ($spoof) { foreach ($sf in $spoof | select -First 15) { wLog "    ! ПОДМЕНА РАСШИРЕНИЯ: $sf" 'Red' } }
    else { wLog "    Подменённые расширения (MZ/PK за $($script:hrs)ч): не найдены" 'Gray' }
    wLog "  -- PREFETCH --" 'DarkCyan'
    $pfe = (gp 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' -EA 0).EnablePrefetcher
    if ($pfe -eq 0) { wLog "    ! Prefetch ОТКЛЮЧЁН (EnablePrefetcher=0)" 'Red'; addR 'Tamper' "Prefetch отключён в реестре (EnablePrefetcher=0)" }
    try {
        $allPf = @(gci "$env:WINDIR\Prefetch" -Filter '*.pf' -Force -EA Stop)
        $pf = @($allPf | ? { $_.LastWriteTime -ge $cut } | sort LastWriteTime -Descending)
        $roPf = @($allPf | ? { $_.IsReadOnly }).Count
        if ($roPf -gt 0) { wLog "    ! Файлы Prefetch с атрибутом ReadOnly: $roPf" 'Red'; addR 'Tamper' "Файлы Prefetch с ReadOnly ($roPf шт - заморозка меток)" }
        if ($allPf.Count -eq 0) { wLog "    ! Папка Prefetch ПУСТА (очистка!)" 'Red'; addR 'Tamper' "Папка Prefetch пуста (вероятна очистка)" }
        else {
            if ($allPf.Count -lt 25) { wLog "    ! Мало файлов в Prefetch ($($allPf.Count))" 'Yellow'; addR 'Warn' "Подозрительно мало записей в Prefetch ($($allPf.Count))" }
            if (!$pf) { wLog "    (запусков за $($script:hrs)ч нет; всего: $($allPf.Count))" 'Gray' }
            else {
                foreach ($x in $pf | select -First 45) {
                    $col = if ($x.Name -match $script:cheatRx -or $x.Name -notmatch '\.EXE-[0-9A-F]{8}\.pf$') { 'Red' } elseif ($x.Name -match '^(RUNDLL32|REGSVR32|FSUTIL|WEVTUTIL|SC|REG|REGEDIT|CMD|POWERSHELL)\.EXE') { 'Yellow' } else { 'White' }
                    wLog "    $($x.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) | $($x.Name)" $col
                    if ($x.Name -match $script:cheatRx) { addR 'Crit' "Prefetch: запускался $($x.Name)" }
                    elseif ($x.Name -notmatch '\.EXE-[0-9A-F]{8}\.pf$') { addR 'Crit' "Prefetch: запуск файла с не-.exe расширением ($($x.Name))" }
                }
                if ($pf.Count -gt 45) { wLog "    ... ещё $($pf.Count - 45) записей" 'Gray' }
            }
        }
    } catch { wLog "    Нет доступа к Prefetch (нужны права админа)" 'Yellow'; addR 'Tamper' "Нет доступа к Prefetch (нужны права админа)" }
}

function f3 {
    $cut = (Get-Date).AddHours(-$script:hrs)
    if (-not ('DMap' -as [type])) { Add-Type 'using System.Runtime.InteropServices;using System.Text;public static class DMap{[DllImport("kernel32.dll",CharSet=CharSet.Unicode)]public static extern uint QueryDosDevice(string d,StringBuilder s,int c);}' }
    $dm = @{}; $sb = New-Object Text.StringBuilder 260
    65..90 | % { $l = "$([char]$_):"; [void]$sb.Clear(); if ([DMap]::QueryDosDevice($l, $sb, 260) -gt 0) { $dm[$sb.ToString()] = $l } }
    $wd = [regex]::Escape($env:WINDIR)
    wLog "`r`n=== [3] РЕЕСТР ЗАПУСКОВ И АКТИВНОСТИ ($($script:hrs)ч) ===" 'Cyan'
    wLog "  -- BAM / DAM --" 'DarkCyan'
    if ((gp 'HKLM:\SYSTEM\CurrentControlSet\Services\bam' -EA 0).Start -eq 4) { wLog "    ! Служба BAM ОТКЛЮЧЕНА (Start=4)" 'Red'; addR 'Tamper' "Служба BAM отключена (Start=4)" }
    if (!$script:isAdm) { wLog "    Нет прав админа для BAM" 'Yellow' }
    else {
        $bps = @('HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings','HKLM:\SYSTEM\CurrentControlSet\Services\bam\UserSettings','HKLM:\SYSTEM\CurrentControlSet\Services\dam\State\UserSettings') | ? { Test-Path $_ }
        if (!$bps) { wLog "    ! Ветки BAM/DAM не найдены" 'Red'; addR 'Tamper' "Ветка BAM не найдена в реестре" }
        else {
            $bam = @(); $bt = 0
            foreach ($bp in $bps) {
                gci $bp -EA 0 | % {
                    $rk = $_
                    foreach ($vn in $rk.GetValueNames()) {
                        $v = $rk.GetValue($vn)
                        if ($v -is [byte[]] -and $v.Length -ge 8 -and $vn -match '^\\Device\\') {
                            $bt++
                            try {
                                $ft = [BitConverter]::ToInt64($v, 0)
                                if ($ft -gt 0) {
                                    $dt = [datetime]::FromFileTime($ft)
                                    if ($dt -ge $cut) {
                                        $fp = $vn
                                        foreach ($k in $dm.Keys) { if ($fp.StartsWith($k + '\', [StringComparison]::OrdinalIgnoreCase)) { $fp = $dm[$k] + $fp.Substring($k.Length); break } }
                                        $st = if ($fp -match '^\\Device\\') { 2 } elseif ($fp -match '^[A-Za-z]:\\' -and -not [IO.File]::Exists($fp)) { 1 } else { 0 }
                                        $bam += [pscustomobject]@{ T=$dt; D=$dt.ToString('yyyy-MM-dd HH:mm:ss'); P=$fp; St=$st }
                                    }
                                }
                            } catch {}
                        }
                    }
                }
            }
            $bam = @($bam | sort P -Unique | sort T -Descending)
            if ($bt -eq 0) { wLog "    ! BAM пуст (возможна очистка)" 'Red'; addR 'Tamper' "BAM пуст (возможна очистка реестра)" }
            elseif (!$bam) { wLog "    (запусков за $($script:hrs)ч нет; всего: $bt)" 'Gray' }
            else {
                foreach ($r in $bam) {
                    if ($r.St -eq 2) { wLog "    $($r.D) | [ОТКЛЮЧЁННЫЙ ДИСК/ФЛЕШКА] $($r.P)" 'Red'; addR 'Crit' "BAM: запуск с отключённой флешки ($($r.D)): $($r.P)" }
                    elseif ($r.St -eq 1) { wLog "    $($r.D) | [УДАЛЁН] $($r.P)" 'Red'; addR 'Warn' "BAM: запускался и удалён ($($r.D)): $($r.P)" }
                    elseif ($r.P -notmatch '\.exe$' -or $r.P -match $script:cheatRx) { wLog "    $($r.D) | ! $($r.P)" 'Red'; addR 'Crit' "BAM: подозрительный запуск ($($r.D)): $($r.P)" }
                    elseif ($r.P -notmatch "^$wd\\|\\Program Files") { wLog "    $($r.D) | $($r.P)" 'Yellow' }
                    else { wLog "    $($r.D) | $($r.P)" 'DarkGray' }
                }
            }
        }
    }
    wLog "  -- USERASSIST --" 'DarkCyan'
    if ((gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -EA 0).Start_TrackProgs -eq 0) { wLog "    ! UserAssist ОТКЛЮЧЁН" 'Red'; addR 'Tamper' "UserAssist отключён (Start_TrackProgs=0)" }
    $dl = (gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -EA 0).'{374DE290-123F-4565-9164-39C4925E467B}'
    $dl = if ($dl) { [Environment]::ExpandEnvironmentVariables($dl) } else { "$env:USERPROFILE\Downloads" }
    $km = @{'{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}'="$env:WINDIR\System32";'{D65231B0-B2F1-4857-A4CE-A8E7C6EA7D27}'="$env:WINDIR\SysWOW64";'{F38BF404-1D43-42F2-9305-67DE0B28FC23}'=$env:WINDIR;'{6D809377-6AF0-444B-8957-A3773F0220E3}'=$env:ProgramFiles;'{905E63B6-C1BF-494E-B29C-65B732D3D21A}'=$env:ProgramFiles;'{7C5A40EF-A0FB-4BFC-874A-C0F2E0B9FA8E}'=${env:ProgramFiles(x86)};'{374DE290-123F-4565-9164-39C4925E467B}'=$dl;'{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}'=[Environment]::GetFolderPath('Desktop');'{FDD39AD0-238F-46AF-ADB4-6C85480369C7}'=[Environment]::GetFolderPath('MyDocuments');'{3EB685DB-65F9-4CF6-A03A-E3EF65729F3D}'=$env:APPDATA;'{F1B32785-6FBA-4FCF-9D55-7B8E7F157091}'=$env:LOCALAPPDATA;'{5E6C858F-0E22-4760-9AFE-EA3317B67173}'=$env:USERPROFILE}
    $ua = @(); $ut = 0
    gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist\*\Count' -EA 0 | % {
        $rk = $_
        foreach ($vn in $rk.GetValueNames()) {
            $v = $rk.GetValue($vn)
            if ($v -is [byte[]] -and $v.Length -ge 68) {
                $dec = -join ($vn.ToCharArray() | % { $i = [int]$_; if (($i -ge 65 -and $i -le 77) -or ($i -ge 97 -and $i -le 109)) { [char]($i + 13) } elseif (($i -ge 78 -and $i -le 90) -or ($i -ge 110 -and $i -le 122)) { [char]($i - 13) } else { $_ } })
                if ($dec -match '\.(exe|jar)$') {
                    $ut++
                    try {
                        $ft = [BitConverter]::ToInt64($v, 60)
                        if ($ft -gt 0) {
                            $dt = [datetime]::FromFileTime($ft)
                            if ($dt -ge $cut) {
                                $cnt = [BitConverter]::ToInt32($v, 4); $fp = $dec
                                if ($fp -match '^(\{[0-9A-Fa-f-]+\})(.*)$' -and $km.ContainsKey($Matches[1])) { $fp = $km[$Matches[1]] + $Matches[2] }
                                $ex = if ($fp -match '^[A-Za-z]:\\') { [IO.File]::Exists($fp) } else { $true }
                                $ua += [pscustomobject]@{ T=$dt; D=$dt.ToString('yyyy-MM-dd HH:mm:ss'); C=$cnt; P=$fp; Ex=$ex }
                            }
                        }
                    } catch {}
                }
            }
        }
    }
    $ua = @($ua | sort T -Descending)
    if ($ut -eq 0) { wLog "    ! UserAssist пуст" 'Red'; addR 'Tamper' "UserAssist пуст (возможна очистка)" }
    elseif (!$ua) { wLog "    (запусков за $($script:hrs)ч нет; всего: $ut)" 'Gray' }
    else {
        foreach ($r in $ua) {
            if (!$r.Ex) { wLog "    $($r.D) | x$($r.C) | [УДАЛЁН] $($r.P)" 'Red'; addR 'Warn' "UserAssist: запускался руками и удалён: $($r.P)" }
            elseif ($r.P -match $script:cheatRx) { wLog "    $($r.D) | x$($r.C) | ! $($r.P)" 'Red'; addR 'Crit' "UserAssist: запускался руками (x$($r.C)): $($r.P)" }
            elseif ($r.P -notmatch "^$wd\\|\\Program Files") { wLog "    $($r.D) | x$($r.C) | $($r.P)" 'Yellow' }
            else { wLog "    $($r.D) | x$($r.C) | $($r.P)" 'DarkGray' }
        }
    }
    wLog "  -- PCA STORE / WIN11 PcaAppLaunchDic / MUICACHE --" 'DarkCyan'
    $pcaFile = "$env:WINDIR\appcompat\pca\PcaAppLaunchDic.txt"
    if ([IO.File]::Exists($pcaFile)) {
        $pcaHits = @(gc $pcaFile -EA 0 | % {
            $sp = $_ -split '\|'
            if ($sp.Count -ge 2) {
                $dt = try { [datetime]::Parse($sp[1]) } catch { $null }
                if ($dt -and $dt -ge $cut -and $sp[0] -notmatch "^$wd\\|\\Program Files") { [pscustomobject]@{ T=$dt; D=$dt.ToString('yyyy-MM-dd HH:mm:ss'); P=$sp[0]; Ex=[IO.File]::Exists($sp[0]) } }
            }
        } | ? { $_ } | sort T -Descending)
        if ($pcaHits) {
            wLog "    PcaAppLaunchDic (Win11, за $($script:hrs)ч вне системных):" 'Yellow'
            foreach ($ph in $pcaHits | select -First 15) {
                $st = if (!$ph.Ex) { '[УДАЛЁН] ' } else { '' }
                wLog "      $($ph.D) | $st$($ph.P)" $(if (!$ph.Ex -or $ph.P -match $script:cheatRx) { 'Red' } else { 'Yellow' })
                if ($ph.P -match $script:cheatRx) { addR 'Crit' "PcaAppLaunchDic: $($ph.P)" }
            }
        }
    }
    $stKey = gi 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Compatibility Assistant\Store' -EA 0
    if ($stKey) {
        $stBad = @($stKey.GetValueNames() | ? { $_ -match '^[A-Za-z]:\\' -and ($_ -match $script:cheatRx -or ($_ -match '\\(?:Temp|Downloads|Desktop)\\|^[^C]:\\' -and -not [IO.File]::Exists($_))) })
        if ($stBad) {
            wLog "    PCA Store (удалённые из Temp/Downloads/флешек или читы, топ 15):" 'Yellow'
            foreach ($sbItem in $stBad | select -First 15) {
                wLog "      $sbItem" $(if ($sbItem -match $script:cheatRx -or $sbItem -match '^[^C]:\\') { 'Red' } else { 'Yellow' })
                if ($sbItem -match $script:cheatRx) { addR 'Crit' "PCA Store: $sbItem" }
            }
        }
    }
    $mcKey = gi 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache' -EA 0
    if ($mcKey) {
        $mcHits = @()
        foreach ($vn in $mcKey.GetValueNames()) {
            if ($vn -match '^(.*\.exe)\.FriendlyAppName$') {
                $ep = $Matches[1]; $fn = [string]$mcKey.GetValue($vn)
                if ($ep -match $script:cheatRx -or $fn -match $script:cheatRx) { $mcHits += "$ep => $fn"; addR 'Crit' "MuiCache (ориг. описание): $ep => $fn" }
            }
        }
        if ($mcHits) { wLog "    ! MuiCache совпадения:" 'Red'; $mcHits | % { wLog "      $_" 'Red' } }
    }
    wLog "  -- ДЕЙСТВИЯ (Win+R, TypedPaths, WinRAR/7-Zip, PS History) --" 'DarkCyan'
    $rmru = gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU' -EA 0
    if ($rmru) {
        $ord = [string]$rmru.GetValue('MRUList'); $cmds = @()
        foreach ($ch in $ord.ToCharArray()) { $v = [string]$rmru.GetValue([string]$ch); if ($v) { $cmds += ($v -replace '\\1$','') } }
        if ($cmds) {
            wLog "    Win+R (RunMRU): $($cmds[0..([math]::Min(9,$cmds.Count-1))] -join ' | ')" 'White'
            if (($cmds -join ' ') -match 'regedit|services\.msc|taskschd|Prefetch|fsutil|wevtutil') { addR 'Warn' "В истории Win+R есть системные утилиты (regedit/services/Prefetch)" }
        }
    }
    $tp = gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths' -EA 0
    if ($tp) {
        $tps = @($tp.GetValueNames() | sort | % { [string]$tp.GetValue($_) } | ? { $_ })
        if ($tps) {
            wLog "    TypedPaths: $($tps[0..([math]::Min(7,$tps.Count-1))] -join ' | ')" 'White'
            if (($tps -join ' ') -match 'Prefetch|Recycle|AppCompat') { addR 'Warn' "Ручной ввод пути к артефактам в Проводнике (TypedPaths)" }
        }
    }
    $arcs = @()
    $wr = gi 'HKCU:\Software\WinRAR\ArcHistory' -EA 0
    if ($wr) { $arcs += @($wr.GetValueNames() | sort | % { [string]$wr.GetValue($_) } | ? { $_ }) }
    $szp = gi 'HKCU:\Software\7-Zip\Extraction\PathHistory' -EA 0
    if ($szp) { $arcs += @($szp.GetValueNames() | sort | % { "7z->" + [string]$szp.GetValue($_) } | ? { $_ }) }
    if ($arcs) {
        wLog "    Архиваторы (WinRAR/7z): $($arcs[0..([math]::Min(9,$arcs.Count-1))] -join ' | ')" 'Gray'
        foreach ($a in $arcs) { if ($a -match $script:cheatRx) { wLog "      ! Архив чита: $a" 'Red'; addR 'Crit' "История архиватора: $a" } }
    }
    $psh = "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt"
    if ([IO.File]::Exists($psh)) {
        $psBad = @(gc $psh -Tail 80 -EA 0 | ? { $_ -match $script:cleanRx })
        if ($psBad) {
            wLog "    ! Команды чистки в истории PowerShell:" 'Red'
            foreach ($pb in $psBad | select -Last 8) { wLog "      $pb" 'Red'; addR 'Tamper' "Команда чистки в истории PowerShell: $pb" }
        }
    }
}

function f4 {
    $cut = (Get-Date).AddHours(-$script:hrs)
    wLog "`r`n=== [4] СИСТЕМА, 12 СЛУЖБ, ПОЛИТИКИ, DEFENDER, ЖУРНАЛЫ И USB ===" 'Cyan'
    try { $bt = (gcim Win32_OperatingSystem -EA Stop).LastBootUpTime } catch { $bt = (Get-Date).AddSeconds(-([Diagnostics.Stopwatch]::GetTimestamp() / [Diagnostics.Stopwatch]::Frequency)) }
    $up = (Get-Date) - $bt
    wLog ("  Запуск ПК: {0}  (аптайм: {1}д {2:00}ч {3:00}м)" -f $bt.ToString('yyyy-MM-dd HH:mm:ss'), $up.Days, $up.Hours, $up.Minutes) $(if ($up.TotalMinutes -lt 30) { 'Yellow' } else { 'White' })
    if ($up.TotalMinutes -lt 30) { addR 'Warn' "ПК перезагружался менее 30 мин назад (память процессов и csrss сброшены)" }
    $ex = Get-Process explorer -EA 0 | % { try { $_.StartTime } catch { $null } } | ? { $_ } | sort | select -First 1
    if ($ex) {
        $ed = ($ex - $bt).TotalMinutes
        wLog ("  Explorer:  {0}{1}" -f $ex.ToString('yyyy-MM-dd HH:mm:ss'), $(if ($ed -gt 5) { '  [перезапускался после старта ПК]' } else { '' })) $(if ($ed -gt 5) { 'Yellow' } else { 'Gray' })
        if ($ed -gt 5 -and $ex -ge $cut) { addR 'Warn' "Explorer перезапускался в $($ex.ToString('HH:mm:ss')) после старта ПК" }
    }
    wLog "  -- 12 КЛЮЧЕВЫХ СЛУЖБ И НАСТРОЙКИ --" 'DarkCyan'
    $svcs12 = @('SysMain','PcaSvc','DPS','EventLog','Schedule','bam','Dusmsvc','Appinfo','SSDPSRV','CDPSvc','DcomLaunch','PlugPlay')
    $badSv = @()
    foreach ($sn in $svcs12) {
        $s = Get-Service $sn -EA 0
        $st = (gp "HKLM:\SYSTEM\CurrentControlSet\Services\$sn" -EA 0).Start
        $statusTxt = if ($s) { $s.Status.ToString() } else { 'NotFound' }
        $dn = if ($s) { $s.DisplayName } else { 'Не найдена' }
        $isBad = (-not $s -or $s.Status -ne 'Running' -or $st -eq 4)
        $col = if ($isBad) { 'Red' } else { 'Green' }
        wLog ("    {0,-12} | {1,-9} | Start={2} | {3}" -f $sn, $statusTxt, $st, $dn) $col
        if ($isBad -and $sn -in @('SysMain','PcaSvc','DPS','EventLog','bam','Appinfo','Schedule')) { $badSv += "$sn($statusTxt/Start=$st)" }
    }
    if ($badSv) { addR 'Tamper' ("Остановлены/отключены ключевые службы: " + ($badSv -join ', ')) }
    $cmdDis = (gp 'HKCU:\Software\Policies\Microsoft\Windows\System' -EA 0).DisableCMD
    $psLog  = (gp 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' -EA 0).EnableScriptBlockLogging
    $actFed = (gp 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' -EA 0).EnableActivityFeed
    wLog ("    CMD: {0} | PS ScriptBlockLogging: {1} | ActivitiesCache: {2}" -f $(if($cmdDis -ge 1){'ЗАБЛОКИРОВАН'}else{'OK'}), $(if($psLog -eq 0){'ОТКЛЮЧЁН'}elseif($psLog -eq 1){'ВКЛ'}else{'По умолч.'}), $(if($actFed -eq 0){'ОТКЛЮЧЁН'}else{'OK'})) $(if($cmdDis -ge 1 -or $actFed -eq 0){'Red'}else{'Gray'})
    if ($cmdDis -ge 1) { addR 'Tamper' "Заблокирован CMD (DisableCMD=$cmdDis)" }
    if ($actFed -eq 0) { addR 'Tamper' "Отключён Activities Cache (EnableActivityFeed=0)" }
    $wdv = Get-Service 'WinDivert*' -EA 0
    if ($wdv) { wLog "  ! ДРАЙВЕР WINDIVERT ОБНАРУЖЕН: $(($wdv | % { $_.Name + '=' + $_.Status }) -join ', ')" 'Red'; addR 'Crit' "Обнаружен драйвер WinDivert (изменение пакетов / clumsy, п.2.1)" }
    $polBad = @()
    if ((gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -EA 0).DisallowRun -eq 1) {
        $dr = gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\DisallowRun' -EA 0
        $bl = if ($dr) { ($dr.GetValueNames() | % { $dr.GetValue($_) }) -join ',' } else { 'вкл' }
        $polBad += "DisallowRun($bl)"
    }
    if ((gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' -EA 0).DisableTaskMgr -eq 1) { $polBad += 'DisableTaskMgr' }
    if ((gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System' -EA 0).DisableRegistryTools -eq 1) { $polBad += 'DisableRegedit' }
    foreach ($ar in @('HKCU:\Software\Microsoft\Command Processor','HKLM:\SOFTWARE\Microsoft\Command Processor')) {
        $av = (gp $ar -EA 0).AutoRun; if ($av) { $polBad += "CmdAutoRun($av)" }
    }
    if ($polBad) { wLog ("  ! ПОЛИТИКИ БЛОКИРОВКИ: " + ($polBad -join '; ')) 'Red'; addR 'Tamper' ("Активны политики блокировки: " + ($polBad -join '; ')) }
    wLog "  -- WINDOWS DEFENDER --" 'DarkCyan'
    $cs = Get-MpComputerStatus -EA 0
    if ($cs -and -not $cs.RealTimeProtectionEnabled) { wLog "    ! Защита в реальном времени Defender ОТКЛЮЧЕНА" 'Red'; addR 'Warn' "Защита в реальном времени Defender отключена" }
    if (!$script:isAdm) { wLog "    Нет прав админа (исключения скрыты)" 'Yellow' }
    else {
        try {
            $mp = Get-MpPreference -EA Stop; $any = 0
            foreach ($k in @(@{L='Пути';V=$mp.ExclusionPath},@{L='Процессы';V=$mp.ExclusionProcess},@{L='Расширения';V=$mp.ExclusionExtension})) {
                $vals = @($k.V | ? { $_ })
                if ($vals.Count -gt 0) {
                    $any = 1; wLog "    Исключения - $($k.L) ($($vals.Count)):" 'Yellow'
                    foreach ($v in $vals) { wLog "      ! $v" 'Red'; addR 'Warn' "Исключение Defender ($($k.L)): $v" }
                }
            }
            if (!$any) { wLog "    (исключений нет)" 'Green' }
        } catch { wLog "    Defender недоступен (вырезан или сторонний антивирус)" 'Yellow' }
    }
    try {
        $defEv = @(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Windows Defender/Operational';Id=1116,5001,5007;StartTime=$cut} -MaxEvents 12 -EA Stop)
        if ($defEv) {
            wLog "    События Defender за $($script:hrs)ч:" 'Yellow'
            foreach ($de in $defEv) {
                $msg = ($de.Message -replace '\s+',' ').Substring(0, [math]::Min(120, ($de.Message -replace '\s+',' ').Length))
                wLog "      $($de.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')) | ID $($de.Id) | $msg" $(if ($de.Id -eq 1116) { 'Red' } else { 'Yellow' })
                if ($de.Id -eq 1116) { addR 'Crit' "Defender (1116) нашёл угрозу за $($script:hrs)ч: $msg" }
                elseif ($de.Id -eq 5007) { addR 'Warn' "Менялись настройки/исключения Defender (5007) в $($de.TimeCreated.ToString('HH:mm:ss'))" }
            }
        }
    } catch {}
    wLog "  -- ЖУРНАЛЫ, ЧАСЫ, USN И НОВЫЕ СЛУЖБЫ --" 'DarkCyan'
    $ev = @()
    try { Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Microsoft-Windows-Eventlog';Id=104} -MaxEvents 10 -EA Stop | % { $x = try { ([xml]$_.ToXml()).Event.UserData.FirstChild } catch { $null }; $ch = if ($x -and $x.Channel) { $x.Channel } else { 'журнал' }; $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="System/104 (очищен: $ch)"; Sev='Tamper' } } } catch {}
    if ($script:isAdm) {
        try { Get-WinEvent -FilterHashtable @{LogName='Security';Id=1102} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Security/1102 (очищен Security)"; Sev='Tamper' } } } catch {}
        try { Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Ntfs/Operational';Id=501,3079} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Ntfs/$($_.Id) (УДАЛЁН/ПЕРЕСОЗДАН USN!)"; Sev='Tamper' } } } catch {}
    }
    try { Get-WinEvent -FilterHashtable @{LogName='Application';Id=3079} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Application/3079 (УДАЛЁН USN!)"; Sev='Tamper' } } } catch {}
    try {
        Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Microsoft-Windows-Kernel-General';Id=1;StartTime=$cut} -MaxEvents 20 -EA Stop | % {
            try {
                $xml = [xml]$_.ToXml(); $ed = @{}; $xml.Event.EventData.Data | % { $ed[$_.Name] = $_.'#text' }
                if ($ed['NewTime'] -and $ed['OldTime']) {
                    $nt = [datetime]::Parse($ed['NewTime']); $ot = [datetime]::Parse($ed['OldTime']); $df = [math]::Round(($nt - $ot).TotalMinutes, 1)
                    if ([math]::Abs($df) -ge 5) { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Kernel-General/1 (ПЕРЕВОД ЧАСОВ на $df мин!)"; Sev='Tamper' } }
                }
            } catch {}
        }
    } catch {}
    try {
        Get-WinEvent -FilterHashtable @{LogName='System';Id=7045;StartTime=$cut} -MaxEvents 10 -EA Stop | % {
            $msg = ($_.Message -replace '\s+',' ').Substring(0, [math]::Min(105, ($_.Message -replace '\s+',' ').Length))
            $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="System/7045 (новая служба/драйвер): $msg"; Sev='Warn' }
        }
    } catch {}
    foreach ($ln in @('System','Security')) {
        if ($ln -eq 'Security' -and !$script:isAdm) { continue }
        $old = (Get-WinEvent -LogName $ln -Oldest -MaxEvents 1 -EA 0).TimeCreated
        if ($old -and ($old -ge $cut -or $old -ge $bt)) {
            wLog ("    ! Самая старая запись в {0}: {1} (журнал слишком свежий)" -f $ln, $old.ToString('yyyy-MM-dd HH:mm:ss')) 'Red'
            addR 'Tamper' "Журнал $ln начинается только с $($old.ToString('yyyy-MM-dd HH:mm:ss'))"
        }
    }
    $ev = @($ev | sort T -Descending)
    if (!$ev) { wLog "    Событий очистки, перевода часов и удаления USN не найдено" 'Green' }
    else {
        foreach ($e in $ev) {
            $recent = ($e.T -ge $cut -or $e.T -ge $bt)
            wLog ("    {0} | {1}" -f $e.T.ToString('yyyy-MM-dd HH:mm:ss'), $e.Tag) $(if ($recent -and $e.Sev -eq 'Tamper') { 'Red' } else { 'Yellow' })
            if ($recent) { addR $e.Sev "$($e.T.ToString('yyyy-MM-dd HH:mm:ss')) - $($e.Tag)" }
        }
    }
    wLog "  -- USB-НАКОПИТЕЛИ (USBSTOR и Kernel-PnP за $($script:hrs)ч) --" 'DarkCyan'
    $usbs = @(gci 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR' -EA 0 | % {
        $m = $_.PSChildName
        gci $_.PSPath -EA 0 | % { $fn = (gp $_.PSPath -EA 0).FriendlyName; if ($fn) { "$fn [SN:$($_.PSChildName)]" } else { "$m [$($_.PSChildName)]" } }
    })
    if ($usbs) { wLog ("    В USBSTOR ($($usbs.Count)): " + (($usbs | select -First 5) -join ' | ')) 'Gray' }
    try {
        $pnp = @(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Kernel-PnP/Configuration';Id=400,410,420;StartTime=$cut} -MaxEvents 15 -EA Stop | ? { $_.Message -match 'USBSTOR|USB\\VID' })
        if ($pnp) {
            wLog "    ! Активность USB за $($script:hrs)ч ($($pnp.Count) событий):" 'Yellow'
            foreach ($pe in $pnp | select -First 6) {
                $m1 = ($pe.Message -split "`n")[0].Trim()
                wLog "      $($pe.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')) | ID $($pe.Id) | $m1" 'Yellow'
            }
            addR 'Warn' "Подключения/отключения USB за $($script:hrs)ч ($($pnp.Count) соб.)"
        }
    } catch {}
}

function fMouse($targetBox = $null) {
    $cut = (Get-Date).AddHours(-$script:hrs)
    $box = if ($targetBox) { $targetBox } else { $script:rtbMain }
    wLog "`r`n=== ПО ИГРОВЫХ МЫШЕЙ И КОНФИГИ МАКРОСОВ (п. 2.1 | $($script:hrs)ч) ===" 'Cyan' $box
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $brands = @(
        @{ B='Logitech LGS';     P=@("$env:LOCALAPPDATA\Logitech\Logitech Gaming Software"); F='\.(json|xml)$' },
        @{ B='Logitech G HUB';   P=@("$env:LOCALAPPDATA\LGHUB"); F='settings\.db$|\.(db|json)$' },
        @{ B='Razer Synapse';    P=@('C:\ProgramData\Razer\Synapse3\Accounts',"$env:LOCALAPPDATA\Razer\Synapse3\Log",'C:\Program Files (x86)\Razer',"$env:LOCALAPPDATA\Razer"); F='\.(xml|log|json|synapse3)$' },
        @{ B='SteelSeries GG';   P=@("$env:LOCALAPPDATA\steelseries-engine-3-client","$env:PROGRAMDATA\SteelSeries"); F='\.(json|ldb|log|db)$' },
        @{ B='Roccat Swarm';     P=@("$env:APPDATA\ROCCAT\SWARM"); F='macro_list\.dat$|custom_macro_list|\.(xml|dat)$' },
        @{ B='Redragon';         P=@((gci $docs -Directory -EA 0 | ? { $_.Name -match 'Gaming Mouse|Redragon' } | % { $_.FullName })); F='MacroData\.db$|\.(db|ini|cfg)$' },
        @{ B='Glorious / YanPol';P=@("$env:APPDATA\BY-COMBO2","$env:APPDATA\BYCOMBO-2"); F='\.(json|ini|mac|cfg)$' },
        @{ B='Cooler Master';    P=@("$env:LOCALAPPDATA\CoolerMaster","$env:APPDATA\CoolerMaster","$env:PROGRAMDATA\CoolerMaster"); F='\.(json|xml|ini|db)$' },
        @{ B='Bloody';           P=@('C:\Program Files (x86)\Bloody7\Bloody7\Data\Mouse\English\ScriptsMacros\GunLib','C:\Program Files (x86)\Bloody7',"$env:APPDATA\Bloody"); F='\.(amc2|mgn|ini|bwp)$' },
        @{ B='Mad Catz';         P=@('C:\Program Files (x86)\Mad Catz','C:\Program Files\Mad Catz',"$env:APPDATA\Mad Catz"); F='\.(pr0|xml|ini|json)$' },
        @{ B='Mars Gaming';      P=@('C:\Program Files (x86)\Mars Gaming',"$env:APPDATA\Mars Gaming"); F='\.(xml|ini|cfg)$' },
        @{ B='Ayax / Noganet';   P=@('C:\Program Files\AYAX GamingMouse','C:\Program Files (x86)\AYAX GamingMouse'); F='record\.ini$|\.(ini|cfg)$' },
        @{ B='Krom Kolt';        P=@("$env:LOCALAPPDATA\VirtualStore\Program Files (x86)\KROM KOLT\Config",'C:\Program Files (x86)\KROM KOLT'); F='sequence\.dat$|\.(dat|ini)$' },
        @{ B='BlackWeb';         P=@('C:\Blackweb Gaming AP\config'); F='\.ma32aiy$|\.(ini|cfg)$' },
        @{ B='MotoSpeed';        P=@('C:\Program Files (x86)\MotoSpeed Gaming Mouse'); F='\.(bin|ini|cfg)$' },
        @{ B='Asus ROG Armoury'; P=@("$docs\ASUS\ROG\ROG Armoury\common"); F='\.(xml|json|cfg|macro)$' },
        @{ B='Corsair iCUE';     P=@("$env:APPDATA\Corsair\CUE","$env:LOCALAPPDATA\Corsair\CUE","$env:APPDATA\Corsair\CUE4","$env:APPDATA\Corsair\CUE5"); F='\.cuecfg$|\.(xml|cfg|json)$' }
    )
    if ($targetBox -and $script:pnlMouseBtns) { $script:pnlMouseBtns.Controls.Clear() }
    $foundAny = 0
    foreach ($br in $brands) {
        $exDirs = @($br.P | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique)
        if ($exDirs.Count -eq 0) { continue }
        $foundAny = 1
        foreach ($ed in $exDirs) {
            $di = [IO.DirectoryInfo]$ed
            $dMod = $di.LastWriteTime
            $files = @(gci $ed -File -Force -Recurse -Depth 3 -EA 0 | ? { $_.Name -match $br.F } | sort LastWriteTime -Descending)
            $recentF = @($files | ? { $_.LastWriteTime -ge $cut })
            $hdrCol = if ($recentF.Count -gt 0 -or $dMod -ge $cut) { 'Red' } else { 'Yellow' }
            wLog "  [$($br.B)] $ed  (папка изм: $($dMod.ToString('yyyy-MM-dd HH:mm:ss')) | свежих файлов: $($recentF.Count))" $hdrCol $box
            if ($recentF.Count -gt 0) { addR 'Warn' "ПО мыши [$($br.B)]: свежие изменения конфигов ($($recentF.Count) шт) в $ed" }
            foreach ($rf in ($files | select -First 5)) {
                $fCol = if ($rf.LastWriteTime -ge $cut) { 'Red' } else { 'Gray' }
                wLog "    $($rf.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) | $([math]::Round($rf.Length/1KB,1)) KB | $($rf.FullName)" $fCol $box
            }
            if ($targetBox -and $script:pnlMouseBtns) {
                $ob = New-FlatBtn "Открыть: $($br.B)" 0 0 175 28 $cBtn
                $ob.Margin = New-Object Windows.Forms.Padding(3)
                $ob.Tag = $ed
                $ob.Add_Click({ Start-Process explorer.exe -ArgumentList "`"$($this.Tag)`"" })
                [void]$script:pnlMouseBtns.Controls.Add($ob)
            }
        }
    }
    if (!$foundAny) { wLog "  Папки конфигураций известных брендов игровых мышей не найдены." 'Green' $box }
}

function fRep {
    wLog "`r`n============================================================" 'Cyan'
    wLog "  ИТОГОВЫЙ ОТЧЁТ ПРОВЕРКИ (Feelz.GG п. 2.1 / 2.4 | период $($script:hrs)ч)" 'Cyan'
    wLog "============================================================" 'Cyan'
    if ($script:rpt.Crit.Count -gt 0) {
        wLog "`r`n  [КРИТИЧНО - ПРИЗНАКИ ЧИТОВ / МАКРОСОВ / ИНЖЕКТА] ($($script:rpt.Crit.Count)):" 'Red'
        foreach ($x in $script:rpt.Crit) { wLog "    [!] $x" 'Red' }
    }
    if ($script:rpt.Tamper.Count -gt 0) {
        wLog "`r`n  [ПРИЗНАКИ ПОДГОТОВКИ / ОТКЛЮЧЕНЫ СЛУЖБЫ И МЕХАНИЗМЫ] ($($script:rpt.Tamper.Count)):" 'Magenta'
        foreach ($x in $script:rpt.Tamper) { wLog "    [*] $x" 'Magenta' }
    }
    if ($script:rpt.Warn.Count -gt 0) {
        wLog "`r`n  [КОСВЕННЫЕ СЛЕДЫ - ПРОВЕРИТЬ ГЛАЗАМИ] ($($script:rpt.Warn.Count)):" 'Yellow'
        foreach ($x in $script:rpt.Warn) { wLog "    [-] $x" 'Yellow' }
    }
    if ($script:rpt.Crit.Count -eq 0 -and $script:rpt.Tamper.Count -eq 0 -and $script:rpt.Warn.Count -eq 0) {
        wLog "`r`n  Автоматических флагов не найдено. Проверь папку mods и процессы глазами." 'Green'
    }
    wLog "`r`n  Памятка: 1 артефакт = версия, несколько сходящихся = вывод." 'Gray'
    wLog "  Feelz.GG п.2.1 (читы/автокликеры/макросы/пакеты): бан 30д -> навсегда." 'Gray'
    wLog "============================================================" 'Cyan'
}

# ==================== СОЗДАНИЕ ОКНА GUI ====================
$form = New-Object Windows.Forms.Form
$form.Text = 'FEELZ.GG SS HUB — Панель проверки'
$form.Size = New-Object Drawing.Size(1080, 700)
$form.MinimumSize = New-Object Drawing.Size(980, 620)
$form.StartPosition = [Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = $cBg
$form.ForeColor = $cText
$form.AutoScaleMode = [Windows.Forms.AutoScaleMode]::None

# Верхняя шапка
$pnlTop = New-Object Windows.Forms.Panel
$pnlTop.Dock = [Windows.Forms.DockStyle]::Top
$pnlTop.Height = 54
$pnlTop.BackColor = $cSide
[void]$form.Controls.Add($pnlTop)

$lblLogo = New-Object Windows.Forms.Label
$lblLogo.Text = 'FEELZ.GG SS HUB'
$lblLogo.Font = $fTitle
$lblLogo.ForeColor = [Drawing.Color]::FromArgb(86, 204, 242)
$lblLogo.Location = New-Object Drawing.Point(16, 15)
$lblLogo.AutoSize = $true
[void]$pnlTop.Controls.Add($lblLogo)

$lblAdm = New-Object Windows.Forms.Label
$lblAdm.Text = if ($script:isAdm) { '● АДМИН' } else { '● БЕЗ АДМИНА (часть скрыта!)' }
$lblAdm.Font = $fBtn
$lblAdm.ForeColor = if ($script:isAdm) { [Drawing.Color]::FromArgb(72, 219, 130) } else { [Drawing.Color]::FromArgb(255, 95, 95) }
$lblAdm.Location = New-Object Drawing.Point(195, 18)
$lblAdm.AutoSize = $true
[void]$pnlTop.Controls.Add($lblAdm)

$lblPer = New-Object Windows.Forms.Label
$lblPer.Text = 'Период (ч):'
$lblPer.Font = $fText
$lblPer.ForeColor = $cMuted
$lblPer.Location = New-Object Drawing.Point(495, 18)
$lblPer.AutoSize = $true
[void]$pnlTop.Controls.Add($lblPer)

$cmbHrs = New-Object Windows.Forms.ComboBox
$cmbHrs.Location = New-Object Drawing.Point(575, 14)
$cmbHrs.Size = New-Object Drawing.Size(65, 26)
$cmbHrs.DropDownStyle = [Windows.Forms.ComboBoxStyle]::DropDownList
$cmbHrs.BackColor = $cCard; $cmbHrs.ForeColor = $cText; $cmbHrs.Font = $fBtn
@('2','6','12','24','48','72') | % { [void]$cmbHrs.Items.Add($_) }
$cmbHrs.SelectedItem = '24'
$cmbHrs.Add_SelectedIndexChanged({ $script:hrs = [int]$cmbHrs.SelectedItem })
[void]$pnlTop.Controls.Add($cmbHrs)

$btnSite = New-FlatBtn '🌐 ss.feelz.gg' 655 11 130 32 $cBlue
$btnSite.Add_Click({ Open-Url 'https://ss.feelz.gg' })
[void]$pnlTop.Controls.Add($btnSite)

$btnCopy = New-FlatBtn 'Копировать лог' 795 11 130 32 $cBtn
$btnCopy.Add_Click({ if ($script:rtbMain.Text) { [Windows.Forms.Clipboard]::SetText($script:rtbMain.Text) } })
[void]$pnlTop.Controls.Add($btnCopy)

$btnClr = New-FlatBtn 'Очистить' 935 11 110 32 $cBtn
$btnClr.Add_Click({ $script:rtbMain.Clear(); clearR })
[void]$pnlTop.Controls.Add($btnClr)

# Левое меню категорий
$pnlSide = New-Object Windows.Forms.Panel
$pnlSide.Dock = [Windows.Forms.DockStyle]::Left
$pnlSide.Width = 215
$pnlSide.BackColor = $cSide
[void]$form.Controls.Add($pnlSide)

# Основной контейнер вкладок
$pnlBody = New-Object Windows.Forms.Panel
$pnlBody.Dock = [Windows.Forms.DockStyle]::Fill
$pnlBody.BackColor = $cBg
[void]$form.Controls.Add($pnlBody)
$pnlBody.BringToFront()

$script:pages = @{}
$script:navBtns = @()

function Switch-Page([string]$key) {
    foreach ($k in $script:pages.Keys) { $script:pages[$k].Visible = ($k -eq $key) }
    foreach ($nb in $script:navBtns) {
        if ($nb.Tag -eq $key) { $nb.BackColor = $cBlue } else { $nb.BackColor = $cSide }
    }
}

$navItems = @(
    @{ K='main';  T='  ▶  Основной чек' },
    @{ K='mouse'; T='  🖱  Мыши и Макросы' },
    @{ K='ps_mc'; T='  📂  Скрипты: MC / BAM' },
    @{ K='ps_sy'; T='  📂  Скрипты: Система' },
    @{ K='dl';    T='  ⬇  Утилиты (Скачать)' }
)
$ny = 16
foreach ($ni in $navItems) {
    $nb = New-FlatBtn $ni.T 10 $ny 195 40 $cSide
    $nb.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
    $nb.Tag = $ni.K
    $nb.Add_Click({ Switch-Page $this.Tag })
    [void]$pnlSide.Controls.Add($nb)
    $script:navBtns += $nb
    $ny += 46
}

$lblSideHint = New-Object Windows.Forms.Label
$lblSideHint.Text = "Feelz.GG п. 2.1:`r`nЧиты, автокликеры,`r`nмакросы, пакеты:`r`n30д -> навсегда.`r`n`r`nп. 2.4 Обход бана:`r`n30д -> навсегда."
$lblSideHint.Font = New-Object Drawing.Font('Segoe UI', 8.2)
$lblSideHint.ForeColor = $cMuted
$lblSideHint.Location = New-Object Drawing.Point(16, 480)
$lblSideHint.Size = New-Object Drawing.Size(185, 140)
[void]$pnlSide.Controls.Add($lblSideHint)

# ---------- СТРАНИЦА 1: ОСНОВНОЙ ЧЕК ----------
$pgMain = New-Object Windows.Forms.Panel
$pgMain.Dock = [Windows.Forms.DockStyle]::Fill
$pgMain.Padding = New-Object Windows.Forms.Padding(12)
[void]$pnlBody.Controls.Add($pgMain)
$script:pages['main'] = $pgMain

$pnlMainTop = New-Object Windows.Forms.Panel
$pnlMainTop.Dock = [Windows.Forms.DockStyle]::Top
$pnlMainTop.Height = 92
[void]$pgMain.Controls.Add($pnlMainTop)

$btnAll = New-FlatBtn '▶ ПОЛНЫЙ ЧЕК (1-4 + МЫШИ + ОТЧЁТ)' 0 0 320 38 $cGreen
$btnAll.Add_Click({ clearR; $script:rtbMain.Clear(); f1; f2; f3; f4; fMouse; fRep })
[void]$pnlMainTop.Controls.Add($btnAll)

$script:chkOpenMods = New-Object Windows.Forms.CheckBox
$script:chkOpenMods.Text = 'Авто-открывать папку mods'
$script:chkOpenMods.Checked = $true
$script:chkOpenMods.ForeColor = $cMuted
$script:chkOpenMods.Font = $fText
$script:chkOpenMods.Location = New-Object Drawing.Point(335, 9)
$script:chkOpenMods.AutoSize = $true
[void]$pnlMainTop.Controls.Add($script:chkOpenMods)

$b1 = New-FlatBtn '[1] MC + Modrinth' 0 46 155 34 $cBtn; $b1.Add_Click({ f1 }); [void]$pnlMainTop.Controls.Add($b1)
$b2 = New-FlatBtn '[2] Файлы/Prefetch' 162 46 160 34 $cBtn; $b2.Add_Click({ f2 }); [void]$pnlMainTop.Controls.Add($b2)
$b3 = New-FlatBtn '[3] BAM / Реестр' 329 46 150 34 $cBtn; $b3.Add_Click({ f3 }); [void]$pnlMainTop.Controls.Add($b3)
$b4 = New-FlatBtn '[4] 12 Служб/Система' 486 46 175 34 $cBtn; $b4.Add_Click({ f4 }); [void]$pnlMainTop.Controls.Add($b4)
$bR = New-FlatBtn '[R] Итоговый отчёт' 668 46 155 34 $cBlue; $bR.Add_Click({ fRep }); [void]$pnlMainTop.Controls.Add($bR)

$script:rtbMain = New-Object Windows.Forms.RichTextBox
$script:rtbMain.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbMain.BackColor = $cTerm
$script:rtbMain.ForeColor = $cText
$script:rtbMain.Font = $fMono
$script:rtbMain.ReadOnly = $true
$script:rtbMain.BorderStyle = [Windows.Forms.BorderStyle]::None
$script:rtbMain.WordWrap = $false
[void]$pgMain.Controls.Add($script:rtbMain)
$script:rtbMain.BringToFront()

# ---------- СТРАНИЦА 2: МЫШИ И МАКРОСЫ ----------
$pgMouse = New-Object Windows.Forms.Panel
$pgMouse.Dock = [Windows.Forms.DockStyle]::Fill
$pgMouse.Padding = New-Object Windows.Forms.Padding(12)
$pgMouse.Visible = $false
[void]$pnlBody.Controls.Add($pgMouse)
$script:pages['mouse'] = $pgMouse

$pnlMTop = New-Object Windows.Forms.Panel
$pnlMTop.Dock = [Windows.Forms.DockStyle]::Top
$pnlMTop.Height = 46
[void]$pgMouse.Controls.Add($pnlMTop)

$btnScanM = New-FlatBtn '▶ Сканировать ПО 17 брендов мышей' 0 2 280 36 $cGreen
$btnScanM.Add_Click({ $script:rtbMouse.Clear(); fMouse $script:rtbMouse })
[void]$pnlMTop.Controls.Add($btnScanM)

$btnAct = New-FlatBtn '📂 Папка ActivitiesCache.db (WxTCmd)' 292 2 275 36 $cTeal
$btnAct.Add_Click({
    $cdp = "$env:LOCALAPPDATA\ConnectedDevicesPlatform"
    if ([IO.Directory]::Exists($cdp)) { Start-Process explorer.exe -ArgumentList "`"$cdp`"" }
    else { [Windows.Forms.MessageBox]::Show("Папка ConnectedDevicesPlatform не найдена", "FEELZ SS HUB") }
})
[void]$pnlMTop.Controls.Add($btnAct)

$script:pnlMouseBtns = New-Object Windows.Forms.FlowLayoutPanel
$script:pnlMouseBtns.Dock = [Windows.Forms.DockStyle]::Top
$script:pnlMouseBtns.Height = 42
$script:pnlMouseBtns.AutoScroll = $true
$script:pnlMouseBtns.BackColor = $cBg
[void]$pgMouse.Controls.Add($script:pnlMouseBtns)

$script:rtbMouse = New-Object Windows.Forms.RichTextBox
$script:rtbMouse.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbMouse.BackColor = $cTerm
$script:rtbMouse.ForeColor = $cText
$script:rtbMouse.Font = $fMono
$script:rtbMouse.ReadOnly = $true
$script:rtbMouse.BorderStyle = [Windows.Forms.BorderStyle]::None
$script:rtbMouse.WordWrap = $false
[void]$pgMouse.Controls.Add($script:rtbMouse)
$script:rtbMouse.BringToFront()

# Хелпер для создания вкладки со списком тулок (папки + кнопки + описание)
function Add-ToolPage([string]$key, $sections) {
    $pg = New-Object Windows.Forms.FlowLayoutPanel
    $pg.Dock = [Windows.Forms.DockStyle]::Fill
    $pg.FlowDirection = [Windows.Forms.FlowDirection]::TopDown
    $pg.WrapContents = $false
    $pg.AutoScroll = $true
    $pg.Padding = New-Object Windows.Forms.Padding(12)
    $pg.Visible = $false
    [void]$pnlBody.Controls.Add($pg)
    $script:pages[$key] = $pg
    foreach ($sec in $sections) {
        $hl = New-Object Windows.Forms.Label
        $hl.Text = $sec.Header
        $hl.Font = $fSec
        $hl.ForeColor = [Drawing.Color]::FromArgb(86, 204, 242)
        $hl.Size = New-Object Drawing.Size(800, 26)
        $hl.Margin = New-Object Windows.Forms.Padding(2, 10, 0, 4)
        [void]$pg.Controls.Add($hl)
        foreach ($it in $sec.Items) {
            $card = New-Object Windows.Forms.Panel
            $card.Size = New-Object Drawing.Size(810, 48)
            $card.BackColor = $cCard
            $card.Margin = New-Object Windows.Forms.Padding(2, 2, 2, 4)
            $col = if ($it.Col) { $it.Col } elseif ($it.Type -eq 'dl') { $cTeal } else { $cBlue }
            $btnTxt = if ($it.Type -eq 'dl') { "⬇  $($it.Name)" } else { "▶  $($it.Name)" }
            $b = New-FlatBtn $btnTxt 8 7 235 34 $col
            $b.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
            $b.Tag = $it
            if ($it.Type -eq 'dl') {
                $b.Add_Click({ Open-Url $this.Tag.Url })
            } else {
                $b.Add_Click({ Run-RemotePs1 $this.Tag.Name $this.Tag.Url })
            }
            [void]$card.Controls.Add($b)
            $dl = New-Object Windows.Forms.Label
            $dl.Text = $it.Desc
            $dl.Font = $fText
            $dl.ForeColor = $cText
            $dl.Location = New-Object Drawing.Point(254, 6)
            $dl.Size = New-Object Drawing.Size(546, 36)
            $dl.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
            [void]$card.Controls.Add($dl)
            [void]$pg.Controls.Add($card)
        }
    }
}

# ---------- СТРАНИЦА 3: СКРИПТЫ MC, МОДЫ, DOOMSDAY, BAM, PREFETCH ----------
Add-ToolPage 'ps_mc' @(
    @{ Header='📁  MINECRAFT, МОДЫ, JVM, АЛЬТЫ И DOOMSDAY'; Items=@(
        @{ Type='ps'; Name='MeowModAnalyzer';      Url='https://raw.githubusercontent.com/MeowTonynoh/MeowModAnalyzer/main/MeowModAnalyzer.ps1'; Desc='Анализатор модов: проверяет .jar на подмену, хеши Modrinth, скрытые флаги и подозрительные классы.' },
        @{ Type='ps'; Name='HabibiModAnalyzer';    Url='https://raw.githubusercontent.com/HadronCollision/PowershellScripts/refs/heads/main/HabibiModAnalyzer.ps1'; Desc='Второй популярный анализатор модов — удобно для перепроверки, если Meow пропустил редкий мод.' },
        @{ Type='ps'; Name='JAR Parser';           Url='https://raw.githubusercontent.com/NoDiff-del/JARParser/refs/heads/main/JARParser.ps1'; Desc='Разбирает .jar файлы, достаёт внутренние классы, манифест и подозрительные совпадения.' },
        @{ Type='ps'; Name='JVM Inspector';        Url='https://raw.githubusercontent.com/MeowTonynoh/Tonynoh-PS1/main/JVM-Inspector.ps1'; Desc='Инспектор Java Virtual Machine: смотрит аргументы запуска, флаги, пути и параметры живой JVM.' },
        @{ Type='ps'; Name='Alt Detector (п.2.4)'; Url='https://raw.githubusercontent.com/Enr1c0o/Powershell-Scripts/refs/heads/main/Alt-Detector.ps1'; Desc='Ищет твинки/альт-аккаунты по файлам лаунчеров и логам (обход бана/мута по п. 2.4 Feelz.GG).' },
        @{ Type='ps'; Name='DoomsDay (Improved)';  Url='https://raw.githubusercontent.com/zedoonvm1/powershell-scripts/refs/heads/main/DoomsDayDetector.ps1'; Desc='Улучшенный детектор Doomsday Client (от ZEMI/Zedoon) — проверять первым среди DD-поисковиков.' },
        @{ Type='ps'; Name='DoomsDay (Lily)';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1'; Desc='Альтернативный поиск следов Doomsday Client от Lily.' },
        @{ Type='ps'; Name='DoomsDay (l4rpsucks)'; Url='https://raw.githubusercontent.com/l4rpsucks/Scripts/refs/heads/main/dd-finder.ps1'; Desc='Классический скрипт поиска следов Doomsday Client.' }
    )},
    @{ Header='📁  BAM, PREFETCH И ТОМА ДИСКОВ'; Items=@(
        @{ Type='ps'; Name='RedLotus BAM';         Url='https://raw.githubusercontent.com/PureIntent/ScreenShare/main/RedLotusBam.ps1'; Desc='Продвинутый парсер BAM: показывает все запущенные .exe с временем, статусом удаления и подписью.' },
        @{ Type='ps'; Name='Spokwn BAM';           Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/bamparser.ps1'; Desc='Быстрый парсер BAM от Spokwn в отдельной таблице.' },
        @{ Type='ps'; Name='BAM Deleted Keys';     Url='https://raw.githubusercontent.com/Florinyoq/Screenshare/refs/heads/main/bam.ps1'; Desc='Проверяет следы удаления/подчистки ключей в ветке BAM.' },
        @{ Type='ps'; Name='Prefetch Integrity';   Url='https://raw.githubusercontent.com/bacanoicua/Screenshare/main/RedLotusPrefetchIntegrityAnalyzer.ps1'; Desc='Проверяет целостность Prefetch: подмены, ReadOnly, выключенный SysMain и ручные чистки.' },
        @{ Type='ps'; Name='HardDisk Conv (Lily)'; Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1'; Desc='Переводит пути вида \Device\HarddiskVolume3 из BAM/дампов в обычные буквы дисков (C:, D:, флешки).' },
        @{ Type='ps'; Name='HardDisk Conv (RL)';   Url='https://raw.githubusercontent.com/bacanoicua/Screenshare/main/RedLotusHardDiskVolumeConverter.ps1'; Desc='Аналог конвертера HarddiskVolume от RedLotus.' }
    )}
)

# ---------- СТРАНИЦА 4: СКРИПТЫ СИСТЕМА, ЗАДАЧИ, КОМБАЙНЫ ----------
Add-ToolPage 'ps_sy' @(
    @{ Header='📁  СИСТЕМА, ФАЙЛЫ, ПОДПИСИ И ПЛАНИРОВЩИК'; Items=@(
        @{ Type='ps'; Name='Common Directories';   Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1'; Desc='Проверяет типовые папки Windows, где игроки обычно прячут читы, инжекторы и конфиги.' },
        @{ Type='ps'; Name='Streams (ADS)';        Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/Streams.ps1'; Desc='Ищет альтернативные потоки NTFS (Zone.Identifier — откуда скачан файл, и скрытые ADS-потоки).' },
        @{ Type='ps'; Name='Signatures';           Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/signatures.ps1'; Desc='Массово проверяет цифровые подписи исполняемых файлов и подсвечивает неподписанные.' },
        @{ Type='ps'; Name='Signed Sched. Tasks';  Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks'; Desc='Показывает задания планировщика Windows вместе с проверкой цифровой подписи (SigCheck).' },
        @{ Type='ps'; Name='Suspicious Scheduler'; Url='https://raw.githubusercontent.com/nolww/project-mohr/refs/heads/main/SuspiciousScheduler.ps1'; Desc='Ищет подозрительные задачи в Планировщике (автозапуск читов или скриптов чистки).' },
        @{ Type='ps'; Name='Services (Lily)';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Services.ps1'; Desc='Проверяет состояние критичных для SS служб Windows.' },
        @{ Type='ps'; Name='Service Enabler';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Service-Enabler.ps1'; Col=$cOrange; Desc='[Осторожно] Включает обратно отключённые службы (менять систему только после фиксации факта отключения!).' },
        @{ Type='ps'; Name='Remove Tampering';     Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/IHateScreensharing.ps1'; Col=$cOrange; Desc='[Осторожно] Снимает блокировки/твики, которые мешают проводить проверку (DisallowRun и т.п.).' },
        @{ Type='ps'; Name='AnyDesk Reset';        Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/anydesk.ps1'; Col=$cOrange; Desc='Сброс настроек/ID AnyDesk (используй, только если понимаешь зачем — может разорвать сессию!).' }
    )},
    @{ Header='📁  КОМБАЙНЫ (ALL-IN-ONE) И СБОРЩИКИ УТИЛИТ'; Items=@(
        @{ Type='ps'; Name='All-in-One (Enr1c0o)'; Url='https://raw.githubusercontent.com/Enr1c0o/Powershell-Scripts/refs/heads/main/All-in-one.ps1'; Desc='Большой комплексный скрипт — прогоняет сразу набор проверок артефактов Windows и Minecraft.' },
        @{ Type='ps'; Name='Mini SS (l4rpsucks)';  Url='https://raw.githubusercontent.com/l4rpsucks/Scripts/refs/heads/main/miniss.ps1'; Desc='Короткая быстрая проверка основных следов, когда нужно быстро пробежаться по системе.' },
        @{ Type='ps'; Name='Spokwn Collect All';   Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Spokwn-Collect.ps1'; Col=$cTeal; Desc='Автоматически скачивает весь набор SS-инструментов Spokwn в одну папку.' },
        @{ Type='ps'; Name='Collector + AV Excl.'; Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Collector.ps1'; Col=$cOrange; Desc='Скачивает пакет SS-инструментов и добавляет папку в исключения антивируса.' }
    )}
)

# ---------- СТРАНИЦА 5: УТИЛИТЫ ДЛЯ СКАЧИВАНИЯ (БРАУЗЕР) ----------
Add-ToolPage 'dl' @(
    @{ Header='📁  ПОИСК ПО ДИСКУ, БРАУЗЕР И СБОРЩИКИ'; Items=@(
        @{ Type='dl'; Name='Everything (voidtools)'; Url='https://www.voidtools.com/'; Desc='Мгновенный поиск файлов по всем дискам через MFT (дата, размер, regex, поиск скрытых MZ).' },
        @{ Type='dl'; Name='MSC Browser Scanner';    Url='https://github.com/ricniclac2/msc-browser-scanner/releases/tag/Beta'; Desc='Быстро сканирует загрузки браузеров на чит-jar и подозрительные .exe.' },
        @{ Type='dl'; Name='Screenshare Collector';  Url='https://github.com/txvch/Screenshare-Collector'; Desc='Сборщик популярных SS-программ в одном месте.' }
    )},
    @{ Header='📁  ПАМЯТЬ (RAM), ДАМПЫ, DMA И СЕТЬ'; Items=@(
        @{ Type='dl'; Name='Magnet DumpIt';          Url='https://www.magnetforensics.com/resources/magnet-dumpit-for-windows/'; Desc='Сверхбыстрое снятие полного дампа ОЗУ Windows (для глубокого анализа).' },
        @{ Type='dl'; Name='Magnet RAM Capture';     Url='https://www.magnetforensics.com/resources/magnet-ram-capture/'; Desc='Лёгкая утилита от Magnet Forensics для захвата физической памяти (RAM).' },
        @{ Type='dl'; Name='MarsPixel Dump Analyzer';Url='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/tag/Dev'; Desc='Автоанализ дампов ядра/ОЗУ: ищет fileless-лоадеры, LOLBins, обфускацию PS, Java-инжекты.' },
        @{ Type='dl'; Name='StormSS Fuser Finder';   Url='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip'; Desc='Поиск аппаратных DMA / FPGA fuser-устройств (если есть подозрение на второй ПК/DMA).' },
        @{ Type='dl'; Name='TCPView (Sysinternals)'; Url='https://download.sysinternals.com/files/TCPView.zip'; Desc='Показывает все активные сетевые соединения по процессам в реальном времени (против прокси-читов).' }
    )},
    @{ Header='📁  TIMELINE (ActivitiesCache), РЕЕСТР И ЗАДАЧИ'; Items=@(
        @{ Type='dl'; Name='WxTCmd (EZ Tools)';      Url='https://download.ericzimmermanstools.com/net9/WxTCmd.zip'; Desc='Парсит ActivitiesCache.db в CSV (видно запуски и копирования файлов в UTC).' },
        @{ Type='dl'; Name='Timeline Explorer';      Url='https://download.ericzimmermanstools.com/net9/TimelineExplorer.zip'; Desc='Просмотрщик CSV-таблиц от WxTCmd, MFTECmd, PECmd с быстрыми фильтрами.' },
        @{ Type='dl'; Name='Vigils Task Parser';     Url='https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe'; Desc='Отдельный .exe парсер заданий Планировщика Windows.' },
        @{ Type='dl'; Name='Registry Scanner';       Url='https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe'; Desc='Отдельный .exe сканер веток реестра на следы читов и запусков.' }
    )},
    @{ Header='📁  РАЗБОР МОДОВ, DLL И КЛИЕНТОВ (MeowTonynoh)'; Items=@(
        @{ Type='dl'; Name='MeowResolver';           Url='https://github.com/MeowTonynoh/MeowResolver'; Desc='Инструмент для разбора/деобфускации и анализа подозрительных модов.' },
        @{ Type='dl'; Name='MeowImportsChecker';     Url='https://github.com/MeowTonynoh/MeowImportsChecker'; Desc='Проверяет таблицу импортов (Imports) у DLL/EXE — палит инжекторы (VirtualAllocEx, JNI и т.д.).' },
        @{ Type='dl'; Name='MeowClientFucker';       Url='https://github.com/MeowTonynoh/MeowClientFucker'; Desc='Специализированная утилита для анализа и детекта чит-клиентов.' }
    )}
)

Switch-Page 'main'
wLog "FEELZ.GG SS HUB готов. Нажми '▶ ПОЛНЫЙ ЧЕК' или выбери раздел слева." 'Cyan'
wLog "Наверху кнопка '🌐 ss.feelz.gg' открывает сайт, а справа вверху меняется период проверки (сейчас $($script:hrs)ч)." 'Gray'

[void]$form.ShowDialog()
