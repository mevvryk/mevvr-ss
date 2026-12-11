& {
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
function f1 {
    if (-not ('HScan3' -as [type])) {
        Add-Type 'using System;using System.Collections.Generic;using System.Diagnostics;using System.IO;using System.Runtime.InteropServices;using System.Text;using System.Threading.Tasks;public static class HScan3{delegate bool EnumWinProc(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(EnumWinProc fn,IntPtr l);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetClassName(IntPtr h,StringBuilder s,int c);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetWindowText(IntPtr h,StringBuilder s,int c);[DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out int pid);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);[DllImport("ntdll.dll")]static extern int NtQuerySystemInformation(int c,IntPtr b,int l,out int r);[DllImport("kernel32.dll")]static extern IntPtr OpenProcess(uint a,bool i,int p);[DllImport("kernel32.dll")]static extern IntPtr GetCurrentProcess();[DllImport("kernel32.dll")]static extern bool DuplicateHandle(IntPtr s,IntPtr h,IntPtr t,out IntPtr o,uint a,bool i,uint f);[DllImport("kernel32.dll")]static extern uint GetFileType(IntPtr h);[DllImport("kernel32.dll",CharSet=CharSet.Unicode)]static extern uint GetFinalPathNameByHandleW(IntPtr h,StringBuilder s,uint c,uint f);[DllImport("kernel32.dll")]static extern bool CloseHandle(IntPtr h);public static Dictionary<int,string> McWins(){var d=new Dictionary<int,string>();var cs=new StringBuilder(128);var ts=new StringBuilder(256);EnumWindows(delegate(IntPtr h,IntPtr l){cs.Clear();if(GetClassName(h,cs,cs.Capacity)>0){string cl=cs.ToString();if(cl=="GLFW30"||cl=="LWJGL"||cl=="SunAwtFrame"){ts.Clear();GetWindowText(h,ts,ts.Capacity);string ti=ts.ToString();if(cl=="SunAwtFrame"&&ti.IndexOf("Minecraft",StringComparison.OrdinalIgnoreCase)<0)return true;int pid;GetWindowThreadProcessId(h,out pid);if(pid>0){bool vis=IsWindowVisible(h);string info=(vis?"":"[ТРЕЙ/СКРЫТО] ")+cl+(ti.Length>0?": "+ti:"");if(!d.ContainsKey(pid)||(ti.Length>0&&(vis||!d[pid].Contains(": "))))d[pid]=info;}}}return true;},IntPtr.Zero);return d;}static string PathOf(IntPtr d){try{if(GetFileType(d)==1){var sb=new StringBuilder(1024);uint l=GetFinalPathNameByHandleW(d,sb,(uint)sb.Capacity,0);if(l>0&&l<sb.Capacity){string p=sb.ToString();if(p.StartsWith("\\\\?\\UNC\\"))return "\\\\"+p.Substring(8);if(p.StartsWith("\\\\?\\"))return p.Substring(4);return p;}}}finally{CloseHandle(d);}return null;}public static string[] Files(int pid){IntPtr hp=OpenProcess(0x40,false,pid);if(hp==IntPtr.Zero)return null;var res=new HashSet<string>(StringComparer.OrdinalIgnoreCase);IntPtr buf=IntPtr.Zero;try{using(var fs=new FileStream(typeof(object).Assembly.Location,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete)){IntPtr mh=fs.SafeFileHandle.DangerousGetHandle();int mp=Process.GetCurrentProcess().Id,sz=0x200000,rl=0,st=0,ps=IntPtr.Size,es=ps*3+16,ft=-1;for(int k=0;k<12;k++){buf=Marshal.AllocHGlobal(sz);st=NtQuerySystemInformation(64,buf,sz,out rl);if(st!=unchecked((int)0xC0000004))break;Marshal.FreeHGlobal(buf);buf=IntPtr.Zero;sz=Math.Max(sz*2,rl+0x100000);}if(st!=0||buf==IntPtr.Zero)return new string[0];long n=Marshal.ReadIntPtr(buf).ToInt64(),b0=buf.ToInt64()+ps*2;for(long i=0;i<n;i++){IntPtr c=new IntPtr(b0+i*es);if(Marshal.ReadIntPtr(c,ps).ToInt64()==mp&&Marshal.ReadIntPtr(c,ps*2)==mh){ft=(ushort)Marshal.ReadInt16(c,ps*3+6);break;}}if(ft<0)return new string[0];IntPtr cp=GetCurrentProcess();for(long i=0;i<n;i++){IntPtr c=new IntPtr(b0+i*es);if(Marshal.ReadIntPtr(c,ps).ToInt64()!=pid||(ushort)Marshal.ReadInt16(c,ps*3+6)!=ft)continue;uint ac=(uint)Marshal.ReadInt32(c,ps*3);IntPtr d;if(!DuplicateHandle(hp,Marshal.ReadIntPtr(c,ps*2),cp,out d,0,false,2))continue;string p=null;if(ac==0x12019f||ac==0x1a019f||ac==0x120189){IntPtr dc=d;var t=Task.Run(()=>PathOf(dc));if(t.Wait(25))p=t.Result;}else{p=PathOf(d);}if(p!=null)res.Add(p);}}}finally{if(buf!=IntPtr.Zero)Marshal.FreeHGlobal(buf);CloseHandle(hp);}var a=new string[res.Count];res.CopyTo(a);return a;}}'
    }
    Add-Type -AssemblyName System.IO.Compression -EA 0
    Add-Type -AssemblyName System.IO.Compression.FileSystem -EA 0
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $mcWins = [HScan3]::McWins()
    $w = @{}; try { gcim Win32_Process -EA Stop | % { $w[[int]$_.ProcessId] = $_.CommandLine } } catch {}
    $wd = [regex]::Escape($env:WINDIR)
    Write-Host "`n=== [1] MINECRAFT (ВСЕ КЛИЕНТЫ), JVM, MODRINTH SHA-1 И DLL ===" -F Cyan
    foreach ($ev in @('JAVA_TOOL_OPTIONS','_JAVA_OPTIONS','JDK_JAVA_OPTIONS')) {
        foreach ($sc in @('Process','User','Machine')) {
            $val = [Environment]::GetEnvironmentVariable($ev, $sc)
            if ($val) {
                Write-Host "  ! ENV [$sc] $ev = $val" -F Red
                addR 'Crit' "Переменная окружения Java [$sc]: $ev=$val"
            }
        }
    }
    $susP = @(Get-Process -EA 0 | ? { $_.ProcessName -match $script:cheatRx -or $_.MainWindowTitle -match $script:cheatRx })
    if ($susP.Count -gt 0) {
        Write-Host "  ! ПОДОЗРИТЕЛЬНЫЕ ЗАПУЩЕННЫЕ ПРОЦЕССЫ ($($susP.Count)):" -F Red
        foreach ($sp in $susP) {
            $spP = try { $sp.MainModule.FileName } catch { '' }
            Write-Host "    ! $($sp.ProcessName) (PID $($sp.Id)) | $($sp.MainWindowTitle) | $spP" -F Red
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
                Write-Host "  [$($p.ProcessName) | PID $($p.Id) | $winInfo] Нет доступа (игра от админа - запусти PowerShell через Ctrl+Shift+Enter)" -F Red
                addR 'Tamper' "Нет доступа к процессу $($p.ProcessName) (нужны права админа)"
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
        Write-Host "`n  [$winInfo | $($p.ProcessName) | PID $($p.Id)]" -F Cyan
        $pp = try { $p.MainModule.FileName } catch { '' }
        if ($pp) {
            $jsg = Get-AuthenticodeSignature $pp -EA 0
            $jst = if ($jsg) { $jsg.Status.ToString() } else { 'NoSig' }
            $jcn = if ($jsg -and $jsg.Status -eq 'Valid' -and $jsg.SignerCertificate.Subject -match 'CN=(?:"([^"]+)"|([^,]+))') { "$($Matches[1])$($Matches[2])" } else { $jst }
            $jcol = if ($pp -match '\\(?:Temp|Downloads|Desktop)\\' -or $jst -ne 'Valid') { 'Yellow' } else { 'Gray' }
            Write-Host "  BIN:  $pp  [Подпись: $jcn]" -F $jcol
            if ($pp -match '\\(?:Temp|Downloads|Desktop)\\') { addR 'Warn' "Процесс игры запущен из нестандартной папки: $pp" }
            if ($jst -ne 'Valid') { addR 'Warn' "Исполняемый файл игры/Java не подписан ($jst): $pp" }
        }
        Write-Host "  GAME: $gd" -F Gray
        foreach ($md in $m) {
            if ([IO.Directory]::Exists($md)) {
                $mt = ([IO.DirectoryInfo]$md).LastWriteTime
                $mts = $mt.ToString('yyyy-MM-dd HH:mm:ss')
                Write-Host "  MODS: $md  (папка изм: $mts)" -F Green
                if ($mt -ge (Get-Date).AddMinutes(-30)) { addR 'Warn' "Папка mods изменялась менее 30 мин назад ($mts): $md" }
                ii $md
            } else {
                Write-Host "  MODS: $md (папки нет - открыта папка игры)" -F Yellow
                if ([IO.Directory]::Exists($gd)) { ii $gd }
            }
        }
        if (!$c) { Write-Host "  ФЛАГИ: CommandLine не прочитан" -F Yellow }
        elseif ($fl.Count -gt 0) {
            Write-Host "  ФЛАГИ JVM ($($fl.Count)):" -F Red
            foreach ($fx in $fl) {
                Write-Host "    ! $fx" -F Red
                if ($fx -match 'DisableAttachMechanism') { addR 'Tamper' "Флаг -XX:+DisableAttachMechanism (скрытие JVM от диагностики)" }
                elseif ($fx -notmatch 'authlib-injector|lunar') { addR 'Crit' "Подозрительный флаг JVM: $fx" }
            }
        } else { Write-Host "  ФЛАГИ JVM: подозрительных флагов не найдено" -F Gray }
        if ($logFile -and [IO.File]::Exists($logFile)) {
            try {
                $fs = [IO.File]::Open($logFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
                $sr = New-Object IO.StreamReader($fs); $lt = $sr.ReadToEnd(); $sr.Close(); $fs.Close()
                $conns = @([regex]::Matches($lt, 'Connecting to ([^\r\n,]+),\s*(\d+)') | % { "$($_.Groups[1].Value):$($_.Groups[2].Value)" } | sort -Unique)
                foreach ($cn in $conns) {
                    if ($cn -match '^(127\.|192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.|localhost)') {
                        Write-Host "  ! ЛОГ ПРОКСИ: Connecting to $cn" -F Red
                        addR 'Crit' "Подключение к локальному IP в latest.log (возможен прокси-чит, п.2.1): $cn"
                    }
                }
                if ($lt -match 'A Java agent has been loaded dynamically[^\r\n]*') {
                    Write-Host "  ! ЛОГ АГЕНТ: $($Matches[0])" -F Red
                    addR 'Crit' "Динамическая загрузка Java-агента в latest.log: $($Matches[0])"
                }
            } catch {}
        }
        try {
            $locTcp = @(Get-NetTCPConnection -OwningProcess $p.Id -State Established -EA Stop | ? { $_.RemoteAddress -match '^(127\.|192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.)' -and $_.RemotePort -ne 443 })
            foreach ($tc in $locTcp) {
                Write-Host "  ! СЕТЬ ИГРЫ (локальный порт): -> $($tc.RemoteAddress):$($tc.RemotePort)" -F Yellow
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
                    $resp = Invoke-RestMethod -Uri 'https://api.modrinth.com/v2/version_files' -Method Post -ContentType 'application/json' -Headers @{'User-Agent'='FeelzSSChecker/2.0'} -Body $body -TimeoutSec 10 -EA Stop
                    if ($resp) {
                        foreach ($prop in $resp.PSObject.Properties) {
                            $mrMap[$prop.Name.ToLower()] = $prop.Value.project_id
                        }
                    }
                }
                $mrApiOk = $true
                $pids = @($mrMap.Values | ? { $_ } | sort -Unique)
                if ($pids.Count -gt 0) {
                    for ($i = 0; $i -lt $pids.Count; $i += 100) {
                        $pChunk = $pids[$i..([math]::Min($i + 99, $pids.Count - 1))]
                        $pJson = '[' + (($pChunk | % { '"' + $_ + '"' }) -join ',') + ']'
                        $pResp = Invoke-RestMethod -Uri ('https://api.modrinth.com/v2/projects?ids=' + [uri]::EscapeDataString($pJson)) -Method Get -Headers @{'User-Agent'='FeelzSSChecker/2.0'} -TimeoutSec 10 -EA Stop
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
        Write-Host "  МОДЫ И JAR ($($rows.Count), сверху свежие$mrHdr):" -F Yellow
        if ($mrApiOk -and $mrUnk -gt 0) { addR 'Warn' "Не найдены по SHA-1 в Modrinth: $mrUnk из $($hashes.Count) .jar (проверь на подмену/CurseForge/кастом)" }
        if ($rows.Count -eq 0) { Write-Host "    (нет загруженных .jar модов)" -F Gray }
        else {
            foreach ($r in $rows) {
                $mrTag = if ($r.Mr) { " [Modrinth OK: $($r.Mr)]" } elseif ($mrApiOk -and $r.Ex) { $idPart = if ($r.Id) { " | id:$($r.Id)" } else { '' }; " [НЕ В MODRINTH$idPart]" } else { '' }
                $stTag = if ($r.Ex -and -not $r.Open) { ' [НА ДИСКЕ]' } else { '' }
                $ftxt = if ($r.Fl) { " [$($r.Fl)]" } else { '' }
                $utxt = if ($r.Url -and $r.Url -notmatch 'modrinth\.com|curseforge\.com|forgecdn\.net') { " (URL: $($r.Url))" } else { '' }
                if (!$r.Ex -or $r.Fl -match 'AGENT|СИГНАТУРА|ИМЯ-ЧИТА') { Write-Host "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$ftxt$utxt" -F Red }
                elseif ($r.Open -and !$r.In) { Write-Host "    $($r.D) | $($r.S) KB | $($r.N) [ВНЕ MODS: $($r.P)]$mrTag$ftxt$utxt" -F Red }
                elseif (($mrApiOk -and -not $r.Mr) -or $r.Fl -match 'ВЛОЖЕН-BIN' -or $utxt) { Write-Host "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$stTag$ftxt$utxt" -F Yellow }
                else { Write-Host "    $($r.D) | $($r.S) KB | $($r.N)$mrTag$stTag$ftxt" -F Green }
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
                    Write-Host "  ! JVM.DLL НЕ ПОДПИСАН: $($jvmDll.FileName)" -F Red
                    addR 'Crit' "jvm.dll не имеет валидной подписи (возможна кастомная JVM): $($jvmDll.FileName)"
                }
            }
            $hijack = @($p.Modules | ? { $_.ModuleName -match '^(version|winmm|dbghelp|dwmapi|wininet|profapi)\.dll$' -and $_.FileName -notmatch "^$wd\\(?:System32|SysWOW64)\\" })
            foreach ($hj in $hijack) {
                Write-Host "  ! ПОДМЕНА СИСТЕМНОЙ DLL: $($hj.FileName)" -F Red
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
        if ($dlErr) { Write-Host "  DLL МОДУЛИ: не удалось прочитать" -F Yellow }
        else {
            Write-Host "  DLL МОДУЛИ ($($dls.Count), сторонние/неподписанные):" -F Yellow
            if ($dls.Count -eq 0) { Write-Host "    (сторонних DLL не найдено)" -F Gray }
            else {
                foreach ($d in $dls) {
                    if (!$d.Ex) { Write-Host "    [$($d.D)] $($d.P)" -F Red }
                    elseif ($d.Pr -eq 1) { Write-Host "    [НЕ ПОДПИСАН: $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" -F Red }
                    elseif ($d.Pr -eq 2) { Write-Host "    [NATIVES | $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" -F Yellow }
                    else { Write-Host "    [Подпись: $($d.C)] $($d.D) | $($d.S) KB | $($d.P)" -F Gray }
                }
            }
        }
    }
    if (!$ok) { Write-Host "  Запущенный Minecraft не найден" -F Yellow; addR 'Warn' "Запущенный процесс Minecraft не найден (возможно игра закрыта перед проверкой)" }
}
function f2 {
    $cut = (Get-Date).AddHours(-$script:hrs); $ext = '^\.(exe|dll|jar|bat|cmd|ps1)$'; $sh = New-Object -ComObject WScript.Shell
    Write-Host "`n=== [2] ФАЙЛЫ, МАКРОСЫ, ПОДМЕНА РАСШИРЕНИЙ И PREFETCH ($($script:hrs)ч) ===" -F Cyan
    Write-Host "  -- RECENT --" -F DarkCyan
    $rec = @(gci "$env:APPDATA\Microsoft\Windows\Recent" -Filter '*.lnk' -Force -EA 0 | ? { $_.LastWriteTime -ge $cut } | sort LastWriteTime -Descending | % {
        $t = try { $sh.CreateShortcut($_.FullName).TargetPath } catch { '' }
        if ($t -match '\.(exe|dll|jar|bat|rar|zip|7z)$' -or $_.Name -match '\.(exe|dll|jar|bat)\.lnk$') {
            [pscustomobject]@{ D=$_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'); N=$_.Name; T=$t; Ex=($t -and [IO.File]::Exists($t)) }
        }
    })
    if (!$rec) { Write-Host "    (пусто)" -F Gray }
    else {
        foreach ($r in $rec) {
            $lbl = if ($r.T) { $r.T } else { $r.N }
            if (!$r.Ex) { Write-Host "    $($r.D) | [УДАЛЁН] $lbl" -F Red; if ($lbl -match '\.(exe|dll|jar)$') { addR 'Warn' "Recent: открывался и удалён файл $lbl" } }
            else { Write-Host "    $($r.D) | $lbl" -F White }
        }
    }
    Write-Host "  -- КОРЗИНА --" -F DarkCyan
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
    if ($rbMod) { Write-Host "    Корзина менялась: $($rbMod -join '; ')" -F Yellow }
    $rb = @($rb | sort T -Descending)
    if (!$rb) { Write-Host "    (нет удалённых .exe/.dll/.jar)" -F Gray }
    else { foreach ($r in $rb) { Write-Host "    $($r.D) | $($r.S) KB | $($r.P)" -F Red; addR 'Warn' "В корзине ($($r.D)): $($r.P)" } }
    $dl = (gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -EA 0).'{374DE290-123F-4565-9164-39C4925E467B}'
    $dl = if ($dl) { [Environment]::ExpandEnvironmentVariables($dl) } else { "$env:USERPROFILE\Downloads" }
    $desk = [Environment]::GetFolderPath('Desktop')
    $tg = Join-Path $dl 'Telegram Desktop'
    $scanDirs = @($dl, $tg, $desk, $env:TEMP, "$env:WINDIR\Temp") | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique
    foreach ($sec in @(@{N='DOWNLOADS / TELEGRAM / DESKTOP';P=@($dl,$tg,$desk)},@{N='TEMP';P=@($env:TEMP,"$env:WINDIR\Temp")})) {
        Write-Host "  -- $($sec.N) --" -F DarkCyan
        $res = @()
        foreach ($dir in ($sec.P | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique)) {
            $res += @(gci $dir -File -Force -Recurse -Depth 2 -EA 0 | ? { $_.Extension -match $ext -and ($_.LastWriteTime -ge $cut -or $_.CreationTime -ge $cut) } | % {
                $tm = if ($_.LastWriteTime -gt $_.CreationTime) { $_.LastWriteTime } else { $_.CreationTime }
                $tag = if ($_.LastWriteTime -lt $cut) { ' [созд, изм:' + $_.LastWriteTime.ToString('yyyy-MM-dd') + ']' } else { '' }
                $nat = ($_.FullName -match '\\(?:lwjgl|jna-|jline)[^\\]*\\.*\.dll$' -and $_.FullName -notmatch 'JNativeHook')
                if ($_.Name -match 'JNativeHook') { addR 'Crit' "Найден JNativeHook в Temp (автокликер/перехват ввода, п.2.1): $($_.FullName)" }
                elseif ($_.Name -match $script:cheatRx) { addR 'Crit' "Файл с чит-именем: $($_.FullName)" }
                [pscustomobject]@{ T=$tm; D=$tm.ToString('yyyy-MM-dd HH:mm:ss'); S=[math]::Round($_.Length/1KB,1); P=$_.FullName; Tag=$tag; Nat=$nat }
            })
        }
        $res = @($res | sort T -Descending)
        if (!$res) { Write-Host "    (пусто)" -F Gray }
        else {
            foreach ($r in $res | select -First 40) {
                if ($r.Nat) { Write-Host "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" -F DarkGray }
                elseif ($r.P -match 'JNativeHook|\.jar$' -or $r.P -match $script:cheatRx) { Write-Host "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" -F Red }
                else { Write-Host "    $($r.D) | $($r.S) KB | $($r.P)$($r.Tag)" -F Yellow }
            }
        }
    }
    $rarDirs = @(gci $env:TEMP -Directory -Force -EA 0 | ? { $_.Name -match '^(Rar\$|7zO)' -and $_.LastWriteTime -ge $cut })
    if ($rarDirs) { Write-Host "    ! Запуск прямо из архива в Temp ($($rarDirs.Count)): $(($rarDirs.Name) -join ', ')" -F Yellow; addR 'Warn' "Запуск файлов напрямую из архива (Rar$/7zO в Temp за $($script:hrs)ч)" }
    Write-Host "  -- МАКРОСЫ (п.2.1) И ПОДМЕНА РАСШИРЕНИЙ (MZ/PK) --" -F DarkCyan
    $macRx = '\.(mcf|amc2|gmac|cuecfg|ma32aiy|msmacro|ahk|mcr)$|^(record\.ini|sequence\.dat|macro_list\.dat|custom_macro_list\.dat)$'
    $macs = @()
    foreach ($md in (@($dl,$desk,"$env:USERPROFILE\Documents",$env:APPDATA,$env:LOCALAPPDATA) | ? { $_ -and [IO.Directory]::Exists($_) } | sort -Unique)) {
        $macs += @(gci $md -File -Force -Recurse -Depth 2 -EA 0 | ? { $_.Name -match $macRx } | % { $_.FullName })
    }
    $macs = @($macs | sort -Unique)
    if ($macs) {
        foreach ($mf in $macs | select -First 15) { Write-Host "    ! МАКРОС/СКРИПТ: $mf" -F Red; addR 'Crit' "Найден файл макроса/скрипта (п.2.1): $mf" }
    } else { Write-Host "    Файлы макросов (.mcf/.amc2/.gmac/.ahk и др.): не найдены" -F Gray }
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
    if ($spoof) { foreach ($sf in $spoof | select -First 15) { Write-Host "    ! ПОДМЕНА РАСШИРЕНИЯ: $sf" -F Red } }
    else { Write-Host "    Подменённые расширения (MZ/PK за $($script:hrs)ч): не найдены" -F Gray }
    Write-Host "  -- PREFETCH --" -F DarkCyan
    $pfe = (gp 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' -EA 0).EnablePrefetcher
    if ($pfe -eq 0) { Write-Host "    ! Prefetch ОТКЛЮЧЁН (EnablePrefetcher=0)" -F Red; addR 'Tamper' "Prefetch отключён в реестре (EnablePrefetcher=0)" }
    try {
        $allPf = @(gci "$env:WINDIR\Prefetch" -Filter '*.pf' -Force -EA Stop)
        $pf = @($allPf | ? { $_.LastWriteTime -ge $cut } | sort LastWriteTime -Descending)
        $roPf = @($allPf | ? { $_.IsReadOnly }).Count
        if ($roPf -gt 0) { Write-Host "    ! Файлы Prefetch с атрибутом ReadOnly: $roPf" -F Red; addR 'Tamper' "Найдены файлы Prefetch с атрибутом ReadOnly ($roPf шт - заморозка меток)" }
        if ($allPf.Count -eq 0) { Write-Host "    ! Папка Prefetch ПУСТА (очистка!)" -F Red; addR 'Tamper' "Папка Prefetch пуста (вероятна очистка)" }
        else {
            if ($allPf.Count -lt 25) { Write-Host "    ! Мало файлов в Prefetch ($($allPf.Count)) - возможна очистка" -F Yellow; addR 'Warn' "Подозрительно мало записей в Prefetch ($($allPf.Count))" }
            if (!$pf) { Write-Host "    (запусков за $($script:hrs)ч нет; всего: $($allPf.Count))" -F Gray }
            else {
                foreach ($x in $pf | select -First 50) {
                    $col = if ($x.Name -match $script:cheatRx -or $x.Name -notmatch '\.EXE-[0-9A-F]{8}\.pf$') { 'Red' } elseif ($x.Name -match '^(RUNDLL32|REGSVR32|FSUTIL|WEVTUTIL|SC|REG|REGEDIT|CMD|POWERSHELL)\.EXE') { 'Yellow' } else { 'White' }
                    Write-Host "    $($x.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')) | $($x.Name)" -F $col
                    if ($x.Name -match $script:cheatRx) { addR 'Crit' "Prefetch: запускался $($x.Name)" }
                    elseif ($x.Name -notmatch '\.EXE-[0-9A-F]{8}\.pf$') { addR 'Crit' "Prefetch: запуск файла с не-.exe расширением ($($x.Name))" }
                }
                if ($pf.Count -gt 50) { Write-Host "    ... ещё $($pf.Count - 50) записей" -F Gray }
            }
        }
    } catch { Write-Host "    Нет доступа к Prefetch (нужны права админа)" -F Yellow; addR 'Tamper' "Нет доступа к Prefetch (PowerShell запущен без прав админа)" }
}
function f3 {
    $cut = (Get-Date).AddHours(-$script:hrs)
    if (-not ('DMap' -as [type])) { Add-Type 'using System.Runtime.InteropServices;using System.Text;public static class DMap{[DllImport("kernel32.dll",CharSet=CharSet.Unicode)]public static extern uint QueryDosDevice(string d,StringBuilder s,int c);}' }
    $dm = @{}; $sb = New-Object Text.StringBuilder 260
    65..90 | % { $l = "$([char]$_):"; [void]$sb.Clear(); if ([DMap]::QueryDosDevice($l, $sb, 260) -gt 0) { $dm[$sb.ToString()] = $l } }
    $wd = [regex]::Escape($env:WINDIR)
    Write-Host "`n=== [3] РЕЕСТР ЗАПУСКОВ И АКТИВНОСТИ ($($script:hrs)ч) ===" -F Cyan
    Write-Host "  -- BAM / DAM --" -F DarkCyan
    if ((gp 'HKLM:\SYSTEM\CurrentControlSet\Services\bam' -EA 0).Start -eq 4) { Write-Host "    ! Служба BAM ОТКЛЮЧЕНА (Start=4)" -F Red; addR 'Tamper' "Служба BAM отключена (Start=4)" }
    if (!$script:isAdm) { Write-Host "    Нет прав админа для BAM" -F Yellow }
    else {
        $bps = @('HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings','HKLM:\SYSTEM\CurrentControlSet\Services\bam\UserSettings','HKLM:\SYSTEM\CurrentControlSet\Services\dam\State\UserSettings') | ? { Test-Path $_ }
        if (!$bps) { Write-Host "    ! Ветки BAM/DAM не найдены" -F Red; addR 'Tamper' "Ветка BAM не найдена в реестре" }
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
            if ($bt -eq 0) { Write-Host "    ! BAM пуст (возможна очистка)" -F Red; addR 'Tamper' "BAM пуст (возможна очистка реестра)" }
            elseif (!$bam) { Write-Host "    (запусков за $($script:hrs)ч нет; всего: $bt)" -F Gray }
            else {
                foreach ($r in $bam) {
                    if ($r.St -eq 2) { Write-Host "    $($r.D) | [ОТКЛЮЧЁННЫЙ ДИСК/ФЛЕШКА] $($r.P)" -F Red; addR 'Crit' "BAM: запуск с отключённого диска/флешки ($($r.D)): $($r.P)" }
                    elseif ($r.St -eq 1) { Write-Host "    $($r.D) | [УДАЛЁН] $($r.P)" -F Red; addR 'Warn' "BAM: запускался и удалён ($($r.D)): $($r.P)" }
                    elseif ($r.P -notmatch '\.exe$' -or $r.P -match $script:cheatRx) { Write-Host "    $($r.D) | ! $($r.P)" -F Red; addR 'Crit' "BAM: подозрительный запуск ($($r.D)): $($r.P)" }
                    elseif ($r.P -notmatch "^$wd\\|\\Program Files") { Write-Host "    $($r.D) | $($r.P)" -F Yellow }
                    else { Write-Host "    $($r.D) | $($r.P)" -F DarkGray }
                }
            }
        }
    }
    Write-Host "  -- USERASSIST --" -F DarkCyan
    if ((gp 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -EA 0).Start_TrackProgs -eq 0) { Write-Host "    ! UserAssist ОТКЛЮЧЁН (Start_TrackProgs=0)" -F Red; addR 'Tamper' "UserAssist отключён (Start_TrackProgs=0)" }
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
    if ($ut -eq 0) { Write-Host "    ! UserAssist пуст" -F Red; addR 'Tamper' "UserAssist пуст (возможна очистка)" }
    elseif (!$ua) { Write-Host "    (запусков за $($script:hrs)ч нет; всего: $ut)" -F Gray }
    else {
        foreach ($r in $ua) {
            if (!$r.Ex) { Write-Host "    $($r.D) | x$($r.C) | [УДАЛЁН] $($r.P)" -F Red; addR 'Warn' "UserAssist: запускался руками и удалён: $($r.P)" }
            elseif ($r.P -match $script:cheatRx) { Write-Host "    $($r.D) | x$($r.C) | ! $($r.P)" -F Red; addR 'Crit' "UserAssist: запускался руками (x$($r.C)): $($r.P)" }
            elseif ($r.P -notmatch "^$wd\\|\\Program Files") { Write-Host "    $($r.D) | x$($r.C) | $($r.P)" -F Yellow }
            else { Write-Host "    $($r.D) | x$($r.C) | $($r.P)" -F DarkGray }
        }
    }
    Write-Host "  -- PCA STORE / WIN11 PcaAppLaunchDic / MUICACHE --" -F DarkCyan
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
            Write-Host "    PcaAppLaunchDic (Win11, за $($script:hrs)ч вне системных):" -F Yellow
            foreach ($ph in $pcaHits | select -First 20) {
                $st = if (!$ph.Ex) { '[УДАЛЁН] ' } else { '' }
                Write-Host "      $($ph.D) | $st$($ph.P)" -F $(if (!$ph.Ex -or $ph.P -match $script:cheatRx) { 'Red' } else { 'Yellow' })
                if ($ph.P -match $script:cheatRx) { addR 'Crit' "PcaAppLaunchDic: $($ph.P)" }
            }
        }
    }
    $stKey = gi 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Compatibility Assistant\Store' -EA 0
    if ($stKey) {
        $stBad = @($stKey.GetValueNames() | ? { $_ -match '^[A-Za-z]:\\' -and ($_ -match $script:cheatRx -or ($_ -match '\\(?:Temp|Downloads|Desktop)\\|^[^C]:\\' -and -not [IO.File]::Exists($_))) })
        if ($stBad) {
            Write-Host "    PCA Store (удалённые из Temp/Downloads/флешек или читы, топ 15):" -F Yellow
            foreach ($sbItem in $stBad | select -First 15) {
                Write-Host "      $sbItem" -F $(if ($sbItem -match $script:cheatRx -or $sbItem -match '^[^C]:\\') { 'Red' } else { 'Yellow' })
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
        if ($mcHits) { Write-Host "    ! MuiCache совпадения:" -F Red; $mcHits | % { Write-Host "      $_" -F Red } }
    }
    Write-Host "  -- ДЕЙСТВИЯ (Win+R, TypedPaths, WinRAR/7-Zip, PS History) --" -F DarkCyan
    $rmru = gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU' -EA 0
    if ($rmru) {
        $ord = [string]$rmru.GetValue('MRUList'); $cmds = @()
        foreach ($ch in $ord.ToCharArray()) { $v = [string]$rmru.GetValue([string]$ch); if ($v) { $cmds += ($v -replace '\\1$','') } }
        if ($cmds) {
            Write-Host "    Win+R (RunMRU): $($cmds[0..([math]::Min(9,$cmds.Count-1))] -join ' | ')" -F White
            if (($cmds -join ' ') -match 'regedit|services\.msc|taskschd|Prefetch|fsutil|wevtutil') { addR 'Warn' "В истории Win+R есть системные утилиты (regedit/services/Prefetch)" }
        }
    }
    $tp = gi 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths' -EA 0
    if ($tp) {
        $tps = @($tp.GetValueNames() | sort | % { [string]$tp.GetValue($_) } | ? { $_ })
        if ($tps) {
            Write-Host "    TypedPaths: $($tps[0..([math]::Min(7,$tps.Count-1))] -join ' | ')" -F White
            if (($tps -join ' ') -match 'Prefetch|Recycle|AppCompat') { addR 'Warn' "Пользователь вручную вводил путь к артефактам в Проводнике (TypedPaths)" }
        }
    }
    $arcs = @()
    $wr = gi 'HKCU:\Software\WinRAR\ArcHistory' -EA 0
    if ($wr) { $arcs += @($wr.GetValueNames() | sort | % { [string]$wr.GetValue($_) } | ? { $_ }) }
    $szp = gi 'HKCU:\Software\7-Zip\Extraction\PathHistory' -EA 0
    if ($szp) { $arcs += @($szp.GetValueNames() | sort | % { "7z->" + [string]$szp.GetValue($_) } | ? { $_ }) }
    if ($arcs) {
        Write-Host "    Архиваторы (WinRAR/7z): $($arcs[0..([math]::Min(9,$arcs.Count-1))] -join ' | ')" -F Gray
        foreach ($a in $arcs) { if ($a -match $script:cheatRx) { Write-Host "      ! Архив чита: $a" -F Red; addR 'Crit' "История архиватора: $a" } }
    }
    $psh = "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt"
    if ([IO.File]::Exists($psh)) {
        $psBad = @(gc $psh -Tail 80 -EA 0 | ? { $_ -match $script:cleanRx })
        if ($psBad) {
            Write-Host "    ! Команды чистки в истории PowerShell:" -F Red
            foreach ($pb in $psBad | select -Last 8) { Write-Host "      $pb" -F Red; addR 'Tamper' "Команда чистки в истории PowerShell: $pb" }
        }
    }
}
function f4 {
    $cut = (Get-Date).AddHours(-$script:hrs)
    Write-Host "`n=== [4] СИСТЕМА, СЛУЖБЫ, ПОЛИТИКИ, DEFENDER, ЖУРНАЛЫ И USB ===" -F Cyan
    try { $bt = (gcim Win32_OperatingSystem -EA Stop).LastBootUpTime } catch { $bt = (Get-Date).AddSeconds(-([Diagnostics.Stopwatch]::GetTimestamp() / [Diagnostics.Stopwatch]::Frequency)) }
    $up = (Get-Date) - $bt
    Write-Host ("  Запуск ПК: {0}  (аптайм: {1}д {2:00}ч {3:00}м)" -f $bt.ToString('yyyy-MM-dd HH:mm:ss'), $up.Days, $up.Hours, $up.Minutes) -F $(if ($up.TotalMinutes -lt 30) { 'Yellow' } else { 'White' })
    if ($up.TotalMinutes -lt 30) { addR 'Warn' "ПК перезагружался менее 30 минут назад (память процессов и csrss сброшены)" }
    $ex = Get-Process explorer -EA 0 | % { try { $_.StartTime } catch { $null } } | ? { $_ } | sort | select -First 1
    if ($ex) {
        $ed = ($ex - $bt).TotalMinutes
        Write-Host ("  Explorer:  {0}{1}" -f $ex.ToString('yyyy-MM-dd HH:mm:ss'), $(if ($ed -gt 5) { '  [перезапускался после старта ПК]' } else { '' })) -F $(if ($ed -gt 5) { 'Yellow' } else { 'Gray' })
        if ($ed -gt 5 -and $ex -ge $cut) { addR 'Warn' "Explorer перезапускался в $($ex.ToString('HH:mm:ss')) после старта ПК" }
    }
    $keySvcs = @('EventLog','SysMain','DPS','PcaSvc','bam','AppInfo')
    $badSv = @()
    foreach ($sn in $keySvcs) {
        $s = Get-Service $sn -EA 0
        $st = (gp "HKLM:\SYSTEM\CurrentControlSet\Services\$sn" -EA 0).Start
        if (!$s) { $badSv += "$sn=нет" }
        elseif ($s.Status -ne 'Running' -or $st -eq 4) { $badSv += "$sn($($s.Status)/Start=$st)" }
    }
    if ($badSv) { Write-Host ("  ! КЛЮЧЕВЫЕ СЛУЖБЫ НЕ В НОРМЕ: " + ($badSv -join ', ')) -F Red; addR 'Tamper' ("Остановлены/отключены ключевые службы: " + ($badSv -join ', ')) }
    else { Write-Host "  Ключевые службы (EventLog/SysMain/DPS/PcaSvc/bam/AppInfo): OK" -F Green }
    $dtS = Get-Service 'DiagTrack' -EA 0
    if ($dtS -and $dtS.Status -ne 'Running') { Write-Host "  DiagTrack: $($dtS.Status) (часто отключают ради приватности - само по себе не улика)" -F Gray }
    $cbS = Get-Service 'cbdhsvc*' -EA 0 | ? { $_.Name -match '_' } | select -First 1
    $cbEn = (gp 'HKCU:\Software\Microsoft\Clipboard' -EA 0).EnableClipboardHistory
    if (($cbS -and $cbS.Status -ne 'Running') -or $cbEn -eq 0) { Write-Host "  Буфер обмена (Win+V): служба=$($cbS.Status), EnableClipboardHistory=$cbEn" -F Gray }
    $wdv = Get-Service 'WinDivert*' -EA 0
    if ($wdv) { Write-Host "  ! ДРАЙВЕР WINDIVERT ОБНАРУЖЕН: $(($wdv | % { $_.Name + '=' + $_.Status }) -join ', ')" -F Red; addR 'Crit' "Обнаружен драйвер WinDivert (изменение пакетов / clumsy / lagswitch, п.2.1)" }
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
    if ($polBad) { Write-Host ("  ! ПОЛИТИКИ БЛОКИРОВКИ: " + ($polBad -join '; ')) -F Red; addR 'Tamper' ("Активны политики блокировки/автозапуска: " + ($polBad -join '; ')) }
    Write-Host "  -- WINDOWS DEFENDER --" -F DarkCyan
    $cs = Get-MpComputerStatus -EA 0
    if ($cs -and -not $cs.RealTimeProtectionEnabled) { Write-Host "    ! Защита в реальном времени Defender ОТКЛЮЧЕНА" -F Red; addR 'Warn' "Защита в реальном времени Defender отключена" }
    if (!$script:isAdm) { Write-Host "    Нет прав админа (исключения скрыты)" -F Yellow }
    else {
        try {
            $mp = Get-MpPreference -EA Stop
            $any = 0
            foreach ($k in @(@{L='Пути';V=$mp.ExclusionPath},@{L='Процессы';V=$mp.ExclusionProcess},@{L='Расширения';V=$mp.ExclusionExtension})) {
                $vals = @($k.V | ? { $_ })
                if ($vals.Count -gt 0) {
                    $any = 1; Write-Host "    Исключения - $($k.L) ($($vals.Count)):" -F Yellow
                    foreach ($v in $vals) { Write-Host "      ! $v" -F Red; addR 'Warn' "Исключение Defender ($($k.L)): $v" }
                }
            }
            if (!$any) { Write-Host "    (исключений нет)" -F Green }
        } catch { Write-Host "    Defender недоступен (вырезан или сторонний антивирус)" -F Yellow }
    }
    try {
        $defEv = @(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Windows Defender/Operational';Id=1116,5001,5007;StartTime=$cut} -MaxEvents 15 -EA Stop)
        if ($defEv) {
            Write-Host "    События Defender за $($script:hrs)ч (1116 угроза / 5001 откл / 5007 исключения):" -F Yellow
            foreach ($de in $defEv) {
                $msg = ($de.Message -replace '\s+',' ').Substring(0, [math]::Min(130, ($de.Message -replace '\s+',' ').Length))
                Write-Host "      $($de.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')) | ID $($de.Id) | $msg" -F $(if ($de.Id -eq 1116) { 'Red' } else { 'Yellow' })
                if ($de.Id -eq 1116) { addR 'Crit' "Defender (1116) нашёл угрозу за $($script:hrs)ч: $msg" }
                elseif ($de.Id -eq 5007) { addR 'Warn' "Менялись настройки/исключения Defender (5007) в $($de.TimeCreated.ToString('HH:mm:ss'))" }
            }
        }
    } catch {}
    Write-Host "  -- ЖУРНАЛЫ, ЧАСЫ, USN И НОВЫЕ СЛУЖБЫ --" -F DarkCyan
    $ev = @()
    try { Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Microsoft-Windows-Eventlog';Id=104} -MaxEvents 10 -EA Stop | % { $x = try { ([xml]$_.ToXml()).Event.UserData.FirstChild } catch { $null }; $ch = if ($x -and $x.Channel) { $x.Channel } else { 'журнал' }; $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="System/104 (очищен: $ch)"; Sev='Tamper' } } } catch {}
    if ($script:isAdm) {
        try { Get-WinEvent -FilterHashtable @{LogName='Security';Id=1102} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Security/1102 (очищен Security)"; Sev='Tamper' } } } catch {}
        try { Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Ntfs/Operational';Id=501,3079} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Ntfs/$($_.Id) (УДАЛЁН/ПЕРЕСОЗДАН USN-журнал!)"; Sev='Tamper' } } } catch {}
    }
    try { Get-WinEvent -FilterHashtable @{LogName='Application';Id=3079} -MaxEvents 10 -EA Stop | % { $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="Application/3079 (УДАЛЁН USN-журнал!)"; Sev='Tamper' } } } catch {}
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
            $msg = ($_.Message -replace '\s+',' ').Substring(0, [math]::Min(110, ($_.Message -replace '\s+',' ').Length))
            $ev += [pscustomobject]@{ T=$_.TimeCreated; Tag="System/7045 (новая служба/драйвер): $msg"; Sev='Warn' }
        }
    } catch {}
    foreach ($ln in @('System','Security')) {
        if ($ln -eq 'Security' -and !$script:isAdm) { continue }
        $old = (Get-WinEvent -LogName $ln -Oldest -MaxEvents 1 -EA 0).TimeCreated
        if ($old -and ($old -ge $cut -or $old -ge $bt)) {
            Write-Host ("    ! Самая старая запись в {0}: {1} (журнал слишком свежий)" -f $ln, $old.ToString('yyyy-MM-dd HH:mm:ss')) -F Red
            addR 'Tamper' "Журнал $ln начинается только с $($old.ToString('yyyy-MM-dd HH:mm:ss')) (возможна очистка)"
        }
    }
    $ev = @($ev | sort T -Descending)
    if (!$ev) { Write-Host "    Событий очистки, перевода часов и удаления USN не найдено" -F Green }
    else {
        foreach ($e in $ev) {
            $recent = ($e.T -ge $cut -or $e.T -ge $bt)
            $col = if ($recent -and $e.Sev -eq 'Tamper') { 'Red' } else { 'Yellow' }
            Write-Host ("    {0} | {1}" -f $e.T.ToString('yyyy-MM-dd HH:mm:ss'), $e.Tag) -F $col
            if ($recent) { addR $e.Sev "$($e.T.ToString('yyyy-MM-dd HH:mm:ss')) - $($e.Tag)" }
        }
    }
    Write-Host "  -- USB-НАКОПИТЕЛИ (USBSTOR и Kernel-PnP за $($script:hrs)ч) --" -F DarkCyan
    $usbs = @(gci 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR' -EA 0 | % {
        $m = $_.PSChildName
        gci $_.PSPath -EA 0 | % { $fn = (gp $_.PSPath -EA 0).FriendlyName; if ($fn) { "$fn [SN:$($_.PSChildName)]" } else { "$m [$($_.PSChildName)]" } }
    })
    if ($usbs) { Write-Host ("    Всего в USBSTOR ($($usbs.Count)): " + (($usbs | select -First 6) -join ' | ')) -F Gray }
    else { Write-Host "    USBSTOR пуст" -F Gray }
    try {
        $pnp = @(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Kernel-PnP/Configuration';Id=400,410,420;StartTime=$cut} -MaxEvents 20 -EA Stop | ? { $_.Message -match 'USBSTOR|USB\\VID' })
        if ($pnp) {
            Write-Host "    ! Активность USB за $($script:hrs)ч ($($pnp.Count) событий):" -F Yellow
            foreach ($pe in $pnp | select -First 8) {
                $m1 = ($pe.Message -split "`n")[0].Trim()
                Write-Host "      $($pe.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')) | ID $($pe.Id) | $m1" -F Yellow
            }
            addR 'Warn' "Были подключения/отключения USB-устройств за последние $($script:hrs)ч ($($pnp.Count) соб.)"
        }
    } catch {}
}
function fRep {
    Write-Host "`n============================================================" -F Cyan
    Write-Host "  ИТОГОВЫЙ ОТЧЁТ ПРОВЕРКИ (Feelz.GG п. 2.1 | период $($script:hrs)ч)" -F Cyan
    Write-Host "============================================================" -F Cyan
    if ($script:rpt.Crit.Count -gt 0) {
        Write-Host "`n  [КРИТИЧНО - ПРИЗНАКИ НАРУШЕНИЯ п. 2.1 / ИНЖЕКТА] ($($script:rpt.Crit.Count)):" -F Red
        foreach ($x in $script:rpt.Crit) { Write-Host "    [!] $x" -F Red }
    }
    if ($script:rpt.Tamper.Count -gt 0) {
        Write-Host "`n  [ПРИЗНАКИ ПОДГОТОВКИ / ОТКЛЮЧЕНЫ МЕХАНИЗМЫ] ($($script:rpt.Tamper.Count)):" -F Magenta
        foreach ($x in $script:rpt.Tamper) { Write-Host "    [*] $x" -F Magenta }
    }
    if ($script:rpt.Warn.Count -gt 0) {
        Write-Host "`n  [КОСВЕННЫЕ СЛЕДЫ - ПРОВЕРИТЬ ГЛАЗАМИ] ($($script:rpt.Warn.Count)):" -F Yellow
        foreach ($x in $script:rpt.Warn) { Write-Host "    [-] $x" -F Yellow }
    }
    if ($script:rpt.Crit.Count -eq 0 -and $script:rpt.Tamper.Count -eq 0 -and $script:rpt.Warn.Count -eq 0) {
        Write-Host "`n  Автоматических флагов не найдено. Проверь папку mods и процессы глазами." -F Green
    }
    Write-Host "`n  Памятка: 1 артефакт = версия, несколько сходящихся = вывод." -F Gray
    Write-Host "  Feelz.GG п.2.1 (читы/автокликеры/макросы/пакеты): бан 30д -> навсегда." -F Gray
    Write-Host "============================================================" -F Cyan
}
while ($true) {
    Write-Host "`n============================================================" -F DarkCyan
    Write-Host ("  FEELZ SS CHECKER v2 | Период: {0}ч | Права: {1}" -f $script:hrs, $(if ($script:isAdm) { 'АДМИН' } else { 'ОБЫЧНЫЕ (часть скрыта!)' })) -F $(if ($script:isAdm) { 'Cyan' } else { 'Yellow' })
    Write-Host "  [1] Minecraft (все клиенты/трей, Modrinth SHA-1, JVM, прокси, DLL)" -F White
    Write-Host "  [2] Файлы (Recent, Корзина, Загрузки/TG, Temp, макросы, MZ/PK, Prefetch)" -F White
    Write-Host "  [3] Запуски и активность (BAM/DAM, UserAssist, Store/Win11 PCA, MuiCache, Win+R)" -F White
    Write-Host "  [4] Система и анти-SS (аптайм, 7 служб, политики, Defender, журналы, часы, USB)" -F White
    Write-Host "  [5] ПОЛНАЯ ПРОВЕРКА (1-4) + ИТОГОВЫЙ ОТЧЁТ" -F Green
    Write-Host "  [R] Показать отчёт   [T] Период ($($script:hrs)ч)   [C] Очистить   [0] Выход" -F Gray
    Write-Host "============================================================" -F DarkCyan
    $ch = (Read-Host "Выбор").Trim().ToUpper()
    switch ($ch) {
        '1' { f1 }
        '2' { f2 }
        '3' { f3 }
        '4' { f4 }
        '5' { clearR; f1; f2; f3; f4; fRep }
        'R' { fRep }
        'T' { $v = Read-Host "Сколько часов проверять (например 2, 12, 24)"; if ($v -match '^\d+$' -and [int]$v -gt 0) { $script:hrs = [int]$v } else { Write-Host "Введи целое число больше 0" -F Red } }
        'C' { cls }
        '0' { break }
        'Q' { break }
        default { Write-Host "Выбери пункт из меню (1-5, R, T, C, 0)" -F Yellow }
    }
    if ($ch -in '0','Q') { break }
}
}
