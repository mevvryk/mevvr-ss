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
$script:cheatRx = 'killaura|aimassist|triggerbot|autoclick|opautoclick|gsautoclick|speedautoclick|tinytask|autohotkey|keyran|macrogamer|xmouse|xmbutton|clumsy|netlimiter|lagswitch|cheatengine|extremeinjector|xenos|ghinjector|vape|slinky|drip|doomsday|exloader|celestial|nursultan|expensive|wexside|catlavan|wurst|meteor|aristois|liquidbounce|baritone|freecam|xray|anchormacro|autoanchor|crystalaura|autototem|prestige|boze|rusherhack|futureclient|selfdestruct|francium|liminar|deltaclient|haruka|avalone|whiteghost|nevermore|backtrack|fakelag|skript\.gg|susano'
$script:cleanRx = 'fsutil\s+usn\s+deletejournal|wevtutil\s+cl|Clear-EventLog|vssadmin\s+delete\s+shadows|sc\s+(stop|config).*(SysMain|PcaSvc|DPS|EventLog|bam)|reg\s+(delete|add).*(Prefetch|bam|UserAssist|Store)|EnablePrefetcher'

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

$fTitle = New-Object Drawing.Font('Segoe UI', 11.5, [Drawing.FontStyle]::Bold)
$fSec   = New-Object Drawing.Font('Segoe UI', 9.5, [Drawing.FontStyle]::Bold)
$fBtn   = New-Object Drawing.Font('Segoe UI', 8.8, [Drawing.FontStyle]::Bold)
$fText  = New-Object Drawing.Font('Segoe UI', 8.6)
$fMono  = New-Object Drawing.Font('Consolas', 9)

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
        $arg = "-NoExit -ExecutionPolicy Bypass -Command `"[Net.ServicePointManager]::SecurityProtocol=3072; `$Host.UI.RawUI.WindowTitle='$st'; Write-Host 'Start: $st' -ForegroundColor Cyan; Invoke-Expression (Invoke-RestMethod '$su')`""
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

function New-FlatBtn([string]$txt, [int]$w, [int]$h, $bg, $fg = $null) {
    $b = New-Object Windows.Forms.Button
    $b.Text = $txt
    $b.Size = New-Object Drawing.Size($w, $h)
    $b.FlatStyle = [Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $bg
    $b.ForeColor = if ($fg) { $fg } else { $cText }
    $b.Font = $fBtn
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    $b.Margin = New-Object Windows.Forms.Padding(3)
    return $b
}

# ==================== ФУНКЦИИ ОСНОВНОГО ЧЕКА ====================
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
                    $resp = Invoke-RestMethod -Uri 'https://api.modrinth.com/v2/version_files' -Method Post -ContentType 'application/json' -Headers @{'User-Agent'='FeelzSSHub/4.0'} -Body $body -TimeoutSec 10 -EA Stop
                    if ($resp) { foreach ($prop in $resp.PSObject.Properties) { $mrMap[$prop.Name.ToLower()] = $prop.Value.project_id } }
                }
                $mrApiOk = $true
                $pids = @($mrMap.Values | ? { $_ } | sort -Unique)
                if ($pids.Count -gt 0) {
                    for ($i = 0; $i -lt $pids.Count; $i += 100) {
                        $pChunk = $pids[$i..([math]::Min($i + 99, $pids.Count - 1))]
                        $pJson = '[' + (($pChunk | % { '"' + $_ + '"' }) -join ',') + ']'
                        $pResp = Invoke-RestMethod -Uri ('https://api.modrinth.com/v2/projects?ids=' + [uri]::EscapeDataString($pJson)) -Method Get -Headers @{'User-Agent'='FeelzSSHub/4.0'} -TimeoutSec 10 -EA Stop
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
                    $col = if ($x.Name -match $script:cheatRx -or $x.Name -notmatch '\.EXE-[0-9A-F]{8}\.pf$') { 'Red' } elseif ($x.Name -match '^(RUNDLL32|REGSVR32|FSUTIL|WEVTUTIL|SC|REG|REGEDIT|CMD|POWERSHELL|VSSADMIN)\.EXE') { 'Yellow' } else { 'White' }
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
            wLog "  [$($br.B)] $ed  (папка изм: $($dMod.ToString('yyyy-MM-dd HH:mm:ss')) | свежих: $($recentF.Count))" $hdrCol $box
            if ($recentF.Count -gt 0) { addR 'Warn' "ПО мыши [$($br.B)]: свежие изменения конфигов ($($recentF.Count) шт) в $ed" }
            foreach ($rf in ($files | select -First 5)) {
                $fCol = if ($rf.LastWriteTime -ge $cut) { 'Red' } else { 'Gray' }
                wLog "    $($rf.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) | $([math]::Round($rf.Length/1KB,1)) KB | $($rf.FullName)" $fCol $box
            }
            if ($targetBox -and $script:pnlMouseBtns) {
                $ob = New-FlatBtn "Открыть: $($br.B)" 168 28 $cBtn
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
    wLog "  ИТОГОВЫЙ ОТЧЁТ ПРОВЕРКИ (Feelz.GG п. 2.1 / 2.4 | $($script:hrs)ч)" 'Cyan'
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

# ==================== АВТОМАТИЗАЦИЯ SYSTEM INFORMER ====================
function fSI-RecentStart {
    $b = $script:rtbSI
    wLog "`r`n=== ПОСЛЕДНИЕ ЗАПУЩЕННЫЕ ПРОЦЕССЫ И LOGON TIME ===" 'Cyan' $b
    try { $bt = (gcim Win32_OperatingSystem -EA Stop).LastBootUpTime; wLog ("  Запуск системы (Boot):   " + $bt.ToString('yyyy-MM-dd HH:mm:ss')) 'White' $b } catch {}
    try {
        $ls = @(gcim Win32_LogonSession -Filter "LogonType=2 OR LogonType=11" -EA Stop | sort StartTime -Descending | select -First 3)
        foreach ($s in $ls) { wLog ("  Вход пользователя (LogonType $($s.LogonType)): " + $s.StartTime.ToString('yyyy-MM-dd HH:mm:ss')) 'Green' $b }
    } catch { wLog "  LogonSession недоступен (нужны права админа)" 'Yellow' $b }
    $svcMap = @{}
    try { gcim Win32_Service -Filter "State='Running'" -EA Stop | % { $pidS = [int]$_.ProcessId; if ($pidS -gt 0) { if (-not $svcMap[$pidS]) { $svcMap[$pidS] = @() }; $svcMap[$pidS] += $_.Name } } } catch {}
    $procs = @(Get-Process -EA 0 | % {
        $st = try { $_.StartTime } catch { $null }
        if ($st) {
            $path = try { $_.MainModule.FileName } catch { '' }
            $sv = if ($svcMap.ContainsKey($_.Id)) { ' [Службы: ' + (($svcMap[$_.Id] | select -First 4) -join ',') + ']' } else { '' }
            [pscustomobject]@{ T=$st; D=$st.ToString('HH:mm:ss'); P=$_.ProcessName; Id=$_.Id; Info=$sv; Path=$path }
        }
    } | ? { $_ } | sort T -Descending | select -First 28)
    wLog "  -- Топ-28 самых свежих процессов (аналог Relative start time) --" 'DarkCyan' $b
    foreach ($pr in $procs) {
        $col = if ($pr.Info -match 'PcaSvc|DPS|SysMain|EventLog|bam' -or $pr.P -eq 'explorer') { 'Yellow' } elseif ($pr.Path -match '\\(?:Temp|Downloads|Desktop)\\') { 'Red' } else { 'White' }
        wLog ("  {0} | PID {1,-6} | {2,-20} {3} {4}" -f $pr.D, $pr.Id, $pr.P, $pr.Info, $pr.Path) $col $b
    }
}

function fSI-UnsignedProcs {
    $b = $script:rtbSI
    wLog "`r`n=== НЕПОДПИСАННЫЕ ЗАПУЩЕННЫЕ ПРОЦЕССЫ ===" 'Cyan' $b
    $wd = [regex]::Escape($env:WINDIR)
    $checked = @{}; $cnt = 0
    foreach ($p in (Get-Process -EA 0)) {
        $fp = try { $p.MainModule.FileName } catch { $null }
        if (-not $fp -or $fp -match "^$wd\\(?:System32|SysWOW64)\\") { continue }
        if (-not $checked.ContainsKey($fp)) {
            $sg = Get-AuthenticodeSignature $fp -EA 0
            $checked[$fp] = if ($sg) { $sg.Status.ToString() } else { 'NoSig' }
        }
        if ($checked[$fp] -ne 'Valid') {
            $cnt++
            $col = if ($fp -match '\\(?:Temp|Downloads|Desktop|AppData)\\|^[^C]:\\') { 'Red' } else { 'Yellow' }
            wLog ("  [{0}] PID {1,-6} | {2,-18} | {3}" -f $checked[$fp], $p.Id, $p.ProcessName, $fp) $col $b
        }
    }
    if ($cnt -eq 0) { wLog "  Неподписанных запущенных процессов вне System32 не найдено." 'Green' $b }
}

function fSI-DnsCache {
    $b = $script:rtbSI
    wLog "`r`n=== DNS-КЭШ СИСТЕМЫ (АНАЛОГ ДАМПА DNSCACHE) ===" 'Cyan' $b
    $entries = @()
    try {
        $entries = @(Get-DnsClientCache -EA Stop | % { $_.Entry } | ? { $_ } | sort -Unique)
    } catch {
        $raw = ipconfig /displaydns 2>$null
        $entries = @($raw | ? { $_ -match 'Record Name|Имя записи' } | % { ($_ -split ':',2)[1].Trim() } | ? { $_ } | sort -Unique)
    }
    if ($entries.Count -eq 0) { wLog "  DNS-кэш пуст или служба Dnscache остановлена." 'Yellow' $b; return }
    wLog "  Всего уникальных доменов в кэше: $($entries.Count)" 'Gray' $b
    $sus = @($entries | ? { $_ -match '(\.(gg|xyz|in|cc|su|to|club|pw|top)$)|vape|slinky|drip|doomsday|nursultan|celestial|wexside|expensive|meteor|wurst|liquidbounce|cheat|bypass|skript|susano|echo\.ac|feelz' })
    if ($sus.Count -eq 0) { wLog "  Доменов зон .gg/.xyz/.in/.cc или чит-ключевых слов не найдено." 'Green' $b }
    else {
        wLog "  Совпадения по зонам (.gg/.xyz/.in/.cc/читы) ($($sus.Count)):" 'Yellow' $b
        foreach ($d in $sus | select -First 60) {
            $col = if ($d -match $script:cheatRx) { 'Red' } else { 'Yellow' }
            wLog "    $d" $col $b
        }
    }
}

function fSI-SmartAndHollow {
    $b = $script:rtbSI
    wLog "`r`n=== SMARTSCREEN ADS (ANAHEIM) И HOLLOWING TEMP (THxxxx.tmp) ===" 'Cyan' $b
    $dl = (gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -EA 0).'{374DE290-123F-4565-9164-39C4925E467B}'
    $dl = if ($dl) { [Environment]::ExpandEnvironmentVariables($dl) } else { "$env:USERPROFILE\Downloads" }
    $desk = [Environment]::GetFolderPath('Desktop')
    $dirs = @($dl, $desk, $env:TEMP, "$env:WINDIR\Temp") | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique
    $thHits = @()
    foreach ($d in @($env:TEMP, "$env:WINDIR\Temp")) {
        if ($d -and [IO.Directory]::Exists($d)) {
            $thHits += @(gci $d -File -Force -EA 0 | ? { $_.Name -match '^TH[a-zA-Z0-9]{4}\.tmp$' })
        }
    }
    if ($thHits) {
        foreach ($th in $thHits) { wLog "  ! HOLLOWING TEMP: $($th.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) | $($th.FullName)" 'Red' $b }
    } else { wLog "  Файлы THxxxx.tmp в Temp не найдены." 'Green' $b }
    $ssCnt = 0
    foreach ($d in $dirs) {
        gci $d -File -Force -Recurse -Depth 1 -EA 0 | ? { $_.Extension -match '^\.(exe|dll|jar|msi|bat|zip|rar)$' } | % {
            $fp = $_.FullName
            $ss = try { gc $fp -Stream SmartScreen -EA Stop } catch { $null }
            if ($ss) {
                $ssCnt++
                wLog "  ! SMARTSCREEN ADS [$($ss -join ',')] -> $fp" 'Yellow' $b
            }
        }
    }
    if ($ssCnt -eq 0) { wLog "  Файлов с потоком SmartScreen ADS (anaheim/Warn) в Downloads/Desktop/Temp не найдено." 'Gray' $b }
}

# ==================== АНАЛИЗАТОР ФАЙЛА (ЭНТРОПИЯ / MINI-DiE) И USN ====================
function fAnalyzeFile {
    $b = $script:rtbUsn
    if (-not ('FileAna' -as [type])) {
        Add-Type 'using System;using System.Collections.Generic;using System.IO;using System.Text;public static class FileAna{public static double Entropy(string path,out string magic,out string[] hits){magic="";var h=new List<string>();long[] cnt=new long[256];long total=0;byte[] buf=new byte[65536];byte[] head=new byte[4];int headRead=0;byte[] sample=null;using(var fs=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete)){int r;while((r=fs.Read(buf,0,buf.Length))>0){if(headRead<4){int take=Math.Min(4-headRead,r);Array.Copy(buf,0,head,headRead,take);headRead+=take;}for(int i=0;i<r;i++)cnt[buf[i]]++;total+=r;}if(fs.Length>0){int sl=(int)Math.Min(fs.Length,12*1024*1024);sample=new byte[sl];fs.Position=0;fs.Read(sample,0,sl);}}if(headRead>=2){if(head[0]==0x4D&&head[1]==0x5A)magic="MZ (EXE/DLL/SYS)";else if(head[0]==0x50&&head[1]==0x4B)magic="PK (ZIP/JAR)";else if(head[0]==0x52&&head[1]==0x61)magic="RAR";else if(head[0]==0x37&&head[1]==0x7A)magic="7Z";else magic=BitConverter.ToString(head,0,headRead);}double ent=0.0;if(total>0){for(int i=0;i<256;i++){if(cnt[i]==0)continue;double p=(double)cnt[i]/total;ent-=p*Math.Log(p,2.0);}}if(sample!=null){string asc=Encoding.ASCII.GetString(sample);string[] keys=new string[]{"WriteProcessMemory","VirtualAllocEx","CreateRemoteThread","ReadProcessMemory","SetWindowsHookEx","GetAsyncKeyState","SendInput","mouse_event","JNI_GetCreatedJavaVMs","AttachCurrentThread","wglSwapBuffers","IsDebuggerPresent","VMProtect","Themida","UPX0","UPX1","Enigma",".vmp0","KillAura","AimAssist","AutoClicker","SelfDestruct","Backtrack","Triggerbot"};foreach(string k in keys){if(asc.IndexOf(k,StringComparison.OrdinalIgnoreCase)>=0)h.Add(k);}}hits=h.ToArray();return Math.Round(ent,3);}}'
    }
    $ofd = New-Object Windows.Forms.OpenFileDialog
    $ofd.Title = 'Выбери файл для статического анализа (без запуска)'
    $ofd.Filter = 'Исполняемые и JAR (*.exe;*.dll;*.jar;*.sys)|*.exe;*.dll;*.jar;*.sys|Все файлы (*.*)|*.*'
    if ($ofd.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { return }
    $fp = $ofd.FileName
    $fi = [IO.FileInfo]$fp
    wLog "`r`n=== СТАТИЧЕСКИЙ АНАЛИЗ ФАЙЛА (MINI-DiE) ===" 'Cyan' $b
    wLog "  Файл:   $fp" 'White' $b
    wLog ("  Размер: {0} KB | Создан: {1} | Изменён: {2}" -f [math]::Round($fi.Length/1KB,1), $fi.CreationTime.ToString('yyyy-MM-dd HH:mm:ss'), $fi.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) 'Gray' $b
    $magic = ''; $hits = $null
    $ent = [FileAna]::Entropy($fp, [ref]$magic, [ref]$hits)
    $eCol = if ($ent -ge 7.3) { 'Red' } elseif ($ent -ge 6.6) { 'Yellow' } else { 'Green' }
    $eTxt = if ($ent -ge 7.3) { '[ВЫСОКАЯ - вероятен пакер/шифрование: Themida/VMProtect/UPX]' } elseif ($ent -ge 6.6) { '[СРЕДНЯЯ/СЖАТ]' } else { '[НОРМА]' }
    wLog "  Magic:    $magic" 'White' $b
    wLog "  Энтропия: $ent / 8.0  $eTxt" $eCol $b
    $sg = Get-AuthenticodeSignature $fp -EA 0
    if ($sg) {
        $sCol = if ($sg.Status -eq 'Valid') { 'Green' } else { 'Red' }
        $subj = if ($sg.SignerCertificate) { $sg.SignerCertificate.Subject } else { '-' }
        wLog "  Подпись:  $($sg.Status) | $subj" $sCol $b
    }
    try {
        $h1 = (Get-FileHash $fp -Algorithm SHA1 -EA Stop).Hash
        $h2 = (Get-FileHash $fp -Algorithm SHA256 -EA Stop).Hash
        wLog "  SHA-1:    $h1" 'Gray' $b
        wLog "  SHA-256:  $h2" 'Gray' $b
    } catch {}
    $streams = @(Get-Item $fp -Stream * -EA 0 | ? { $_.Stream -ne ':$DATA' })
    if ($streams) {
        wLog "  Потоки NTFS (ADS):" 'Yellow' $b
        foreach ($st in $streams) {
            $sc = (gc $fp -Stream $st.Stream -EA 0) -join ' | '
            wLog "    :$($st.Stream) -> $sc" 'Yellow' $b
        }
    } else { wLog "  Потоки NTFS (ADS): нет (или копирован с FAT32)" 'Gray' $b }
    if ($hits -and $hits.Count -gt 0) {
        wLog ("  ! НАЙДЕНЫ СИГНАТУРЫ / ИМПОРТЫ ($($hits.Count)): " + ($hits -join ', ')) 'Red' $b
    } else { wLog "  Подозрительные импорты/пакеры (в первых 12 МБ): не найдены" 'Green' $b }
}

function fCheckUsn {
    $b = $script:rtbUsn
    wLog "`r`n=== ПРОВЕРКА ТОМОВ, USN JOURNAL, FAT32/exFAT И VSS ===" 'Cyan' $b
    foreach ($dr in ([IO.DriveInfo]::GetDrives() | ? { $_.IsReady })) {
        $fs = $dr.DriveFormat
        $col = if ($fs -ne 'NTFS') { 'Red' } else { 'Green' }
        $note = if ($fs -ne 'NTFS') { ' [НЕТ USN JOURNAL! Используй FTK Imager]' } else { '' }
        wLog ("  Том {0} ({1}) | ФС: {2} | {3} ГБ{4}" -f $dr.Name, $dr.DriveType, $fs, [math]::Round($dr.TotalSize/1GB,1), $note) $col $b
        if ($fs -eq 'NTFS' -and $script:isAdm) {
            $let = $dr.Name.TrimEnd('\')
            $q = fsutil usn queryjournal $let 2>&1
            if ($LASTEXITCODE -eq 0) {
                $lines = @($q | ? { $_ -match 'ID|First Usn|Next Usn|Maximum Size|Журнал|Первый|Следующий|Максимальный' } | select -First 5)
                foreach ($ln in $lines) { wLog ("    " + $ln.Trim()) 'Gray' $b }
            } else { wLog "    ! USN Journal не активен или нет доступа на $let" 'Red' $b }
        }
    }
    if (!$script:isAdm) { wLog "  Для fsutil usn queryjournal и vssadmin нужны права администратора." 'Yellow' $b }
    else {
        wLog "  -- Теневые копии тома (VSS) --" 'DarkCyan' $b
        $vss = vssadmin list shadows 2>&1
        $shCnt = @($vss | ? { $_ -match 'Shadow Copy ID|Идентификатор теневой копии' }).Count
        wLog "  Найдено теневых копий: $shCnt (если > 0, запускай MFTECmd и PECmd с ключом --vss)" $(if($shCnt -gt 0){'Green'}else{'Yellow'}) $b
    }
}

function fUsnGuide {
    $b = $script:rtbUsn
    wLog "`r`n=== ШПАРГАЛКА ПО USN JOURNAL И ЭНТРОПИИ ===" 'Cyan' $b
    wLog "  1. Timestomping (подмена дат .pf / .exe / чита):" 'Yellow' $b
    wLog "     В USN выглядит как: Basic Info Change | Close (признак вмешательства!)." 'White' $b
    wLog "  2. Hex-модификация файла:" 'Yellow' $b
    wLog "     В USN: Data Overwrite, Data Extend | Data Truncation или Data Extend | Close." 'White' $b
    wLog "  3. Удаление через Shift+Delete:" 'Yellow' $b
    wLog "     Корзину не трогает, но в USN всегда пишется File Delete | Close." 'White' $b
    wLog "  4. Подмена ADS (Zone.Identifier / SmartScreen):" 'Yellow' $b
    wLog "     В USN ищи события Stream Change." 'White' $b
    wLog "  5. Удаление самого USN Journal (fsutil usn deletejournal):" 'Yellow' $b
    wLog "     Ищи Event ID 501 (Ntfs/Operational) и ID 3079 (Application)." 'White' $b
    wLog "  6. Энтропия файла (0..8):" 'Yellow' $b
    wLog "     < 6.0 = норма; > 7.3 на неподписанном .exe/.dll = вероятно пакер (Themida/VMProtect)." 'White' $b
}

# ==================== СОЗДАНИЕ АДАПТИВНОГО ОКНА GUI ====================
$wa = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$initW = [math]::Min(1160, [math]::Max(860, $wa.Width - 40))
$initH = [math]::Min(740, [math]::Max(560, $wa.Height - 40))

$form = New-Object Windows.Forms.Form
$form.Text = 'FEELZ.GG SS HUB  |  made by mevvryk'
$form.Size = New-Object Drawing.Size($initW, $initH)
$form.MinimumSize = New-Object Drawing.Size(820, 520)
$form.StartPosition = [Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = $cBg
$form.ForeColor = $cText
$form.AutoScaleMode = [Windows.Forms.AutoScaleMode]::Font

# --- ВЕРХНЯЯ ШАПКА (АДАПТИВНАЯ) ---
$pnlTop = New-Object Windows.Forms.Panel
$pnlTop.Dock = [Windows.Forms.DockStyle]::Top
$pnlTop.Height = 52
$pnlTop.BackColor = $cSide
$pnlTop.Padding = New-Object Windows.Forms.Padding(10, 0, 10, 0)
[void]$form.Controls.Add($pnlTop)

$flTopLeft = New-Object Windows.Forms.FlowLayoutPanel
$flTopLeft.Dock = [Windows.Forms.DockStyle]::Left
$flTopLeft.AutoSize = $true
$flTopLeft.WrapContents = $false
$flTopLeft.Padding = New-Object Windows.Forms.Padding(2, 13, 0, 0)
[void]$pnlTop.Controls.Add($flTopLeft)

$lblLogo = New-Object Windows.Forms.Label
$lblLogo.Text = 'FEELZ.GG SS HUB'
$lblLogo.Font = $fTitle
$lblLogo.ForeColor = [Drawing.Color]::FromArgb(86, 204, 242)
$lblLogo.AutoSize = $true
$lblLogo.Margin = New-Object Windows.Forms.Padding(0, 0, 8, 0)
[void]$flTopLeft.Controls.Add($lblLogo)

$lblAuthor = New-Object Windows.Forms.Label
$lblAuthor.Text = '(made by mevvryk)'
$lblAuthor.Font = $fText
$lblAuthor.ForeColor = $cMuted
$lblAuthor.AutoSize = $true
$lblAuthor.Margin = New-Object Windows.Forms.Padding(0, 3, 12, 0)
[void]$flTopLeft.Controls.Add($lblAuthor)

$lblAdm = New-Object Windows.Forms.Label
$lblAdm.Text = if ($script:isAdm) { '[АДМИН OK]' } else { '[НЕТ АДМИНА!]' }
$lblAdm.Font = $fBtn
$lblAdm.ForeColor = if ($script:isAdm) { [Drawing.Color]::FromArgb(72, 219, 130) } else { [Drawing.Color]::FromArgb(255, 95, 95) }
$lblAdm.AutoSize = $true
$lblAdm.Margin = New-Object Windows.Forms.Padding(0, 3, 0, 0)
[void]$flTopLeft.Controls.Add($lblAdm)

$flTopRight = New-Object Windows.Forms.FlowLayoutPanel
$flTopRight.Dock = [Windows.Forms.DockStyle]::Right
$flTopRight.AutoSize = $true
$flTopRight.WrapContents = $false
$flTopRight.FlowDirection = [Windows.Forms.FlowDirection]::RightToLeft
$flTopRight.Padding = New-Object Windows.Forms.Padding(0, 8, 2, 0)
[void]$pnlTop.Controls.Add($flTopRight)

$btnClr = New-FlatBtn 'Очистить' 88 30 $cBtn
$btnClr.Add_Click({ $script:rtbMain.Clear(); clearR })
[void]$flTopRight.Controls.Add($btnClr)

$btnCopy = New-FlatBtn 'Копировать лог' 118 30 $cBtn
$btnCopy.Add_Click({ if ($script:rtbMain.Text) { [Windows.Forms.Clipboard]::SetText($script:rtbMain.Text) } })
[void]$flTopRight.Controls.Add($btnCopy)

$btnSite = New-FlatBtn 'ss.feelz.gg' 102 30 $cBlue
$btnSite.Add_Click({ Open-Url 'https://ss.feelz.gg' })
[void]$flTopRight.Controls.Add($btnSite)

$cmbHrs = New-Object Windows.Forms.ComboBox
$cmbHrs.Size = New-Object Drawing.Size(58, 26)
$cmbHrs.DropDownStyle = [Windows.Forms.ComboBoxStyle]::DropDownList
$cmbHrs.BackColor = $cCard; $cmbHrs.ForeColor = $cText; $cmbHrs.Font = $fBtn
$cmbHrs.Margin = New-Object Windows.Forms.Padding(3, 5, 8, 0)
@('2','6','12','24','48','72') | % { [void]$cmbHrs.Items.Add($_) }
$cmbHrs.SelectedItem = '24'
$cmbHrs.Add_SelectedIndexChanged({ $script:hrs = [int]$cmbHrs.SelectedItem })
[void]$flTopRight.Controls.Add($cmbHrs)

$lblPer = New-Object Windows.Forms.Label
$lblPer.Text = 'Период (ч):'
$lblPer.Font = $fText
$lblPer.ForeColor = $cMuted
$lblPer.AutoSize = $true
$lblPer.Margin = New-Object Windows.Forms.Padding(0, 8, 2, 0)
[void]$flTopRight.Controls.Add($lblPer)

# --- ЛЕВОЕ МЕНЮ ---
$pnlSide = New-Object Windows.Forms.Panel
$pnlSide.Dock = [Windows.Forms.DockStyle]::Left
$pnlSide.Width = 198
$pnlSide.BackColor = $cSide
[void]$form.Controls.Add($pnlSide)

$pnlSideFoot = New-Object Windows.Forms.Panel
$pnlSideFoot.Dock = [Windows.Forms.DockStyle]::Bottom
$pnlSideFoot.Height = 112
$pnlSideFoot.Padding = New-Object Windows.Forms.Padding(12, 6, 8, 8)
[void]$pnlSide.Controls.Add($pnlSideFoot)

$lblSideHint = New-Object Windows.Forms.Label
$lblSideHint.Dock = [Windows.Forms.DockStyle]::Fill
$lblSideHint.Text = "Feelz.GG п. 2.1:`r`nЧиты/макросы/пакеты`r`nБан: 30д -> навсегда`r`n`r`nmade by mevvryk"
$lblSideHint.Font = New-Object Drawing.Font('Segoe UI', 8.2)
$lblSideHint.ForeColor = $cMuted
[void]$pnlSideFoot.Controls.Add($lblSideHint)

$flNav = New-Object Windows.Forms.FlowLayoutPanel
$flNav.Dock = [Windows.Forms.DockStyle]::Fill
$flNav.FlowDirection = [Windows.Forms.FlowDirection]::TopDown
$flNav.WrapContents = $false
$flNav.AutoScroll = $true
$flNav.Padding = New-Object Windows.Forms.Padding(8, 10, 8, 6)
[void]$pnlSide.Controls.Add($flNav)
$flNav.BringToFront()

# --- ОСНОВНОЙ КОНТЕЙНЕР ---
$pnlBody = New-Object Windows.Forms.Panel
$pnlBody.Dock = [Windows.Forms.DockStyle]::Fill
$pnlBody.BackColor = $cBg
[void]$form.Controls.Add($pnlBody)
$pnlBody.BringToFront()

$script:pages = @{}
$script:navBtns = @()
$script:toolPages = @()

function Resize-ToolPage($pg) {
    if (-not $pg) { return }
    $w = [math]::Max(460, $pg.ClientSize.Width - 30)
    $pg.SuspendLayout()
    foreach ($c in $pg.Controls) { $c.Width = $w }
    $pg.ResumeLayout()
}

function Switch-Page([string]$key) {
    foreach ($k in $script:pages.Keys) { $script:pages[$k].Visible = ($k -eq $key) }
    foreach ($nb in $script:navBtns) {
        $nb.BackColor = if ($nb.Tag -eq $key) { $cBlue } else { $cSide }
    }
    if ($script:toolPages -contains $script:pages[$key]) { Resize-ToolPage $script:pages[$key] }
}

$navItems = @(
    @{ K='main';  T='[1] Основной чек' },
    @{ K='si';    T='[2] System Informer' },
    @{ K='usn';   T='[3] Файлы / USN / DiE' },
    @{ K='mouse'; T='[4] Мыши и Макросы' },
    @{ K='ps';    T='[5] Скрипты (PS1)' },
    @{ K='dl';    T='[6] Утилиты (Скачать)' }
)
foreach ($ni in $navItems) {
    $nb = New-FlatBtn $ni.T 180 38 $cSide
    $nb.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
    $nb.Padding = New-Object Windows.Forms.Padding(6, 0, 0, 0)
    $nb.Tag = $ni.K
    $nb.Add_Click({ Switch-Page $this.Tag })
    [void]$flNav.Controls.Add($nb)
    $script:navBtns += $nb
}

# ==================== [1] ОСНОВНОЙ ЧЕК ====================
$pgMain = New-Object Windows.Forms.Panel
$pgMain.Dock = [Windows.Forms.DockStyle]::Fill
$pgMain.Padding = New-Object Windows.Forms.Padding(10)
[void]$pnlBody.Controls.Add($pgMain)
$script:pages['main'] = $pgMain

$flMainTop = New-Object Windows.Forms.FlowLayoutPanel
$flMainTop.Dock = [Windows.Forms.DockStyle]::Top
$flMainTop.AutoSize = $true
$flMainTop.AutoSizeMode = [Windows.Forms.AutoSizeMode]::GrowAndShrink
$flMainTop.WrapContents = $true
$flMainTop.Padding = New-Object Windows.Forms.Padding(0, 0, 0, 6)
[void]$pgMain.Controls.Add($flMainTop)

$btnAll = New-FlatBtn 'ПОЛНЫЙ ЧЕК (1-4 + МЫШИ + ОТЧЁТ)' 270 34 $cGreen
$btnAll.Add_Click({ clearR; $script:rtbMain.Clear(); f1; f2; f3; f4; fMouse; fRep })
[void]$flMainTop.Controls.Add($btnAll)

$b1 = New-FlatBtn '[1] MC + Modrinth' 135 34 $cBtn; $b1.Add_Click({ f1 }); [void]$flMainTop.Controls.Add($b1)
$b2 = New-FlatBtn '[2] Файлы/Prefetch' 142 34 $cBtn; $b2.Add_Click({ f2 }); [void]$flMainTop.Controls.Add($b2)
$b3 = New-FlatBtn '[3] BAM / Реестр' 132 34 $cBtn; $b3.Add_Click({ f3 }); [void]$flMainTop.Controls.Add($b3)
$b4 = New-FlatBtn '[4] 12 Служб/Система' 155 34 $cBtn; $b4.Add_Click({ f4 }); [void]$flMainTop.Controls.Add($b4)
$bR = New-FlatBtn '[R] Отчёт' 90 34 $cBlue; $bR.Add_Click({ fRep }); [void]$flMainTop.Controls.Add($bR)

$script:chkOpenMods = New-Object Windows.Forms.CheckBox
$script:chkOpenMods.Text = 'Авто-открывать mods'
$script:chkOpenMods.Checked = $true
$script:chkOpenMods.ForeColor = $cMuted
$script:chkOpenMods.Font = $fText
$script:chkOpenMods.AutoSize = $true
$script:chkOpenMods.Margin = New-Object Windows.Forms.Padding(8, 10, 0, 0)
[void]$flMainTop.Controls.Add($script:chkOpenMods)

$script:rtbMain = New-Object Windows.Forms.RichTextBox
$script:rtbMain.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbMain.BackColor = $cTerm; $script:rtbMain.ForeColor = $cText; $script:rtbMain.Font = $fMono
$script:rtbMain.ReadOnly = $true; $script:rtbMain.BorderStyle = [Windows.Forms.BorderStyle]::None; $script:rtbMain.WordWrap = $false
[void]$pgMain.Controls.Add($script:rtbMain)
$script:rtbMain.BringToFront()

# ==================== [2] SYSTEM INFORMER ====================
$pgSI = New-Object Windows.Forms.Panel
$pgSI.Dock = [Windows.Forms.DockStyle]::Fill
$pgSI.Padding = New-Object Windows.Forms.Padding(10)
$pgSI.Visible = $false
[void]$pnlBody.Controls.Add($pgSI)
$script:pages['si'] = $pgSI

$flSITop = New-Object Windows.Forms.FlowLayoutPanel
$flSITop.Dock = [Windows.Forms.DockStyle]::Top
$flSITop.AutoSize = $true
$flSITop.AutoSizeMode = [Windows.Forms.AutoSizeMode]::GrowAndShrink
$flSITop.WrapContents = $true
$flSITop.Padding = New-Object Windows.Forms.Padding(0, 0, 0, 6)
[void]$pgSI.Controls.Add($flSITop)

$bSiDl = New-FlatBtn '[DL] SI Canary' 115 32 $cTeal; $bSiDl.Add_Click({ Open-Url 'https://systeminformer.sourceforge.io/canary' }); [void]$flSITop.Controls.Add($bSiDl)
$bSiRec = New-FlatBtn 'Relative Start + Logon' 160 32 $cGreen; $bSiRec.Add_Click({ $script:rtbSI.Clear(); fSI-RecentStart }); [void]$flSITop.Controls.Add($bSiRec)
$bSiUns = New-FlatBtn 'Неподписанные процессы' 175 32 $cBlue; $bSiUns.Add_Click({ $script:rtbSI.Clear(); fSI-UnsignedProcs }); [void]$flSITop.Controls.Add($bSiUns)
$bSiDns = New-FlatBtn 'DNS-кэш (Dnscache)' 150 32 $cBlue; $bSiDns.Add_Click({ $script:rtbSI.Clear(); fSI-DnsCache }); [void]$flSITop.Controls.Add($bSiDns)
$bSiAds = New-FlatBtn 'SmartScreen ADS / TH*.tmp' 185 32 $cBtn; $bSiAds.Add_Click({ $script:rtbSI.Clear(); fSI-SmartAndHollow }); [void]$flSITop.Controls.Add($bSiAds)

$tblSI = New-Object Windows.Forms.TableLayoutPanel
$tblSI.Dock = [Windows.Forms.DockStyle]::Fill
$tblSI.ColumnCount = 1; $tblSI.RowCount = 2
[void]$tblSI.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Percent, 100)))
[void]$tblSI.RowStyles.Add((New-Object Windows.Forms.RowStyle([Windows.Forms.SizeType]::Percent, 58)))
[void]$tblSI.RowStyles.Add((New-Object Windows.Forms.RowStyle([Windows.Forms.SizeType]::Percent, 42)))
[void]$pgSI.Controls.Add($tblSI)
$tblSI.BringToFront()

$tblSITop = New-Object Windows.Forms.TableLayoutPanel
$tblSITop.Dock = [Windows.Forms.DockStyle]::Fill
$tblSITop.ColumnCount = 2; $tblSITop.RowCount = 1
[void]$tblSITop.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Absolute, 210)))
[void]$tblSITop.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Percent, 100)))
[void]$tblSITop.RowStyles.Add((New-Object Windows.Forms.RowStyle([Windows.Forms.SizeType]::Percent, 100)))
[void]$tblSI.Controls.Add($tblSITop, 0, 0)

$lbSI = New-Object Windows.Forms.ListBox
$lbSI.Dock = [Windows.Forms.DockStyle]::Fill
$lbSI.BackColor = $cCard; $lbSI.ForeColor = $cText; $lbSI.Font = $fText
$lbSI.BorderStyle = [Windows.Forms.BorderStyle]::None
$lbSI.IntegralHeight = $false
[void]$tblSITop.Controls.Add($lbSI, 0, 0)

$pnlSIDet = New-Object Windows.Forms.Panel
$pnlSIDet.Dock = [Windows.Forms.DockStyle]::Fill
$pnlSIDet.BackColor = $cCard
$pnlSIDet.Padding = New-Object Windows.Forms.Padding(10)
[void]$tblSITop.Controls.Add($pnlSIDet, 1, 0)

$script:flSIFilters = New-Object Windows.Forms.FlowLayoutPanel
$script:flSIFilters.Dock = [Windows.Forms.DockStyle]::Bottom
$script:flSIFilters.Height = 115
$script:flSIFilters.AutoScroll = $true
$script:flSIFilters.BackColor = $cSide
$script:flSIFilters.Padding = New-Object Windows.Forms.Padding(4)
[void]$pnlSIDet.Controls.Add($script:flSIFilters)

$script:txtSIDesc = New-Object Windows.Forms.TextBox
$script:txtSIDesc.Dock = [Windows.Forms.DockStyle]::Fill
$script:txtSIDesc.Multiline = $true; $script:txtSIDesc.ReadOnly = $true; $script:txtSIDesc.ScrollBars = [Windows.Forms.ScrollBars]::Vertical
$script:txtSIDesc.BackColor = $cCard; $script:txtSIDesc.ForeColor = $cText; $script:txtSIDesc.Font = $fText
$script:txtSIDesc.BorderStyle = [Windows.Forms.BorderStyle]::None
[void]$pnlSIDet.Controls.Add($script:txtSIDesc)
$script:txtSIDesc.BringToFront()

$script:rtbSI = New-Object Windows.Forms.RichTextBox
$script:rtbSI.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbSI.BackColor = $cTerm; $script:rtbSI.ForeColor = $cText; $script:rtbSI.Font = $fMono
$script:rtbSI.ReadOnly = $true; $script:rtbSI.BorderStyle = [Windows.Forms.BorderStyle]::None; $script:rtbSI.WordWrap = $false
[void]$tblSI.Controls.Add($script:rtbSI, 0, 1)

$script:siData = @(
    @{ Name='00. Базовая настройка SI'; Desc="ВСЕГДА используй System Informer Canary (кнопка '[DL] SI Canary' сверху).`r`n1) Запусти от имени администратора.`r`n2) Options -> General -> включи галочку 'Enable Kernel-Mode Driver' (без драйвера csrss и защищённые службы не откроются).`r`n3) Для дампа строк: двойной клик по процессу -> Memory -> Options -> Strings:`r`n   Minimum length: 5 | Галочки: Extended Unicode + Mapped -> OK.`r`n4) Чтобы видеть недавно перезапущенные службы: ПКМ по заголовкам столбцов -> Choose columns -> Relative start time."; Filters=@() },
    @{ Name='01. MsMpEng (Defender)'; Desc="Ядро Windows Defender. В памяти часто остаются команды, выполненные через CMD/PowerShell (например, чистка USN, остановка служб, удаление теневых копий). Всегда сверяй с контекстом — легитимные действия AV тоже попадают сюда."; Filters=@(
        @{L='Contains: " "'; V='" "'}, @{L='Contains: deletejournal'; V='fsutil usn deletejournal /d c:'}, @{L='Contains: createjournal'; V='fsutil usn createjournal'}, @{L='Contains: cmd.exe /C'; V='cmd.exe /C'}, @{L='Contains: sc stop'; V='sc stop'}, @{L='Contains: reg delete'; V='reg delete'}, @{L='Contains: vssadmin'; V='vssadmin delete shadows'}, @{L='Contains: java -jar'; V='java -jar'}, @{L='Contains: wmic'; V='wmic'}, @{L='Contains: assign letter'; V='assign letter'}
    )},
    @{ Name='02. csrss.exe (2 процесса)'; Desc="Критическая подсистема Windows. Требует прав админа и Kernel-Mode Driver.`r`nВ системе обычно ДВА csrss.exe:`r`n- Меньше Private Bytes -> лучше для поиска запущенных .exe.`r`n- Больше Private Bytes -> лучше для инжектнутых .dll и файлов с подменённым расширением.`r`nДля авторазбора: скопируй результаты Regex .exe в paths.txt и прогони через Spokwn PathsParser (вкладка Утилиты)."; Filters=@(
        @{L='Regex: пути .exe'; V='^[A-Z]:\\.+\.exe$'}, @{L='Regex: пути .dll'; V='^[A-Z]:\\.+\.dll$'}, @{L='Regex: любые пути/подмена'; V='^(?:\\\\|\\\?\\)?[A-Za-z]:\\.+$'}
    )},
    @{ Name='03. PcaSvc'; Desc="Служба совместимости программ (дополняет explorer.exe). Хранит пути запусков в формате HardDiskVolume (разные номера = разные диски/флешки) и расширенные трейсы."; Filters=@(
        @{L='Contains: HardDiskVolume'; V='HardDiskVolume'}, @{L='Contains: Trace,'; V='Trace,'}, @{L='Regex: Hollowing TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='04. DPS'; Desc="Diagnostic Policy Service. Хранит даты компиляции .exe (маркер !!), файлы с контрольной суммой !0! и изменённые/отсутствующие расширения. Если у одного имени файла две разные даты компиляции — была подмена."; Filters=@(
        @{L='Contains: !0!'; V='!0!'}, @{L='Contains: !!'; V='!!'}, @{L='Contains: harddiskvolume'; V='\device\harddiskvolume'}, @{L='Regex: не-.exe (!!)'; V='^!![A-Z]((?!Exe).)*$'}, @{L='Regex: подмена + дата'; V='^!!((?!\.exe).)*\d{4}(\/\d{2}){2}(:\d{2}){3}!([0-9a-f]{4,8}|0)!'}, @{L='Regex: TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='05. Schedule (Планировщик)'; Desc="Служба планировщика заданий (Task Scheduler Engine). В строках видны команды запуска задач и PowerShell-загрузчики (iwr / Invoke-Web), используемые для обходов."; Filters=@(
        @{L='Contains: <Command>'; V='<Command>'}, @{L='Contains: <Arguments>'; V='<Arguments>'}, @{L='Contains: iwr'; V='iwr'}, @{L='Contains: Invoke-Web'; V='Invoke-Web'}
    )},
    @{ Name='06. EventLog'; Desc="Служба журналов событий. В памяти могут оставаться команды PowerShell, fileless-обходы через .NET Reflection и полные пути файлов."; Filters=@(
        @{L='Contains: iwr'; V='iwr'}, @{L='Contains: Invoke-Web'; V='Invoke-Web'}, @{L='Contains: Command'; V='Command'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Regex: полные пути'; V='^([a-zA-Z]:\\.+)\\?$'}
    )},
    @{ Name='07. CDPUserSvc'; Desc="Служба активности пользователя (связана с ActivitiesCache.db). Показывает запуски, displayText, activationUri и маскировку под .com."; Filters=@(
        @{L='Contains: " "'; V='" "'}, @{L='Contains: displayText'; V='displayText'}, @{L='Contains: activationUri'; V='"activationUri"'}, @{L='Contains: x_exe_path'; V='x_exe_path'}, @{L='Regex: displaytext не Exe'; V='^{"displaytext"(?![Exe]).*}$'}, @{L='Regex: TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='08. ClipboardSvc (cbdhsvc)'; Desc="Служба журнала буфера обмена Win+V (в svchost с именем cbdhsvc_xxxxx). Строки остаются в памяти даже после кнопки 'Очистить' до перезапуска службы."; Filters=@(
        @{L='Contains: " "'; V='" "'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Contains: iwr'; V='iwr'}, @{L='Contains: Invoke-Web'; V='Invoke-Web'}
    )},
    @{ Name='09. TextInputHost.exe'; Desc="Процесс панели ввода и окна Win+V. В памяти могут оставаться скопированные команды, ссылки и следы fileless-запусков."; Filters=@(
        @{L='Contains: " "'; V='" "'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Contains: iwr'; V='iwr'}, @{L='Regex: полные пути'; V='^([a-zA-Z]:\\.+)\\?$'}
    )},
    @{ Name='10. Memory Compression'; Desc="Системный процесс сжатия неактивных страниц ОЗУ. Иногда сохраняет следы команд инжекта и .NET-рефлексии."; Filters=@(
        @{L='Contains: " "'; V='" "'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}
    )},
    @{ Name='11. DiagTrack'; Desc="Служба диагностики. Логирует пути исполняемых файлов с момента старта ПК в формате \device\harddiskvolume. Полезна для поиска файлов с подменённым расширением."; Filters=@(
        @{L='Contains: harddiskvolume'; V='\device\harddiskvolume'}, @{L='Contains: iwr'; V='iwr'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Regex: не .exe/.dll'; V='^\\device\\harddiskvolume((?![Exe|dll]).)*$'}
    )},
    @{ Name='12. Registry'; Desc="Процесс ядра для хранения ульев реестра в памяти. Показывает открытые пути file:///, следы MuiCache (sign.media), команды PS и TH*.tmp."; Filters=@(
        @{L='Contains: file:///'; V='file:///'}, @{L='Contains: sign.media'; V='sign.media'}, @{L='Contains: iwr'; V='iwr'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Regex: TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='13. SearchIndexer.exe'; Desc="Служба индексации. Содержит пути к проиндексированным файлам, логи транзакций удаления/переименования (Transaction) и пути к DLL. Помни: индексация сама по себе не доказывает запуск."; Filters=@(
        @{L='Contains: file:///'; V='file:///'}, @{L='Contains: Transaction'; V='Transaction'}, @{L='Contains: Reflection'; V='[System.Reflection.Assembly]'}, @{L='Regex: пути .dll'; V='^[A-Z]:\\.*\.dll$'}, @{L='Regex: все пути'; V='^([a-zA-Z]:\\.*)$'}, @{L='Regex: TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='14. explorer.exe'; Desc="Оболочка Windows — самый большой источник путей. Смотри pcaclient (запуски), Visited: (архивы), file:/// и внешние диски (не C:)."; Filters=@(
        @{L='Contains: pcaclient'; V='pcaclient'}, @{L='Contains: Visited:'; V='Visited:'}, @{L='Contains: file:///'; V='file:///'}, @{L='Contains: displayText'; V='displayText'}, @{L='Regex: диски не C:'; V='^(?!C:)[A-Z]:\\.+'}, @{L='Regex: TH*.tmp'; V='^TH[a-zA-Z0-9]{4}\.tmp$'}
    )},
    @{ Name='15. BFE / mpssvc / Radeon'; Desc="BFE (Base Filtering Engine), mpssvc (Defender Firewall) и RadeonSoftware (только AMD). Показывают приложения, которые запрашивали сетевой доступ через брандмауэр."; Filters=@(
        @{L='Regex: TCP/UDP Query'; V='^TCP|UDP Query user'}
    )},
    @{ Name='16. Dnscache'; Desc="Кэш DNS-запросов (какие сайты открывались с ПК, например домены читов). Можно также нажать кнопку 'DNS-кэш (Dnscache)' сверху для мгновенного вывода без дампа."; Filters=@(
        @{L='Contains: .gg'; V='.gg'}, @{L='Contains: .xyz'; V='.xyz'}, @{L='Contains: .in'; V='.in'}, @{L='Contains: .cc'; V='.cc'}
    )},
    @{ Name='17. Appinfo / sihost / smartscreen'; Desc="- Appinfo: программы, запущенные от админа (подменённые расширения не показывает). Фильтр: C:\ и .exe.`r`n- sihost: генерация уведомлений SmartScreen (фильтр n: и .exe).`r`n- smartscreen: срабатывания на подозрительные файлы (Warn / ADS SmartScreen=anaheim). Фильтры: scenarios, appcontrol."; Filters=@(
        @{L='Appinfo: C:\'; V='C:\'}, @{L='sihost: n:'; V='n:'}, @{L='smartscreen: scenarios'; V='scenarios'}, @{L='smartscreen: appcontrol'; V='appcontrol'}
    )},
    @{ Name='18. taskhostw (CacheTask)'; Desc="Хранит просмотренные не-.exe/.dll файлы. Важно дампить именно тот процесс taskhostw.exe, у которого в описании/командной строке указан CacheTask."; Filters=@(
        @{L='Contains: @file'; V='@file'}, @{L='Contains: Visited:'; V='Visited:'}
    )},
    @{ Name='19. NTFS Reparse / Live Dump / Unloaded DLL'; Desc="Дополнительные инструменты внутри System Informer:`r`n1) NTFS Reparse Points / Object Identifiers: Tools -> System -> NTFS Reparse Points (или Object Identifiers). Видно существовавшие/скачанные файлы. Ограничение: китайские иероглифы могут не отображаться.`r`n2) Kernel Live Dump: Tools -> Create live dump -> галочки 1, 4, 5 -> разбирать через Spokwn KernelDumpAnalyzer или MarsPixel.`r`n3) Logon Time: вкладка Users -> текущий юзер -> Properties (точнее Диспетчера задач).`r`n4) Inspect executable file: Tools -> Inspect executable file (как DiE — строки и импорты без запуска).`r`n5) Unloaded DLLs: ПКМ по процессу игры -> Miscellaneous -> Unloaded modules (выгруженные после инжекта DLL)."; Filters=@() }
)
foreach ($sd in $script:siData) { [void]$lbSI.Items.Add($sd.Name) }
$lbSI.Add_SelectedIndexChanged({
    $idx = $lbSI.SelectedIndex
    if ($idx -lt 0) { return }
    $item = $script:siData[$idx]
    $script:txtSIDesc.Text = $item.Desc
    $script:flSIFilters.Controls.Clear()
    if ($item.Filters.Count -eq 0) {
        $l = New-Object Windows.Forms.Label; $l.Text = 'Для этого раздела фильтры не требуются (используй инструкцию выше).'; $l.ForeColor = $cMuted; $l.Font = $fText; $l.AutoSize = $true; $l.Margin = New-Object Windows.Forms.Padding(4)
        [void]$script:flSIFilters.Controls.Add($l)
    } else {
        $lh = New-Object Windows.Forms.Label; $lh.Text = 'Нажми для копирования фильтра в буфер:'; $lh.ForeColor = [Drawing.Color]::FromArgb(86,204,242); $lh.Font = $fBtn; $lh.AutoSize = $true; $lh.Margin = New-Object Windows.Forms.Padding(4, 3, 12, 3)
        [void]$script:flSIFilters.Controls.Add($lh)
        foreach ($fl in $item.Filters) {
            $fb = New-FlatBtn $fl.L 175 26 $cBtn
            $fb.Font = New-Object Drawing.Font('Segoe UI', 8.2, [Drawing.FontStyle]::Bold)
            $fb.Tag = $fl.V
            $fb.Add_Click({
                [Windows.Forms.Clipboard]::SetText([string]$this.Tag)
                wLog ("[БУФЕР] Скопирован фильтр: " + $this.Tag) 'Green' $script:rtbSI
            })
            [void]$script:flSIFilters.Controls.Add($fb)
        }
    }
})
$lbSI.SelectedIndex = 0

# ==================== [3] ФАЙЛЫ / USN / DiE ====================
$pgUsn = New-Object Windows.Forms.Panel
$pgUsn.Dock = [Windows.Forms.DockStyle]::Fill
$pgUsn.Padding = New-Object Windows.Forms.Padding(10)
$pgUsn.Visible = $false
[void]$pnlBody.Controls.Add($pgUsn)
$script:pages['usn'] = $pgUsn

$flUsnTop = New-Object Windows.Forms.FlowLayoutPanel
$flUsnTop.Dock = [Windows.Forms.DockStyle]::Top
$flUsnTop.AutoSize = $true
$flUsnTop.AutoSizeMode = [Windows.Forms.AutoSizeMode]::GrowAndShrink
$flUsnTop.WrapContents = $true
$flUsnTop.Padding = New-Object Windows.Forms.Padding(0, 0, 0, 6)
[void]$pgUsn.Controls.Add($flUsnTop)

$bAna = New-FlatBtn 'Анализ файла (Энтропия / Mini-DiE)' 235 34 $cGreen; $bAna.Add_Click({ fAnalyzeFile }); [void]$flUsnTop.Controls.Add($bAna)
$bUsn = New-FlatBtn 'Проверить USN / FAT32 / VSS' 205 34 $cBlue; $bUsn.Add_Click({ fCheckUsn }); [void]$flUsnTop.Controls.Add($bUsn)
$bUGd = New-FlatBtn 'Шпаргалка USN / Энтропия' 185 34 $cBtn; $bUGd.Add_Click({ fUsnGuide }); [void]$flUsnTop.Controls.Add($bUGd)
$bCpM1 = New-FlatBtn 'Копир: MFTECmd ($J)' 150 34 $cBtn; $bCpM1.Add_Click({ [Windows.Forms.Clipboard]::SetText('MFTECmd.exe -f "C:\$Extend\$UsnJrnl:$J" --csv .'); wLog '[БУФЕР] MFTECmd.exe -f "C:\$Extend\$UsnJrnl:$J" --csv .' 'Green' $script:rtbUsn }); [void]$flUsnTop.Controls.Add($bCpM1)
$bCpM2 = New-FlatBtn 'Копир: MFTECmd (--vss)' 165 34 $cBtn; $bCpM2.Add_Click({ [Windows.Forms.Clipboard]::SetText('MFTECmd.exe -f "C:\$Extend\$UsnJrnl:$J" --vss --csv .'); wLog '[БУФЕР] MFTECmd.exe -f "C:\$Extend\$UsnJrnl:$J" --vss --csv .' 'Green' $script:rtbUsn }); [void]$flUsnTop.Controls.Add($bCpM2)
$bCpTl = New-FlatBtn 'Копир: фильтр удал. папок' 180 34 $cBtn; $bCpTl.Add_Click({ $s = '[File Attributes] = ''Directory'' AND [Update Reasons] = ''FileDelete|Close'''; [Windows.Forms.Clipboard]::SetText($s); wLog "[БУФЕР] $s" 'Green' $script:rtbUsn }); [void]$flUsnTop.Controls.Add($bCpTl)

$script:rtbUsn = New-Object Windows.Forms.RichTextBox
$script:rtbUsn.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbUsn.BackColor = $cTerm; $script:rtbUsn.ForeColor = $cText; $script:rtbUsn.Font = $fMono
$script:rtbUsn.ReadOnly = $true; $script:rtbUsn.BorderStyle = [Windows.Forms.BorderStyle]::None; $script:rtbUsn.WordWrap = $false
[void]$pgUsn.Controls.Add($script:rtbUsn)
$script:rtbUsn.BringToFront()
fUsnGuide

# ==================== [4] МЫШИ И МАКРОСЫ ====================
$pgMouse = New-Object Windows.Forms.Panel
$pgMouse.Dock = [Windows.Forms.DockStyle]::Fill
$pgMouse.Padding = New-Object Windows.Forms.Padding(10)
$pgMouse.Visible = $false
[void]$pnlBody.Controls.Add($pgMouse)
$script:pages['mouse'] = $pgMouse

$flMTop = New-Object Windows.Forms.FlowLayoutPanel
$flMTop.Dock = [Windows.Forms.DockStyle]::Top
$flMTop.AutoSize = $true
$flMTop.AutoSizeMode = [Windows.Forms.AutoSizeMode]::GrowAndShrink
$flMTop.WrapContents = $true
$flMTop.Padding = New-Object Windows.Forms.Padding(0, 0, 0, 4)
[void]$pgMouse.Controls.Add($flMTop)

$btnScanM = New-FlatBtn 'Сканировать ПО 17 брендов мышей' 250 34 $cGreen
$btnScanM.Add_Click({ $script:rtbMouse.Clear(); fMouse $script:rtbMouse })
[void]$flMTop.Controls.Add($btnScanM)

$btnAct = New-FlatBtn 'Папка ActivitiesCache.db (WxTCmd)' 245 34 $cTeal
$btnAct.Add_Click({
    $cdp = "$env:LOCALAPPDATA\ConnectedDevicesPlatform"
    if ([IO.Directory]::Exists($cdp)) { Start-Process explorer.exe -ArgumentList "`"$cdp`"" }
    else { [Windows.Forms.MessageBox]::Show("Папка ConnectedDevicesPlatform не найдена", "FEELZ SS HUB") }
})
[void]$flMTop.Controls.Add($btnAct)

$script:pnlMouseBtns = New-Object Windows.Forms.FlowLayoutPanel
$script:pnlMouseBtns.Dock = [Windows.Forms.DockStyle]::Top
$script:pnlMouseBtns.Height = 40
$script:pnlMouseBtns.AutoScroll = $true
$script:pnlMouseBtns.BackColor = $cBg
[void]$pgMouse.Controls.Add($script:pnlMouseBtns)

$script:rtbMouse = New-Object Windows.Forms.RichTextBox
$script:rtbMouse.Dock = [Windows.Forms.DockStyle]::Fill
$script:rtbMouse.BackColor = $cTerm; $script:rtbMouse.ForeColor = $cText; $script:rtbMouse.Font = $fMono
$script:rtbMouse.ReadOnly = $true; $script:rtbMouse.BorderStyle = [Windows.Forms.BorderStyle]::None; $script:rtbMouse.WordWrap = $false
[void]$pgMouse.Controls.Add($script:rtbMouse)
$script:rtbMouse.BringToFront()

# ==================== ХЕЛПЕР АДАПТИВНЫХ КАРТОЧЕК ====================
function Add-ToolPage([string]$key, $sections) {
    $pg = New-Object Windows.Forms.FlowLayoutPanel
    $pg.Dock = [Windows.Forms.DockStyle]::Fill
    $pg.FlowDirection = [Windows.Forms.FlowDirection]::TopDown
    $pg.WrapContents = $false
    $pg.AutoScroll = $true
    $pg.Padding = New-Object Windows.Forms.Padding(10)
    $pg.Visible = $false
    $pg.Add_SizeChanged({ Resize-ToolPage $this })
    [void]$pnlBody.Controls.Add($pg)
    $script:pages[$key] = $pg
    $script:toolPages += $pg
    foreach ($sec in $sections) {
        $hl = New-Object Windows.Forms.Label
        $hl.Text = $sec.Header
        $hl.Font = $fSec
        $hl.ForeColor = [Drawing.Color]::FromArgb(86, 204, 242)
        $hl.Size = New-Object Drawing.Size(600, 24)
        $hl.Margin = New-Object Windows.Forms.Padding(2, 10, 0, 4)
        [void]$pg.Controls.Add($hl)
        foreach ($it in $sec.Items) {
            $card = New-Object Windows.Forms.Panel
            $card.Size = New-Object Drawing.Size(600, 46)
            $card.BackColor = $cCard
            $card.Padding = New-Object Windows.Forms.Padding(6)
            $card.Margin = New-Object Windows.Forms.Padding(2, 2, 2, 4)
            $col = if ($it.Col) { $it.Col } elseif ($it.Type -eq 'dl') { $cTeal } else { $cBlue }
            $btnTxt = if ($it.Type -eq 'dl') { "[DL] $($it.Name)" } else { "[PS] $($it.Name)" }
            $b = New-FlatBtn $btnTxt 215 34 $col
            $b.Dock = [Windows.Forms.DockStyle]::Left
            $b.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
            $b.Padding = New-Object Windows.Forms.Padding(6, 0, 0, 0)
            $b.Tag = $it
            if ($it.Type -eq 'dl') { $b.Add_Click({ Open-Url $this.Tag.Url }) }
            else { $b.Add_Click({ Run-RemotePs1 $this.Tag.Name $this.Tag.Url }) }
            [void]$card.Controls.Add($b)
            $dl = New-Object Windows.Forms.Label
            $dl.Text = $it.Desc
            $dl.Font = $fText
            $dl.ForeColor = $cText
            $dl.Dock = [Windows.Forms.DockStyle]::Fill
            $dl.Padding = New-Object Windows.Forms.Padding(10, 0, 4, 0)
            $dl.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
            [void]$card.Controls.Add($dl)
            $dl.BringToFront()
            [void]$pg.Controls.Add($card)
        }
    }
}

# ==================== [5] СКРИПТЫ (PS1) ====================
Add-ToolPage 'ps' @(
    @{ Header='[ПАПКА] MINECRAFT, МОДЫ, JVM, АЛЬТЫ И DOOMSDAY'; Items=@(
        @{ Type='ps'; Name='MeowModAnalyzer';      Url='https://raw.githubusercontent.com/MeowTonynoh/MeowModAnalyzer/main/MeowModAnalyzer.ps1'; Desc='Анализатор модов: проверяет .jar на подмену, хеши Modrinth, скрытые флаги и подозрительные классы.' },
        @{ Type='ps'; Name='HabibiModAnalyzer';    Url='https://raw.githubusercontent.com/HadronCollision/PowershellScripts/refs/heads/main/HabibiModAnalyzer.ps1'; Desc='Второй популярный анализатор модов — удобно для перепроверки редких модов.' },
        @{ Type='ps'; Name='JAR Parser';           Url='https://raw.githubusercontent.com/NoDiff-del/JARParser/refs/heads/main/JARParser.ps1'; Desc='Разбирает .jar файлы, достаёт внутренние классы, манифест и подозрительные совпадения.' },
        @{ Type='ps'; Name='JVM Inspector';        Url='https://raw.githubusercontent.com/MeowTonynoh/Tonynoh-PS1/main/JVM-Inspector.ps1'; Desc='Инспектор Java Virtual Machine: аргументы запуска, флаги, пути и параметры живой JVM.' },
        @{ Type='ps'; Name='Alt Detector (п.2.4)'; Url='https://raw.githubusercontent.com/Enr1c0o/Powershell-Scripts/refs/heads/main/Alt-Detector.ps1'; Desc='Ищет твинки/альт-аккаунты по файлам лаунчеров и логам (обход бана/мута по п. 2.4 Feelz.GG).' },
        @{ Type='ps'; Name='DoomsDay (Improved)';  Url='https://raw.githubusercontent.com/zedoonvm1/powershell-scripts/refs/heads/main/DoomsDayDetector.ps1'; Desc='Улучшенный детектор Doomsday Client (Zedoon/ZEMI) — проверяй первым среди DD-скриптов.' },
        @{ Type='ps'; Name='DoomsDay (Lily)';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1'; Desc='Альтернативный поиск следов Doomsday Client от Lily.' },
        @{ Type='ps'; Name='DoomsDay (l4rpsucks)'; Url='https://raw.githubusercontent.com/l4rpsucks/Scripts/refs/heads/main/dd-finder.ps1'; Desc='Классический скрипт поиска следов Doomsday Client.' }
    )},
    @{ Header='[ПАПКА] BAM, PREFETCH И ТОМА ДИСКОВ'; Items=@(
        @{ Type='ps'; Name='RedLotus BAM';         Url='https://raw.githubusercontent.com/PureIntent/ScreenShare/main/RedLotusBam.ps1'; Desc='Продвинутый парсер BAM: все запущенные .exe с временем, статусом удаления и подписью.' },
        @{ Type='ps'; Name='Spokwn BAM';           Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/bamparser.ps1'; Desc='Быстрый парсер BAM от Spokwn в отдельной таблице.' },
        @{ Type='ps'; Name='BAM Deleted Keys';     Url='https://raw.githubusercontent.com/Florinyoq/Screenshare/refs/heads/main/bam.ps1'; Desc='Проверяет следы удаления/подчистки ключей в ветке BAM.' },
        @{ Type='ps'; Name='Prefetch Integrity';   Url='https://raw.githubusercontent.com/bacanoicua/Screenshare/main/RedLotusPrefetchIntegrityAnalyzer.ps1'; Desc='Целостность Prefetch: подмены, ReadOnly, выключенный SysMain и ручные чистки.' },
        @{ Type='ps'; Name='HardDisk Conv (Lily)'; Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1'; Desc='Переводит \Device\HarddiskVolume3 из BAM/дампов в буквы дисков (C:, D:, флешки).' },
        @{ Type='ps'; Name='HardDisk Conv (RL)';   Url='https://raw.githubusercontent.com/bacanoicua/Screenshare/main/RedLotusHardDiskVolumeConverter.ps1'; Desc='Аналог конвертера HarddiskVolume от RedLotus.' }
    )},
    @{ Header='[ПАПКА] СИСТЕМА, ПЛАНИРОВЩИК, ПОДПИСИ И КОМБАЙНЫ'; Items=@(
        @{ Type='ps'; Name='Common Directories';   Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1'; Desc='Проверяет типовые папки Windows, где игроки обычно прячут читы, инжекторы и конфиги.' },
        @{ Type='ps'; Name='Streams (ADS)';        Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/Streams.ps1'; Desc='Ищет альтернативные потоки NTFS (Zone.Identifier и скрытые ADS).' },
        @{ Type='ps'; Name='Signatures';           Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/signatures.ps1'; Desc='Массовая проверка цифровых подписей исполняемых файлов.' },
        @{ Type='ps'; Name='Signed Sched. Tasks';  Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks'; Desc='Задания планировщика Windows с проверкой цифровой подписи (SigCheck).' },
        @{ Type='ps'; Name='Suspicious Scheduler'; Url='https://raw.githubusercontent.com/nolww/project-mohr/refs/heads/main/SuspiciousScheduler.ps1'; Desc='Поиск подозрительных задач автозапуска читов или скриптов чистки.' },
        @{ Type='ps'; Name='Services (Lily)';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Services.ps1'; Desc='Проверка состояния критичных для SS служб Windows.' },
        @{ Type='ps'; Name='All-in-One (Enr1c0o)'; Url='https://raw.githubusercontent.com/Enr1c0o/Powershell-Scripts/refs/heads/main/All-in-one.ps1'; Desc='Комплексный скрипт — прогоняет сразу набор проверок артефактов Windows и Minecraft.' },
        @{ Type='ps'; Name='Mini SS (l4rpsucks)';  Url='https://raw.githubusercontent.com/l4rpsucks/Scripts/refs/heads/main/miniss.ps1'; Desc='Короткая быстрая проверка основных следов.' },
        @{ Type='ps'; Name='Spokwn Collect All';   Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Spokwn-Collect.ps1'; Col=$cTeal; Desc='Скачивает весь набор SS-инструментов Spokwn в одну папку.' },
        @{ Type='ps'; Name='Collector + AV Excl.'; Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Collector.ps1'; Col=$cOrange; Desc='Скачивает пакет SS-инструментов и добавляет папку в исключения антивируса.' },
        @{ Type='ps'; Name='Service Enabler';      Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Service-Enabler.ps1'; Col=$cOrange; Desc='[Осторожно] Включает отключённые службы (используй только ПОСЛЕ фиксации!).' },
        @{ Type='ps'; Name='Remove Tampering';     Url='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/IHateScreensharing.ps1'; Col=$cOrange; Desc='[Осторожно] Снимает блокировки/твики, мешающие проверке (DisallowRun и т.п.).' },
        @{ Type='ps'; Name='AnyDesk Reset';        Url='https://raw.githubusercontent.com/spokwn/powershells/refs/heads/main/anydesk.ps1'; Col=$cOrange; Desc='[Осторожно] Сброс ID/настроек AnyDesk — может разорвать текущую сессию!' }
    )}
)

# ==================== [6] УТИЛИТЫ (СКАЧАТЬ / ВЕБ) ====================
Add-ToolPage 'dl' @(
    @{ Header='[ПАПКА] SYSTEM INFORMER, ПОИСК И ПУТИ'; Items=@(
        @{ Type='dl'; Name='System Informer Canary'; Url='https://systeminformer.sourceforge.io/canary'; Desc='Обязательно Canary-сборка с Kernel-Mode Driver для дампов csrss, служб и Unloaded DLL.' },
        @{ Type='dl'; Name='Everything (voidtools)'; Url='https://www.voidtools.com/downloads/'; Desc='Мгновенный поиск по MFT: дата изменения, размер, regex, поиск скрытых MZ-заголовков.' },
        @{ Type='dl'; Name='PathsParser (Spokwn)';   Url='https://github.com/spokwn/PathsParser'; Desc='Авторазбор paths.txt после дампа csrss.exe (находит неподписанные и удалённые пути).' },
        @{ Type='dl'; Name='MSC Browser Scanner';    Url='https://github.com/ricniclac2/msc-browser-scanner/releases/tag/Beta'; Desc='Быстро сканирует загрузки браузеров на чит-jar и подозрительные .exe.' },
        @{ Type='dl'; Name='Screenshare Collector';  Url='https://github.com/txvch/Screenshare-Collector'; Desc='Сборщик популярных SS-программ в одном месте.' }
    )},
    @{ Header='[ПАПКА] СТАТИЧЕСКИЙ АНАЛИЗ, ДЕКОМПИЛЯТОРЫ И ПЕСОЧНИЦЫ'; Items=@(
        @{ Type='dl'; Name='Detect It Easy (DiE)';   Url='https://github.com/horsicq/DIE-engine/releases/download/3.09/die_win64_portable_3.09_x64.zip'; Desc='Статический анализ .exe/.dll без запуска: пакеры (Themida/VMProtect), энтропия, импорты, строки.' },
        @{ Type='dl'; Name='Recaf (Java Decomp.)';   Url='https://github.com/Col-E/Recaf'; Desc='Редактор/декомпилятор Java-байткода для разбора подозрительных .jar и .class модов.' },
        @{ Type='dl'; Name='HxD (Hex Editor)';       Url='https://mh-nexus.de/en/hxd/'; Desc='Hex-редактор для просмотра сырых байтов файлов, дисков и сигнатур (MZ/PK).' },
        @{ Type='dl'; Name='BinText (Strings)';      Url='https://www.majorgeeks.com/files/details/bintext.html'; Desc='Извлекает читаемые ASCII/Unicode строки, URL, пути и команды из подозрительных файлов.' },
        @{ Type='dl'; Name='Tria.ge (Песочница)';    Url='https://tria.ge/'; Desc='Безопасная онлайн-песочница: проверяй подозрительные файлы там, НЕ запускай их на ПК игрока!' },
        @{ Type='dl'; Name='ANY.RUN (Песочница)';    Url='https://any.run/'; Desc='Интерактивная браузерная ВМ для динамического анализа файлов (нужна корпоративная почта).' },
        @{ Type='dl'; Name='MeowResolver';           Url='https://github.com/MeowTonynoh/MeowResolver'; Desc='Разбор/деобфускация и анализ подозрительных модов.' },
        @{ Type='dl'; Name='MeowImportsChecker';     Url='https://github.com/MeowTonynoh/MeowImportsChecker'; Desc='Проверяет таблицу импортов DLL/EXE — палит инжекторы (VirtualAllocEx, JNI и т.д.).' },
        @{ Type='dl'; Name='MeowClientFucker';       Url='https://github.com/MeowTonynoh/MeowClientFucker'; Desc='Утилита для анализа и детекта чит-клиентов.' }
    )},
    @{ Header='[ПАПКА] USN JOURNAL, TIMELINE, РЕЕСТР И ЗАДАЧИ'; Items=@(
        @{ Type='dl'; Name='MFTECmd (EZ Tools)';     Url='https://download.ericzimmermanstools.com/MFTECmd.zip'; Desc='Лучший парсер $UsnJrnl:$J и $MFT в CSV (поддерживает --vss, палит Timestomping и Hex-правки).' },
        @{ Type='dl'; Name='Echo Journal Viewer';    Url='https://dl.echo.ac/tool/journal'; Desc='Простой графический просмотрщик USN Journal в один клик — удобен для быстрого старта.' },
        @{ Type='dl'; Name='JournalTrace';           Url='https://github.com/ponei/JournalTrace/releases/download/1.0/JournalTrace.exe'; Desc='Продвинутый GUI-парсер USN Journal с причинами событий (Data Grid, Show file info).' },
        @{ Type='dl'; Name='WxTCmd (Activities)';    Url='https://download.ericzimmermanstools.com/net9/WxTCmd.zip'; Desc='Парсит ActivitiesCache.db в CSV (запуски и копирования файлов в UTC).' },
        @{ Type='dl'; Name='Timeline Explorer';      Url='https://download.ericzimmermanstools.com/net9/TimelineExplorer.zip'; Desc='Просмотрщик CSV-таблиц от MFTECmd, WxTCmd, PECmd с быстрыми фильтрами.' },
        @{ Type='dl'; Name='Vigils Task Parser';     Url='https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe'; Desc='Отдельный .exe парсер заданий Планировщика Windows.' },
        @{ Type='dl'; Name='Registry Scanner';       Url='https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe'; Desc='Отдельный .exe сканер веток реестра на следы читов и запусков.' }
    )},
    @{ Header='[ПАПКА] ПАМЯТЬ (RAM), ДАМПЫ, DMA И СЕТЬ'; Items=@(
        @{ Type='dl'; Name='Magnet DumpIt';          Url='https://www.magnetforensics.com/resources/magnet-dumpit-for-windows/'; Desc='Сверхбыстрое снятие полного дампа ОЗУ Windows (x86/x64/ARM64).' },
        @{ Type='dl'; Name='Magnet RAM Capture';     Url='https://www.magnetforensics.com/resources/magnet-ram-capture/'; Desc='Лёгкая утилита от Magnet Forensics для захвата физической памяти (RAM).' },
        @{ Type='dl'; Name='MarsPixel Dump Analyzer';Url='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/tag/Dev'; Desc='Автоанализ дампов ядра/ОЗУ: fileless-лоадеры, LOLBins, обфускация PS, Java-инжекты.' },
        @{ Type='dl'; Name='StormSS Fuser Finder';   Url='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip'; Desc='Поиск аппаратных DMA / FPGA fuser-устройств.' },
        @{ Type='dl'; Name='TCPView (Sysinternals)'; Url='https://download.sysinternals.com/files/TCPView.zip'; Desc='Все активные сетевые соединения по процессам в реальном времени (против прокси-читов).' }
    )}
)

$form.Add_Shown({
    Switch-Page 'main'
    foreach ($tp in $script:toolPages) { Resize-ToolPage $tp }
})

wLog "FEELZ.GG SS HUB (made by mevvryk) готов к работе." 'Cyan'
wLog "Нажми 'ПОЛНЫЙ ЧЕК' для комплексной проверки или выбери нужный раздел в меню слева." 'Gray'

[void]$form.ShowDialog()
