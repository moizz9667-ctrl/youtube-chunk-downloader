Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ── TOOLS PATH ───────────────────────────────────────────
$TOOLS   = "$PSScriptRoot\tools"
$YTDLP   = "$TOOLS\yt-dlp.exe"
$FFMPEG  = "$TOOLS\ffmpeg.exe"
$FFPROBE = "$TOOLS\ffprobe.exe"
New-Item -ItemType Directory -Force -Path $TOOLS | Out-Null

# ── COLORS ───────────────────────────────────────────────
$c = @{
    BG       = [System.Drawing.Color]::FromArgb(13,13,18)
    Surface  = [System.Drawing.Color]::FromArgb(22,22,32)
    Surface2 = [System.Drawing.Color]::FromArgb(30,30,44)
    Surface3 = [System.Drawing.Color]::FromArgb(38,38,55)
    Border   = [System.Drawing.Color]::FromArgb(50,50,72)
    Accent   = [System.Drawing.Color]::FromArgb(220,50,50)
    AccentDk = [System.Drawing.Color]::FromArgb(170,30,30)
    Green    = [System.Drawing.Color]::FromArgb(34,197,94)
    Blue     = [System.Drawing.Color]::FromArgb(59,130,246)
    Yellow   = [System.Drawing.Color]::FromArgb(234,179,8)
    FG       = [System.Drawing.Color]::FromArgb(230,230,242)
    Muted    = [System.Drawing.Color]::FromArgb(100,100,135)
    White    = [System.Drawing.Color]::White
}

# ── FONTS ────────────────────────────────────────────────
$F = @{
    Tiny    = New-Object System.Drawing.Font("Segoe UI", 8)
    Small   = New-Object System.Drawing.Font("Segoe UI", 9)
    Normal  = New-Object System.Drawing.Font("Segoe UI", 10)
    Medium  = New-Object System.Drawing.Font("Segoe UI", 11)
    Large   = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
    Title   = New-Object System.Drawing.Font("Segoe UI", 17, [System.Drawing.FontStyle]::Bold)
    SmBold  = New-Object System.Drawing.Font("Segoe UI",  9, [System.Drawing.FontStyle]::Bold)
    Mono    = New-Object System.Drawing.Font("Consolas",  9)
}

# ── HELPERS ──────────────────────────────────────────────
function MakeLabel($txt,$x,$y,$w,$h,$font=$F.Normal,$fg=$c.FG,$bg=[System.Drawing.Color]::Transparent){
    $l=New-Object System.Windows.Forms.Label
    $l.Text=$txt; $l.Location=New-Object System.Drawing.Point($x,$y)
    $l.Size=New-Object System.Drawing.Size($w,$h)
    $l.Font=$font; $l.ForeColor=$fg; $l.BackColor=$bg; $l.AutoSize=$false
    return $l
}

function MakePanel($x,$y,$w,$h,$bg=$c.Surface){
    $p=New-Object System.Windows.Forms.Panel
    $p.Location=New-Object System.Drawing.Point($x,$y)
    $p.Size=New-Object System.Drawing.Size($w,$h)
    $p.BackColor=$bg; return $p
}

function MakeButton($txt,$x,$y,$w,$h,$fg=$c.White,$bg=$c.Accent,$font=$F.SmBold){
    $b=New-Object System.Windows.Forms.Button
    $b.Text=$txt; $b.Location=New-Object System.Drawing.Point($x,$y)
    $b.Size=New-Object System.Drawing.Size($w,$h)
    $b.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize=0; $b.FlatAppearance.MouseOverBackColor=$c.AccentDk
    $b.BackColor=$bg; $b.ForeColor=$fg; $b.Font=$font
    $b.Cursor=[System.Windows.Forms.Cursors]::Hand; return $b
}

function MakeTextBox($x,$y,$w,$h,$hint=""){
    $t=New-Object System.Windows.Forms.TextBox
    $t.Location=New-Object System.Drawing.Point($x,$y)
    $t.Size=New-Object System.Drawing.Size($w,$h)
    $t.BackColor=$c.Surface3; $t.ForeColor=$c.Muted
    $t.Font=$F.Medium; $t.BorderStyle=[System.Windows.Forms.BorderStyle]::None
    if($hint){ $t.Text=$hint }
    $t.Add_Enter({ if($this.ForeColor -eq $c.Muted){ $this.Text=""; $this.ForeColor=$c.FG } })
    $t.Add_Leave({ if($this.Text -eq ""){ $this.Text=$hint; $this.ForeColor=$c.Muted } })
    return $t
}

function MakeCombo($x,$y,$w,$h,$items){
    $cb=New-Object System.Windows.Forms.ComboBox
    $cb.Location=New-Object System.Drawing.Point($x,$y)
    $cb.Size=New-Object System.Drawing.Size($w,$h)
    $cb.BackColor=$c.Surface3; $cb.ForeColor=$c.FG; $cb.Font=$F.Normal
    $cb.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $cb.DropDownStyle=[System.Windows.Forms.ComboBoxStyle]::DropDownList
    $items | ForEach-Object { $cb.Items.Add($_)|Out-Null }
    return $cb
}

function MakeSep($x,$y,$w,$parent){
    $s=MakePanel $x $y $w 1 $c.Border; $parent.Controls.Add($s)
}

# ═══════════════════ MAIN FORM ═══════════════════════════
$form=New-Object System.Windows.Forms.Form
$form.Text="YouTube Chunk Downloader"
$form.Size=New-Object System.Drawing.Size(880,660)
$form.MinimumSize=New-Object System.Drawing.Size(880,660)
$form.BackColor=$c.BG; $form.ForeColor=$c.FG; $form.Font=$F.Normal
$form.StartPosition=[System.Windows.Forms.FormStartPosition]::CenterScreen

# Top accent bar
$bar=MakePanel 0 0 880 3 $c.Accent; $form.Controls.Add($bar)

# ── HEADER ───────────────────────────────────────────────
$hdr=MakePanel 0 3 880 60 ([System.Drawing.Color]::FromArgb(9,9,13))
$hdr.Controls.Add((MakeLabel "  YouTube Chunk Downloader" 0 12 500 36 $F.Title $c.Accent))
$hdr.Controls.Add((MakeLabel "v4.0 Pro  |  Windows Native" 500 22 360 20 $F.Tiny $c.Muted))
MakeSep 0 59 880 $hdr
$form.Controls.Add($hdr)

# ── SIDEBAR ──────────────────────────────────────────────
$side=MakePanel 0 62 190 598 ([System.Drawing.Color]::FromArgb(9,9,14))
MakeSep 189 0 1 598 $side
$form.Controls.Add($side)

$navItems=@("  Download","  Intervals","  History","  About")
$navBtns=@()
$side.Controls.Add((MakeLabel "NAVIGATION" 16 20 160 14 $F.Tiny $c.Muted))
for($i=0;$i-lt$navItems.Count;$i++){
    $nb=MakeButton $navItems[$i] 0 (44+$i*46) 190 44 $c.Muted ([System.Drawing.Color]::FromArgb(9,9,14)) $F.Normal
    $nb.TextAlign=[System.Drawing.ContentAlignment]::MiddleLeft
    $nb.Padding=New-Object System.Windows.Forms.Padding(20,0,0,0)
    $navBtns+=$nb; $side.Controls.Add($nb)
}
$side.Controls.Add((MakeLabel "  v4.0 Pro" 0 570 190 20 $F.Tiny $c.Muted))

# ── CONTENT ──────────────────────────────────────────────
$cont=MakePanel 190 62 690 598 $c.BG
$form.Controls.Add($cont)

# ════════════ PAGE: DOWNLOAD ═════════════════════════════
$pgDL=MakePanel 0 0 690 598 $c.BG

# Title
$pgDL.Controls.Add((MakeLabel "Video Download" 24 24 400 36 $F.Title))
$pgDL.Controls.Add((MakeLabel "YouTube link paste karo aur apni marzi ke chunks download karo" 24 60 640 18 $F.Small $c.Muted))

# Card 1: URL input
$c1=MakePanel 20 88 650 110 $c.Surface
$c1.Controls.Add((MakeLabel "VIDEO URL" 16 12 200 14 $F.Tiny $c.Muted))
$urlBox=MakeTextBox 16 32 618 28 "https://www.youtube.com/watch?v=..."
$c1.Controls.Add($urlBox)
MakeSep 16 68 618 $c1

$c1.Controls.Add((MakeLabel "CHUNK SIZE" 16 78 90 14 $F.Tiny $c.Muted))
$chunkCombo=MakeCombo 110 74 160 28 @("1 Minute","2 Minutes","3 Minutes","5 Minutes","10 Minutes","15 Minutes","20 Minutes","30 Minutes")
$chunkCombo.SelectedIndex=3
$c1.Controls.Add($chunkCombo)

$c1.Controls.Add((MakeLabel "QUALITY" 290 78 70 14 $F.Tiny $c.Muted))
$qualCombo=MakeCombo 364 74 140 28 @("Best Quality","720p","480p","360p","Audio Only")
$qualCombo.SelectedIndex=0
$c1.Controls.Add($qualCombo)
$pgDL.Controls.Add($c1)

# Buttons row
$btnFetch=MakeButton "  Fetch Video Info" 20 208 190 40
$btnStart=MakeButton "  Start Download" 220 208 180 40 $c.White ([System.Drawing.Color]::FromArgb(34,120,60))
$btnStart.Enabled=$false
$pgDL.Controls.Add($btnFetch); $pgDL.Controls.Add($btnStart)

# Card 2: Video info
$c2=MakePanel 20 260 650 76 $c.Surface
$c2.Visible=$false
$vidTitleLbl=MakeLabel "..." 16 10 500 20 $F.Medium
$vidMetaLbl=MakeLabel "Duration: -   |   Chunks: -   |   Size: ~-" 16 36 600 16 $F.Small $c.Muted
$c2.Controls.Add($vidTitleLbl); $c2.Controls.Add($vidMetaLbl)
$pgDL.Controls.Add($c2)

# Card 3: Progress
$c3=MakePanel 20 348 650 230 $c.Surface
$c3.Visible=$false

$c3.Controls.Add((MakeLabel "PROGRESS" 16 12 200 14 $F.Tiny $c.Muted))
$phaseLbl=MakeLabel "Tayar hai raha hai..." 16 32 400 18 $F.Normal $c.FG
$pctLbl=MakeLabel "0%" 580 30 60 20 $F.SmBold $c.Accent
$pctLbl.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$c3.Controls.Add($phaseLbl); $c3.Controls.Add($pctLbl)

$progBar=New-Object System.Windows.Forms.ProgressBar
$progBar.Location=New-Object System.Drawing.Point(16,56)
$progBar.Size=New-Object System.Drawing.Size(618,8)
$progBar.Style=[System.Windows.Forms.ProgressBarStyle]::Continuous
$c3.Controls.Add($progBar)

$c3.Controls.Add((MakeLabel "LOG" 16 74 60 14 $F.Tiny $c.Muted))
$logBox=New-Object System.Windows.Forms.RichTextBox
$logBox.Location=New-Object System.Drawing.Point(16,94)
$logBox.Size=New-Object System.Drawing.Size(618,122)
$logBox.BackColor=[System.Drawing.Color]::FromArgb(9,9,13)
$logBox.ForeColor=[System.Drawing.Color]::FromArgb(100,120,180)
$logBox.Font=$F.Mono; $logBox.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$logBox.ReadOnly=$true; $logBox.ScrollBars="Vertical"
$c3.Controls.Add($logBox)
$pgDL.Controls.Add($c3)
$cont.Controls.Add($pgDL)

# ════════════ PAGE: INTERVALS ════════════════════════════
$pgIV=MakePanel 0 0 690 598 $c.BG
$pgIV.Visible=$false

$pgIV.Controls.Add((MakeLabel "Interval Selector" 24 24 500 36 $F.Title))
$pgIV.Controls.Add((MakeLabel "Video fetch hone ke baad specific intervals chunno - sirf wahi download honge" 24 60 640 18 $F.Small $c.Muted))

$ivCard=MakePanel 20 88 650 480 $c.Surface
$ivCard.Controls.Add((MakeLabel "AVAILABLE INTERVALS" 16 12 300 14 $F.Tiny $c.Muted))

$btnSelAll=MakeButton "Select All" 440 6 90 26 $c.FG $c.Surface3 $F.Small
$btnSelNone=MakeButton "Clear" 538 6 80 26 $c.FG $c.Surface3 $F.Small
$ivCard.Controls.Add($btnSelAll); $ivCard.Controls.Add($btnSelNone)

$ivChecklist=New-Object System.Windows.Forms.CheckedListBox
$ivChecklist.Location=New-Object System.Drawing.Point(16,38)
$ivChecklist.Size=New-Object System.Drawing.Size(618,370)
$ivChecklist.BackColor=$c.Surface2; $ivChecklist.ForeColor=$c.FG
$ivChecklist.Font=$F.Mono; $ivChecklist.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$ivChecklist.CheckOnClick=$true
$ivCard.Controls.Add($ivChecklist)

$ivSelLbl=MakeLabel "0 intervals selected" 16 416 300 16 $F.Small $c.Muted
$ivCard.Controls.Add($ivSelLbl)
$btnDlSelected=MakeButton "  Download Selected" 420 410 210 34 $c.White $c.Accent $F.SmBold
$btnDlSelected.Enabled=$false
$ivCard.Controls.Add($btnDlSelected)
$pgIV.Controls.Add($ivCard)
$cont.Controls.Add($pgIV)

# ════════════ PAGE: HISTORY ══════════════════════════════
$pgHist=MakePanel 0 0 690 598 $c.BG
$pgHist.Visible=$false
$pgHist.Controls.Add((MakeLabel "Download History" 24 24 500 36 $F.Title))
$pgHist.Controls.Add((MakeLabel "Is session mein download hue sab chunks" 24 60 640 18 $F.Small $c.Muted))

$histCard=MakePanel 20 88 650 480 $c.Surface
$histCard.Controls.Add((MakeLabel "DOWNLOADED PARTS" 16 12 300 14 $F.Tiny $c.Muted))
$histCountLbl=MakeLabel "0 files" 560 12 80 14 $F.Tiny $c.Muted
$histCountLbl.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$histCard.Controls.Add($histCountLbl)

$histList=New-Object System.Windows.Forms.ListView
$histList.Location=New-Object System.Drawing.Point(16,38)
$histList.Size=New-Object System.Drawing.Size(618,390)
$histList.BackColor=$c.Surface2; $histList.ForeColor=$c.FG
$histList.Font=$F.Small; $histList.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$histList.View=[System.Windows.Forms.View]::Details
$histList.FullRowSelect=$true; $histList.GridLines=$false
$histList.HeaderStyle=[System.Windows.Forms.ColumnHeaderStyle]::Nonclickable
[void]$histList.Columns.Add("Part", 60)
[void]$histList.Columns.Add("Interval", 180)
[void]$histList.Columns.Add("File Name", 240)
[void]$histList.Columns.Add("Size", 80)
$histCard.Controls.Add($histList)

$btnOpenFolder=MakeButton "  Open Folder" 16 436 160 34 $c.FG $c.Surface3 $F.SmBold
$btnOpenFolder.Visible=$false
$histCard.Controls.Add($btnOpenFolder)
$pgHist.Controls.Add($histCard)
$cont.Controls.Add($pgHist)

# ════════════ PAGE: ABOUT ════════════════════════════════
$pgAbt=MakePanel 0 0 690 598 $c.BG
$pgAbt.Visible=$false
$pgAbt.Controls.Add((MakeLabel "About" 24 24 500 36 $F.Title))
$pgAbt.Controls.Add((MakeLabel "YouTube Chunk Downloader v4.0 Pro" 24 60 500 18 $F.Small $c.Muted))

$aCard=MakePanel 20 88 650 350 $c.Surface
$feats=@(
    "Real Windows desktop app - koi browser nahi",
    "yt-dlp aur ffmpeg automatic install (pehli baar)",
    "Real-time progress bar aur download log",
    "Interval Selector - specific chunks chunno",
    "1 minute se 30 minute tak chunk size",
    "Download History - sab files ek jagah",
    "Folder directly kholo explorer mein",
    "Professional dark UI - zero dependencies"
)
$aCard.Controls.Add((MakeLabel "FEATURES" 16 12 200 14 $F.Tiny $c.Muted))
for($i=0;$i-lt$feats.Count;$i++){
    $dot=MakeLabel "*" 16 (36+$i*34) 16 20 $F.Small $c.Accent
    $fl=MakeLabel $feats[$i] 36 (36+$i*34) 590 20 $F.Normal $c.FG
    $aCard.Controls.Add($dot); $aCard.Controls.Add($fl)
}
$pgAbt.Controls.Add($aCard)
$cont.Controls.Add($pgAbt)

# ═══════════ PAGE SWITCHING ══════════════════════════════
$allPages=@($pgDL,$pgIV,$pgHist,$pgAbt)
function Switch-Page($idx){
    for($i=0;$i-lt$allPages.Count;$i++){
        $allPages[$i].Visible=($i-eq$idx)
        if($i-eq$idx){
            $navBtns[$i].BackColor=[System.Drawing.Color]::FromArgb(28,10,10)
            $navBtns[$i].ForeColor=$c.Accent
        } else {
            $navBtns[$i].BackColor=[System.Drawing.Color]::FromArgb(9,9,14)
            $navBtns[$i].ForeColor=$c.Muted
        }
    }
}
Switch-Page 0
for($i=0;$i-lt$navBtns.Count;$i++){
    $idx=$i
    $navBtns[$i].Add_Click({ Switch-Page $idx }.GetNewClosure())
}

# ═══════════ TOOL INSTALL ════════════════════════════════
function Download-File($url,$dest){
    $wc=New-Object System.Net.WebClient
    $wc.Headers.Add("User-Agent","Mozilla/5.0")
    $wc.DownloadFile($url,$dest)
}

function Ensure-Tools($log){
    if(-not(Test-Path $YTDLP)){
        &$log "yt-dlp download ho raha hai..."
        Download-File "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" $YTDLP
        &$log "yt-dlp ready!"
    }
    if(-not(Test-Path $FFMPEG)){
        &$log "ffmpeg download ho raha hai - 50MB - sirf ek baar..."
        $zip="$TOOLS\ff.zip"
        Download-File "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" $zip
        &$log "ffmpeg extract ho raha hai..."
        Expand-Archive -Path $zip -DestinationPath $TOOLS -Force
        $ff=Get-ChildItem $TOOLS -Recurse -Filter "ffmpeg.exe"|Select-Object -First 1
        $fp=Get-ChildItem $TOOLS -Recurse -Filter "ffprobe.exe"|Select-Object -First 1
        Copy-Item $ff.FullName $FFMPEG -Force
        Copy-Item $fp.FullName $FFPROBE -Force
        Remove-Item $zip -Force
        &$log "ffmpeg ready!"
    }
}

# ═══════════ STATE ═══════════════════════════════════════
$script:videoInfo   = $null
$script:allIntervals= @()
$script:dlChunks    = @()
$script:folderPath  = ""
$script:running     = $false

function UI($action){ $form.Invoke([Action]$action) }

function AddLog($msg){
    UI { $logBox.AppendText("> $msg`n"); $logBox.ScrollToCaret() }
}
function SetProg($pct,$label){
    UI {
        $progBar.Value=[Math]::Min([Math]::Max($pct,0),100)
        $pctLbl.Text="$pct%"
        $phaseLbl.Text=$label
    }
}
function AddHistItem($idx,$interval,$fname,$sizeMB){
    UI {
        $itemTxt="  " + $idx.ToString()
        $item=New-Object System.Windows.Forms.ListViewItem -ArgumentList $itemTxt
        $item.SubItems.Add($interval)|Out-Null
        $item.SubItems.Add($fname)|Out-Null
        $item.SubItems.Add("${sizeMB} MB")|Out-Null
        $item.ForeColor=$c.FG
        $histList.Items.Add($item)|Out-Null
        $histCountLbl.Text="$($histList.Items.Count) files"
    }
}

# Build interval map from chunk info
function Build-Intervals($duration,$chunkSec){
    $total=[Math]::Ceiling($duration/$chunkSec)
    $list=@()
    for($i=0;$i-lt$total;$i++){
        $s=$i*$chunkSec
        $e=[Math]::Min(($i+1)*$chunkSec,$duration)
        $sM=[int][Math]::Floor($s/60); $sS=[int]($s%60)
        $eM=[int][Math]::Floor($e/60); $eS=[int]($e%60)
        $label="Part {0:D2}  >>  {1:D2}:{2:D2}  to  {3:D2}:{4:D2}" -f ($i+1),$sM,$sS,$eM,$eS
        $list+=@{Index=$i+1;Start=$s;End=$e;Label=$label;SM=$sM;SS=$sS;EM=$eM;ES=$eS}
    }
    return $list
}

function Download-Chunk($interval,$tmpFile,$dlDir){
    $fname="part_{0:D2}_{1:D2}m{2:D2}s_to_{3:D2}m{4:D2}s.mp4" -f $interval.Index,$interval.SM,$interval.SS,$interval.EM,$interval.ES
    $out="$dlDir\$fname"
    &$FFMPEG -y -ss $interval.Start -i $tmpFile -t ($interval.End-$interval.Start) -c copy $out 2>&1|Out-Null
    $sizeMB=0
    if(Test-Path $out){ $sizeMB=[Math]::Round((Get-Item $out).Length/1MB,1) }
    return @{Name=$fname;Path=$out;SizeMB=$sizeMB}
}

# ═══════════ FETCH VIDEO INFO ════════════════════════════
$btnFetch.Add_Click({
    if($script:running){ return }
    $url=$urlBox.Text.Trim()
    if($url-eq"https://www.youtube.com/watch?v=..."-or$url-eq""){
        [System.Windows.Forms.MessageBox]::Show("URL dalna zaroori hai!","Khaali URL","OK","Warning")|Out-Null
        return
    }
    $script:running=$true
    $btnFetch.Enabled=$false; $btnStart.Enabled=$false
    $c2.Visible=$false; $c3.Visible=$true
    $logBox.Clear(); SetProg 0 "Video info le raha hoon..."

    $t=[System.Threading.Thread]::new({
        try{
            Ensure-Tools { param($m) AddLog $m }
            AddLog "Video fetch ho rahi hai..."
            $json=&$YTDLP --dump-json --no-playlist $url 2>&1
            $info=$json|ConvertFrom-Json
            $script:videoInfo=$info
            $dur=$info.duration
            $chunkMap=@{0=1;1=2;2=3;3=5;4=10;5=15;6=20;7=30}
            $chunkMin=$chunkMap[$chunkCombo.SelectedIndex]
            $chunkSec=$chunkMin*60
            $intervals=Build-Intervals $dur $chunkSec
            $script:allIntervals=$intervals

            $dM=[int][Math]::Floor($dur/60); $dS=[int]($dur%60)
            $estMB=[Math]::Round($dur/60*8,0)

            UI {
                $vidTitleLbl.Text=$info.title
                $vidMetaLbl.Text="Duration: ${dM}m ${dS}s   |   Chunks: $($intervals.Count)   |   Est. Size: approx ${estMB} MB"
                $c2.Visible=$true
                $btnStart.Enabled=$true
                $btnDlSelected.Enabled=$true

                # Populate interval checklist
                $ivChecklist.Items.Clear()
                foreach($iv in $intervals){
                    $ivChecklist.Items.Add($iv.Label,$true)|Out-Null
                }
                $ivSelLbl.Text="$($intervals.Count) intervals selected"
            }
            SetProg 100 "Video info ready!"
            AddLog "Title: $($info.title)"
            AddLog "Duration: ${dM}m ${dS}s - $($intervals.Count) chunks of ${chunkMin}min"
        } catch {
            AddLog "Error: $_"
            SetProg 0 "Error hua!"
        } finally {
            $script:running=$false
            UI { $btnFetch.Enabled=$true }
        }
    })
    $t.IsBackground=$true; $t.Start()
})

# Update checklist count
$ivChecklist.Add_ItemCheck({
    Start-Sleep -Milliseconds 50
    UI { $ivSelLbl.Text="$($ivChecklist.CheckedItems.Count) intervals selected" }
})

$btnSelAll.Add_Click({
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){ $ivChecklist.SetItemChecked($i,$true) }
    $ivSelLbl.Text="$($ivChecklist.Items.Count) intervals selected"
})
$btnSelNone.Add_Click({
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){ $ivChecklist.SetItemChecked($i,$false) }
    $ivSelLbl.Text="0 intervals selected"
})

# ═══════════ CORE DOWNLOAD FUNCTION ══════════════════════
function Start-DownloadJob($selectedIndices){
    if($script:running){ return }
    if(-not $script:videoInfo){
        [System.Windows.Forms.MessageBox]::Show("Pehle 'Fetch Video Info' click karo!","Info nahi hai","OK","Warning")|Out-Null
        return
    }
    $script:running=$true
    $btnStart.Enabled=$false; $btnFetch.Enabled=$false; $btnDlSelected.Enabled=$false
    Switch-Page 0
    $c3.Visible=$true; $logBox.Clear(); SetProg 0 "Shuru ho raha hai..."

    $capturedInfo=$script:videoInfo
    $capturedIntervals=$script:allIntervals
    $capturedQual=0
    UI { $capturedQual=$qualCombo.SelectedIndex }
    $capturedSelected=$selectedIndices

    $t=[System.Threading.Thread]::new({
        try{
            $url=$capturedInfo.webpage_url
            if(-not $url){ $url=$capturedInfo.original_url }

            $illegalChars = "[\\/:*?`"<>|]"
            $safeTitle=($capturedInfo.title -replace $illegalChars,'') -replace '\s+','_'
            if($safeTitle.Length -gt 50){ $safeTitle=$safeTitle.Substring(0,50) }
            $myDocs=[Environment]::GetFolderPath("MyDocuments")
            $dlDir=$myDocs + "\YouTube_Chunks\" + $safeTitle
            New-Item -ItemType Directory -Force -Path $dlDir|Out-Null
            $script:folderPath=$dlDir

            $fmtMap=@{0="bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best";1="bestvideo[height<=720][ext=mp4]+bestaudio[ext=m4a]/best[height<=720][ext=mp4]/best";2="bestvideo[height<=480][ext=mp4]+bestaudio[ext=m4a]/best[height<=480][ext=mp4]/best";3="bestvideo[height<=360][ext=mp4]+bestaudio[ext=m4a]/best[height<=360][ext=mp4]/best";4="bestaudio[ext=m4a]/bestaudio"}
            $fmt=$fmtMap[$capturedQual]

            SetProg 5 "Video download ho rahi hai..."
            AddLog "Full video download ho rahi hai..."
            $tmpFile="$dlDir\_temp_full.mp4"
            &$YTDLP -f $fmt --merge-output-format mp4 -o $tmpFile --no-playlist --newline $url 2>&1 | ForEach-Object {
                $line = "$_"
                if($line -match "(\d+\.?\d*)%"){
                    $pct = [int]([double]$Matches[1] / 2)
                    SetProg $pct "Download: $($Matches[1])%"
                }
            }

            if(-not(Test-Path $tmpFile)){
                AddLog "Download fail hua!"; SetProg 0 "Error!"; return
            }

            # Filter intervals to download
            $toDownload=if($capturedSelected){ $capturedIntervals|Where-Object{$capturedSelected -contains ($_.Index-1)} }else{ $capturedIntervals }
            $tot=$toDownload.Count
            AddLog "$tot chunks cut honge..."
            SetProg 50 "Chunks ban rahe hain..."

            $done=0
            foreach($iv in $toDownload){
                AddLog "Part $($iv.Index): $($iv.Label.Trim())..."
                $r=Download-Chunk $iv $tmpFile $dlDir
                $done++
                $pct=50+[int]($done/$tot*50)
                SetProg $pct "Part $done/$tot - $($iv.Label.Trim())"
                if(Test-Path $r.Path){
                    $ivLabel=("{0:D2}:{1:D2}" -f $iv.SM,$iv.SS) + " to " + ("{0:D2}:{1:D2}" -f $iv.EM,$iv.ES)
                    AddHistItem $iv.Index $ivLabel $r.Name $r.SizeMB
                    AddLog "  OK - $($r.SizeMB) MB"
                }
            }

            Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue
            SetProg 100 "Tayar! $tot chunks complete."
            AddLog "Sab chunks ban gaye! Folder: $dlDir"
            UI { $btnOpenFolder.Visible=$true }
        } catch {
            AddLog "Error: $_"; SetProg 0 "Error hua!"
        } finally {
            $script:running=$false
            UI { $btnStart.Enabled=$true; $btnFetch.Enabled=$true; $btnDlSelected.Enabled=$true }
        }
    })
    $t.IsBackground=$true; $t.Start()
}

# Start all button
$btnStart.Add_Click({ Start-DownloadJob $null })

# Download selected intervals
$btnDlSelected.Add_Click({
    $sel=@()
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){
        if($ivChecklist.GetItemChecked($i)){ $sel+=$i }
    }
    if($sel.Count-eq0){
        [System.Windows.Forms.MessageBox]::Show("Kam az kam ek interval select karo!","Koi selection nahi","OK","Warning")|Out-Null
        return
    }
    Start-DownloadJob $sel
})

# History folder button
$btnOpenFolder.Add_Click({
    if($script:folderPath){ Start-Process explorer $script:folderPath }
})

$histList.Add_DoubleClick({
    $item=$histList.SelectedItems
    if($item.Count -gt 0){
        $fname=$item[0].SubItems[2].Text
        $fp="$($script:folderPath)\$fname"
        if(Test-Path $fp){ Start-Process $fp }
    }
})

# Form resize
$form.Add_Resize({ $bar.Width=$form.Width })

[System.Windows.Forms.Application]::Run($form)
