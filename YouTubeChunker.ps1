Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$TOOLS   = "$PSScriptRoot\tools"
$YTDLP   = "$TOOLS\yt-dlp.exe"
$FFMPEG  = "$TOOLS\ffmpeg.exe"
$FFPROBE = "$TOOLS\ffprobe.exe"
New-Item -ItemType Directory -Force -Path $TOOLS | Out-Null

# COLORS - Modern dark theme
$c = @{
    BG       = [System.Drawing.Color]::FromArgb(10,10,15)
    Nav      = [System.Drawing.Color]::FromArgb(14,14,20)
    Surface  = [System.Drawing.Color]::FromArgb(20,20,30)
    Surface2 = [System.Drawing.Color]::FromArgb(26,26,38)
    Surface3 = [System.Drawing.Color]::FromArgb(32,32,48)
    Border   = [System.Drawing.Color]::FromArgb(45,45,65)
    BorderHi = [System.Drawing.Color]::FromArgb(80,80,120)
    Accent   = [System.Drawing.Color]::FromArgb(99,102,241)
    AccentDk = [System.Drawing.Color]::FromArgb(67,70,200)
    AccentLt = [System.Drawing.Color]::FromArgb(129,140,248)
    Green    = [System.Drawing.Color]::FromArgb(16,185,129)
    GreenDk  = [System.Drawing.Color]::FromArgb(5,140,95)
    Red      = [System.Drawing.Color]::FromArgb(239,68,68)
    Yellow   = [System.Drawing.Color]::FromArgb(245,158,11)
    FG       = [System.Drawing.Color]::FromArgb(236,236,250)
    FG2      = [System.Drawing.Color]::FromArgb(180,180,210)
    Muted    = [System.Drawing.Color]::FromArgb(100,100,140)
    Muted2   = [System.Drawing.Color]::FromArgb(65,65,95)
    White    = [System.Drawing.Color]::White
    HDR      = [System.Drawing.Color]::FromArgb(8,8,12)
}

# FONTS
$F = @{
    Tiny    = New-Object System.Drawing.Font("Segoe UI", 8)
    Small   = New-Object System.Drawing.Font("Segoe UI", 9)
    Normal  = New-Object System.Drawing.Font("Segoe UI", 10)
    Medium  = New-Object System.Drawing.Font("Segoe UI", 11)
    Large   = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
    Title   = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    H1      = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
    SmBold  = New-Object System.Drawing.Font("Segoe UI",  9, [System.Drawing.FontStyle]::Bold)
    MdBold  = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    Mono    = New-Object System.Drawing.Font("Consolas",  9)
}

# HELPERS
function Lbl($txt,$x,$y,$w,$h,$font=$F.Normal,$fg=$c.FG,$bg=[System.Drawing.Color]::Transparent){
    $l=New-Object System.Windows.Forms.Label
    $l.Text=$txt; $l.Location=New-Object System.Drawing.Point($x,$y)
    $l.Size=New-Object System.Drawing.Size($w,$h)
    $l.Font=$font; $l.ForeColor=$fg; $l.BackColor=$bg; $l.AutoSize=$false
    return $l
}

function Pnl($x,$y,$w,$h,$bg=$c.Surface){
    $p=New-Object System.Windows.Forms.Panel
    $p.Location=New-Object System.Drawing.Point($x,$y)
    $p.Size=New-Object System.Drawing.Size($w,$h)
    $p.BackColor=$bg; return $p
}

function Btn($txt,$x,$y,$w,$h,$fg=$c.White,$bg=$c.Accent,$font=$F.SmBold){
    $b=New-Object System.Windows.Forms.Button
    $b.Text=$txt; $b.Location=New-Object System.Drawing.Point($x,$y)
    $b.Size=New-Object System.Drawing.Size($w,$h)
    $b.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize=0
    $b.FlatAppearance.MouseOverBackColor=$c.AccentDk
    $b.BackColor=$bg; $b.ForeColor=$fg; $b.Font=$font
    $b.Cursor=[System.Windows.Forms.Cursors]::Hand; return $b
}

function TxtBox($x,$y,$w,$h,$hint=""){
    $t=New-Object System.Windows.Forms.TextBox
    $t.Location=New-Object System.Drawing.Point($x,$y)
    $t.Size=New-Object System.Drawing.Size($w,$h)
    $t.BackColor=$c.Surface3; $t.ForeColor=$c.Muted
    $t.Font=$F.Normal; $t.BorderStyle=[System.Windows.Forms.BorderStyle]::None
    if($hint){ $t.Text=$hint }
    $t.Add_Enter({ if($this.ForeColor -eq $c.Muted){ $this.Text=""; $this.ForeColor=$c.FG } })
    $t.Add_Leave({ if($this.Text -eq ""){ $this.Text=$hint; $this.ForeColor=$c.Muted } })
    return $t
}

function Combo($x,$y,$w,$h,$items){
    $cb=New-Object System.Windows.Forms.ComboBox
    $cb.Location=New-Object System.Drawing.Point($x,$y)
    $cb.Size=New-Object System.Drawing.Size($w,$h)
    $cb.BackColor=$c.Surface3; $cb.ForeColor=$c.FG; $cb.Font=$F.Normal
    $cb.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $cb.DropDownStyle=[System.Windows.Forms.ComboBoxStyle]::DropDownList
    $items | ForEach-Object { $cb.Items.Add($_)|Out-Null }
    return $cb
}

# Card with border effect
function Card($x,$y,$w,$h){
    $border=Pnl $x $y $w $h $c.Border
    $inner=Pnl 1 1 ($w-2) ($h-2) $c.Surface
    $border.Controls.Add($inner)
    return $border,$inner
}

# ════════════════ MAIN FORM ══════════════════════════════════
$form=New-Object System.Windows.Forms.Form
$form.Text="YouTube Chunk Downloader"
$form.Size=New-Object System.Drawing.Size(960,680)
$form.MinimumSize=New-Object System.Drawing.Size(960,680)
$form.BackColor=$c.BG
$form.ForeColor=$c.FG
$form.Font=$F.Normal
$form.StartPosition=[System.Windows.Forms.FormStartPosition]::CenterScreen
$form.FormBorderStyle=[System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox=$false

# Top gradient bar (3px accent stripe)
$topBar=Pnl 0 0 960 3 $c.Accent
$form.Controls.Add($topBar)

# ── HEADER ───────────────────────────────────────────────────
$hdr=Pnl 0 3 960 64 $c.HDR
$form.Controls.Add($hdr)

$hdrAccent=Pnl 0 0 4 64 $c.Accent
$hdr.Controls.Add($hdrAccent)

$hdr.Controls.Add((Lbl "  YT Chunk Downloader" 12 8 420 30 $F.Title $c.FG))
$hdr.Controls.Add((Lbl "  Professional YouTube Video Splitter" 12 38 420 20 $F.Small $c.Muted))

$hdr.Controls.Add((Lbl "v5.0  |  Windows Native" 700 24 240 18 $F.Tiny $c.Muted2))

$hdrLine=Pnl 0 63 960 1 $c.Border
$form.Controls.Add($hdrLine)

# ── SIDEBAR ──────────────────────────────────────────────────
$side=Pnl 0 67 200 613 $c.Nav
$form.Controls.Add($side)

$sideRight=Pnl 199 67 1 613 $c.Border
$form.Controls.Add($sideRight)

# Nav section label
$side.Controls.Add((Lbl "  MENU" 0 20 200 16 $F.Tiny $c.Muted2))

# Nav items: label, icon-char
$navData=@(
    @{L="  Download";  Sub="Fetch & download video"},
    @{L="  Intervals"; Sub="Choose specific chunks"},
    @{L="  History";   Sub="Downloaded files"},
    @{L="  About";     Sub="App information"}
)
$navBtns=@()
for($i=0;$i-lt$navData.Count;$i++){
    $nd=$navData[$i]
    $nb=New-Object System.Windows.Forms.Button
    $nb.Text=$nd.L
    $nb.Location=New-Object System.Drawing.Point(0,(44+$i*58))
    $nb.Size=New-Object System.Drawing.Size(199,56)
    $nb.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $nb.FlatAppearance.BorderSize=0
    $nb.FlatAppearance.MouseOverBackColor=[System.Drawing.Color]::FromArgb(25,25,38)
    $nb.BackColor=$c.Nav
    $nb.ForeColor=$c.Muted
    $nb.Font=$F.MdBold
    $nb.TextAlign=[System.Drawing.ContentAlignment]::MiddleLeft
    $nb.Padding=New-Object System.Windows.Forms.Padding(16,0,0,10)
    $nb.Cursor=[System.Windows.Forms.Cursors]::Hand
    # subtitle label
    $sub=Lbl $nd.Sub 56 (44+$i*58+30) 150 14 $F.Tiny $c.Muted2
    $sub.BackColor=$c.Nav
    $navBtns+=$nb
    $side.Controls.Add($nb)
    $side.Controls.Add($sub)
}

# Version badge at bottom of sidebar
$verPanel=Pnl 10 580 180 24 $c.Surface3
$verPanel.Controls.Add((Lbl "  v5.0 Pro" 0 4 180 16 $F.Tiny $c.Muted))
$side.Controls.Add($verPanel)

# ── CONTENT AREA ─────────────────────────────────────────────
$cont=Pnl 200 67 760 613 $c.BG
$form.Controls.Add($cont)

# STATUS BAR
$statusBar=Pnl 0 638 960 42 $c.HDR
$statusBarTop=Pnl 0 0 960 1 $c.Border
$statusBar.Controls.Add($statusBarTop)
$statusLbl=Lbl "  Ready" 0 12 600 20 $F.Small $c.Muted
$statusBar.Controls.Add($statusLbl)
$statusRt=Lbl "Documents\YouTube_Chunks" 560 12 380 20 $F.Tiny $c.Muted2
$statusRt.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$statusBar.Controls.Add($statusRt)
$form.Controls.Add($statusBar)

# ════════════ PAGE: DOWNLOAD ══════════════════════════════════
$pgDL=Pnl 0 0 760 613 $c.BG

# Page header
$pgDL.Controls.Add((Lbl "Download" 28 24 400 32 $F.Title $c.FG))
$pgDL.Controls.Add((Lbl "YouTube link paste karo, chunk size chunno, download karo" 28 58 680 18 $F.Small $c.Muted))

$dlDivider=Pnl 28 82 700 1 $c.Border
$pgDL.Controls.Add($dlDivider)

# ── URL CARD ─────────────────────────────────────────────────
$urlBorder,$urlInner=Card 28 96 700 130
$pgDL.Controls.Add($urlBorder)

$urlInner.Controls.Add((Lbl "  VIDEO URL" 16 14 200 14 $F.Tiny $c.Muted))

$urlWrap=Pnl 16 34 666 36 $c.Surface3
$urlInner.Controls.Add($urlWrap)
$urlBox=TxtBox 10 8 646 22 "https://www.youtube.com/watch?v=..."
$urlWrap.Controls.Add($urlBox)

$urlInner.Controls.Add((Lbl "  CHUNK SIZE" 16 82 100 14 $F.Tiny $c.Muted))
$chunkCombo=Combo 120 78 160 28 @("1 Minute","2 Minutes","3 Minutes","5 Minutes","10 Minutes","15 Minutes","20 Minutes","30 Minutes")
$chunkCombo.SelectedIndex=3
$urlInner.Controls.Add($chunkCombo)

$urlInner.Controls.Add((Lbl "  QUALITY" 310 82 80 14 $F.Tiny $c.Muted))
$qualCombo=Combo 400 78 160 28 @("Best Quality","720p HD","480p","360p","Audio Only")
$qualCombo.SelectedIndex=0
$urlInner.Controls.Add($qualCombo)

# ── BUTTON ROW ───────────────────────────────────────────────
$btnFetch=Btn "  Fetch Info" 28 238 160 42 $c.White $c.Accent $F.MdBold
$btnFetch.FlatAppearance.MouseOverBackColor=$c.AccentDk
$pgDL.Controls.Add($btnFetch)

$btnStart=Btn "  Start Download" 200 238 180 42 $c.White $c.Green $F.MdBold
$btnStart.FlatAppearance.MouseOverBackColor=$c.GreenDk
$btnStart.Enabled=$false
$pgDL.Controls.Add($btnStart)

# ── VIDEO INFO CARD ──────────────────────────────────────────
$infoBorder,$infoInner=Card 28 294 700 72
$infoBorder.Visible=$false
$pgDL.Controls.Add($infoBorder)

$vidTitleLbl=Lbl "..." 16 12 580 20 $F.MdBold $c.FG
$infoInner.Controls.Add($vidTitleLbl)
$vidMetaLbl=Lbl "Duration: -   |   Chunks: -   |   Est. Size: -" 16 36 660 18 $F.Small $c.Muted
$infoInner.Controls.Add($vidMetaLbl)

# ── PROGRESS CARD ────────────────────────────────────────────
$progBorder,$progInner=Card 28 294 700 280
$progBorder.Visible=$false
$pgDL.Controls.Add($progBorder)

$progInner.Controls.Add((Lbl "  PROGRESS" 16 14 200 14 $F.Tiny $c.Muted))
$phaseLbl=Lbl "Tayar ho raha hai..." 16 34 540 18 $F.Normal $c.FG
$progInner.Controls.Add($phaseLbl)
$pctLbl=Lbl "0%" 610 30 60 24 $F.Large $c.AccentLt
$pctLbl.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$progInner.Controls.Add($pctLbl)

$progTrack=Pnl 16 58 646 6 $c.Surface3
$progFill=Pnl 0 0 0 6 $c.Accent
$progTrack.Controls.Add($progFill)
$progInner.Controls.Add($progTrack)

$progInner.Controls.Add((Lbl "  CONSOLE OUTPUT" 16 76 200 14 $F.Tiny $c.Muted))
$logBox=New-Object System.Windows.Forms.RichTextBox
$logBox.Location=New-Object System.Drawing.Point(16,96)
$logBox.Size=New-Object System.Drawing.Size(646,160)
$logBox.BackColor=[System.Drawing.Color]::FromArgb(8,8,12)
$logBox.ForeColor=[System.Drawing.Color]::FromArgb(80,180,120)
$logBox.Font=$F.Mono
$logBox.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$logBox.ReadOnly=$true; $logBox.ScrollBars="Vertical"
$progInner.Controls.Add($logBox)

$cont.Controls.Add($pgDL)

# ════════════ PAGE: INTERVALS ═════════════════════════════════
$pgIV=Pnl 0 0 760 613 $c.BG
$pgIV.Visible=$false
$pgIV.Controls.Add((Lbl "Interval Selector" 28 24 500 32 $F.Title $c.FG))
$pgIV.Controls.Add((Lbl "Specific chunks chunno - sirf wahi download honge" 28 58 680 18 $F.Small $c.Muted))
$pgIV.Controls.Add((Pnl 28 82 700 1 $c.Border))

$ivBorder,$ivInner=Card 28 96 700 490
$pgIV.Controls.Add($ivBorder)

$ivInner.Controls.Add((Lbl "  SELECT INTERVALS" 16 14 300 14 $F.Tiny $c.Muted))

$btnSelAll=Btn "Select All" 460 8 100 28 $c.FG2 $c.Surface3 $F.Small
$btnSelAll.FlatAppearance.MouseOverBackColor=$c.Surface2
$btnSelNone=Btn "Clear All" 568 8 100 28 $c.FG2 $c.Surface3 $F.Small
$btnSelNone.FlatAppearance.MouseOverBackColor=$c.Surface2
$ivInner.Controls.Add($btnSelAll); $ivInner.Controls.Add($btnSelNone)

$ivChecklist=New-Object System.Windows.Forms.CheckedListBox
$ivChecklist.Location=New-Object System.Drawing.Point(16,40)
$ivChecklist.Size=New-Object System.Drawing.Size(666,380)
$ivChecklist.BackColor=$c.Surface2
$ivChecklist.ForeColor=$c.FG
$ivChecklist.Font=$F.Mono
$ivChecklist.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$ivChecklist.CheckOnClick=$true
$ivInner.Controls.Add($ivChecklist)

$ivSelLbl=Lbl "0 intervals selected" 16 428 300 20 $F.Small $c.Muted
$ivInner.Controls.Add($ivSelLbl)
$btnDlSelected=Btn "  Download Selected" 440 424 230 36 $c.White $c.Accent $F.SmBold
$btnDlSelected.FlatAppearance.MouseOverBackColor=$c.AccentDk
$btnDlSelected.Enabled=$false
$ivInner.Controls.Add($btnDlSelected)

$cont.Controls.Add($pgIV)

# ════════════ PAGE: HISTORY ═══════════════════════════════════
$pgHist=Pnl 0 0 760 613 $c.BG
$pgHist.Visible=$false
$pgHist.Controls.Add((Lbl "Download History" 28 24 500 32 $F.Title $c.FG))
$pgHist.Controls.Add((Lbl "Is session mein download kiye gaye sab chunks" 28 58 680 18 $F.Small $c.Muted))
$pgHist.Controls.Add((Pnl 28 82 700 1 $c.Border))

$hstBorder,$hstInner=Card 28 96 700 490
$pgHist.Controls.Add($hstBorder)

$hstInner.Controls.Add((Lbl "  DOWNLOADED FILES" 16 14 300 14 $F.Tiny $c.Muted))
$histCountLbl=Lbl "0 files" 580 12 90 16 $F.Tiny $c.Muted
$histCountLbl.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$hstInner.Controls.Add($histCountLbl)

$histList=New-Object System.Windows.Forms.ListView
$histList.Location=New-Object System.Drawing.Point(16,38)
$histList.Size=New-Object System.Drawing.Size(666,398)
$histList.BackColor=$c.Surface2
$histList.ForeColor=$c.FG
$histList.Font=$F.Small
$histList.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$histList.View=[System.Windows.Forms.View]::Details
$histList.FullRowSelect=$true
$histList.GridLines=$false
$histList.HeaderStyle=[System.Windows.Forms.ColumnHeaderStyle]::Nonclickable
[void]$histList.Columns.Add("#", 50)
[void]$histList.Columns.Add("Interval", 200)
[void]$histList.Columns.Add("File Name", 300)
[void]$histList.Columns.Add("Size", 80)
$hstInner.Controls.Add($histList)

$btnOpenFolder=Btn "  Open in Explorer" 16 444 180 36 $c.FG2 $c.Surface3 $F.SmBold
$btnOpenFolder.FlatAppearance.MouseOverBackColor=$c.Surface2
$btnOpenFolder.Visible=$false
$hstInner.Controls.Add($btnOpenFolder)

$cont.Controls.Add($pgHist)

# ════════════ PAGE: ABOUT ═════════════════════════════════════
$pgAbt=Pnl 0 0 760 613 $c.BG
$pgAbt.Visible=$false
$pgAbt.Controls.Add((Lbl "About" 28 24 400 32 $F.Title $c.FG))
$pgAbt.Controls.Add((Lbl "YouTube Chunk Downloader v5.0 Pro" 28 58 500 18 $F.Small $c.Muted))
$pgAbt.Controls.Add((Pnl 28 82 700 1 $c.Border))

$abtBorder,$abtInner=Card 28 96 700 460
$pgAbt.Controls.Add($abtBorder)

$abtInner.Controls.Add((Lbl "  HOW IT WORKS" 16 14 300 14 $F.Tiny $c.Muted))
$abtInner.Controls.Add((Lbl "1. YouTube link paste karo" 32 38 600 22 $F.Normal $c.FG))
$abtInner.Controls.Add((Lbl "2. Chunk size aur quality chunno" 32 64 600 22 $F.Normal $c.FG))
$abtInner.Controls.Add((Lbl "3. Fetch Video Info click karo" 32 90 600 22 $F.Normal $c.FG))
$abtInner.Controls.Add((Lbl "4. Start Download ya specific intervals chunno" 32 116 600 22 $F.Normal $c.FG))
$abtInner.Controls.Add((Lbl "5. Files Documents\YouTube_Chunks mein save honge" 32 142 600 22 $F.Normal $c.FG))

$abtInner.Controls.Add((Pnl 16 174 666 1 $c.Border))
$abtInner.Controls.Add((Lbl "  FEATURES" 16 184 300 14 $F.Tiny $c.Muted))

$feats=@(
    "Real Windows desktop app - koi browser ya internet nahi",
    "yt-dlp aur ffmpeg automatic download (pehli baar sirf)",
    "Real-time progress bar aur console log",
    "Interval Selector - apni marzi ke chunks chunno",
    "1 minute se 30 minute tak chunk size",
    "Download History - sab files ek jagah",
    "Explorer mein folder directly kholo",
    "Zero extra installation - sirf .bat run karo"
)
for($i=0;$i-lt$feats.Count;$i++){
    $dot=Lbl ">" 20 (208+$i*28) 16 20 $F.SmBold $c.Accent
    $fl=Lbl $feats[$i] 40 (208+$i*28) 620 20 $F.Small $c.FG2
    $abtInner.Controls.Add($dot); $abtInner.Controls.Add($fl)
}

$abtInner.Controls.Add((Pnl 16 440 666 1 $c.Border))
$abtInner.Controls.Add((Lbl "  Powered by yt-dlp + ffmpeg  |  No tracking  |  Completely free" 16 448 666 16 $F.Tiny $c.Muted2))


$cont.Controls.Add($pgAbt)

# ════════════ PAGE SWITCHING ══════════════════════════════════
$allPages=@($pgDL,$pgIV,$pgHist,$pgAbt)
function Switch-Page($idx){
    for($i=0;$i-lt$allPages.Count;$i++){
        $allPages[$i].Visible=($i-eq$idx)
        if($i-eq$idx){
            $navBtns[$i].BackColor=[System.Drawing.Color]::FromArgb(20,20,36)
            $navBtns[$i].ForeColor=$c.AccentLt
            $navBtns[$i].FlatAppearance.BorderSize=0
        } else {
            $navBtns[$i].BackColor=$c.Nav
            $navBtns[$i].ForeColor=$c.Muted
        }
    }
}
Switch-Page 0
for($i=0;$i-lt$navBtns.Count;$i++){
    $idx=$i
    $navBtns[$i].Add_Click({ Switch-Page $idx }.GetNewClosure())
}

# ════════════ TOOL INSTALL ════════════════════════════════════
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
        &$log "ffmpeg download ho raha hai (50MB, sirf ek baar)..."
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

# ════════════ STATE ═══════════════════════════════════════════
$script:videoInfo    = $null
$script:allIntervals = @()
$script:folderPath   = ""
$script:running      = $false

function AddLog($msg){
    $txt = "> $msg`n"
    $lb = $logBox
    [void]$form.BeginInvoke([Action]{ $lb.AppendText($txt); $lb.ScrollToCaret() }.GetNewClosure())
}

function SetProg($pct,$label){
    $safe=[Math]::Min([Math]::Max($pct,0),100)
    $fw=[int]($safe/100*646)
    $p=$pct; $l=$label
    $pf=$progFill; $pl=$pctLbl; $ph=$phaseLbl; $sl=$statusLbl
    [void]$form.BeginInvoke([Action]{
        $pf.Width=$fw
        $pl.Text="$p%"
        $ph.Text=$l
        $sl.Text="  $l"
    }.GetNewClosure())
}

function AddHistItem($idx,$interval,$fname,$sizeMB){
    $xi=$idx; $xiv=$interval; $xf=$fname; $xmb=$sizeMB
    $hl=$histList; $hc=$histCountLbl; $fg=$c.FG
    [void]$form.BeginInvoke([Action]{
        $it=New-Object System.Windows.Forms.ListViewItem -ArgumentList (" "+$xi.ToString())
        $it.SubItems.Add($xiv)|Out-Null
        $it.SubItems.Add($xf)|Out-Null
        $it.SubItems.Add("$xmb MB")|Out-Null
        $it.ForeColor=$fg
        $hl.Items.Add($it)|Out-Null
        $hc.Text="$($hl.Items.Count) files"
    }.GetNewClosure())
}

function Build-Intervals($duration,$chunkSec){
    $total=[Math]::Ceiling($duration/$chunkSec)
    $list=@()
    for($i=0;$i-lt$total;$i++){
        $s=$i*$chunkSec
        $e=[Math]::Min(($i+1)*$chunkSec,$duration)
        $sM=[int][Math]::Floor($s/60); $sS=[int]($s%60)
        $eM=[int][Math]::Floor($e/60); $eS=[int]($e%60)
        $label="Part {0:D2}  |  {1:D2}:{2:D2}  to  {3:D2}:{4:D2}" -f ($i+1),$sM,$sS,$eM,$eS
        $list+=@{Index=$i+1;Start=$s;End=$e;Label=$label;SM=$sM;SS=$sS;EM=$eM;ES=$eS}
    }
    return $list
}

function Download-Chunk($interval,$tmpFile,$dlDir,$ffmpegExe=$FFMPEG){
    $fname="part_{0:D2}_{1:D2}m{2:D2}s_to_{3:D2}m{4:D2}s.mp4" -f $interval.Index,$interval.SM,$interval.SS,$interval.EM,$interval.ES
    $out="$dlDir\$fname"
    &$ffmpegExe -y -ss $interval.Start -i $tmpFile -t ($interval.End-$interval.Start) -c copy $out 2>&1|Out-Null
    $sizeMB=0
    if(Test-Path $out){ $sizeMB=[Math]::Round((Get-Item $out).Length/1MB,1) }
    return @{Name=$fname;Path=$out;SizeMB=$sizeMB}
}

# ════════════ FETCH VIDEO INFO ════════════════════════════════
$btnFetch.Add_Click({
    if($script:running){ return }
    $fetchUrl=$urlBox.Text.Trim()
    if($fetchUrl-eq"https://www.youtube.com/watch?v=..."-or$fetchUrl-eq""){
        [System.Windows.Forms.MessageBox]::Show("Pehle YouTube URL dalo!","URL Missing","OK","Warning")|Out-Null
        return
    }
    $fetchChunkIdx=$chunkCombo.SelectedIndex
    $script:running=$true
    $btnFetch.Enabled=$false; $btnStart.Enabled=$false
    $infoBorder.Visible=$false; $progBorder.Visible=$true
    $logBox.Clear(); SetProg 0 "Shuru ho raha hai..."

    $xYTDLP=$YTDLP; $xFFMPEG=$FFMPEG; $xFFPROBE=$FFPROBE; $xTOOLS=$TOOLS
    $xForm=$form; $xVT=$vidTitleLbl; $xVM=$vidMetaLbl
    $xIB=$infoBorder; $xPB=$progBorder; $xBS=$btnStart; $xBD=$btnDlSelected
    $xICL=$ivChecklist; $xISL=$ivSelLbl; $xBF=$btnFetch; $xSL=$statusLbl

    $t=[System.Threading.Thread]::new({
        try{
            # Check / download tools
            if(-not(Test-Path $xYTDLP)){
                AddLog "yt-dlp download ho raha hai (pehli baar)..."
                SetProg 5 "yt-dlp download ho rahi hai..."
                $wc=New-Object System.Net.WebClient
                $wc.Headers.Add("User-Agent","Mozilla/5.0")
                $wc.DownloadFile("https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe",$xYTDLP)
                AddLog "yt-dlp ready!"
            }
            if(-not(Test-Path $xFFMPEG)){
                AddLog "ffmpeg download ho raha hai (~50MB, sirf ek baar)..."
                SetProg 10 "ffmpeg download ho rahi hai..."
                $wc2=New-Object System.Net.WebClient
                $wc2.Headers.Add("User-Agent","Mozilla/5.0")
                $zip="$xTOOLS\ff.zip"
                $wc2.DownloadFile("https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip",$zip)
                AddLog "ffmpeg extract ho raha hai..."
                Expand-Archive -Path $zip -DestinationPath $xTOOLS -Force
                $ff=Get-ChildItem $xTOOLS -Recurse -Filter "ffmpeg.exe"|Select-Object -First 1
                $fp=Get-ChildItem $xTOOLS -Recurse -Filter "ffprobe.exe"|Select-Object -First 1
                Copy-Item $ff.FullName $xFFMPEG -Force
                Copy-Item $fp.FullName $xFFPROBE -Force
                Remove-Item $zip -Force
                AddLog "ffmpeg ready!"
            }

            AddLog "Video info fetch ho rahi hai..."
            SetProg 20 "YouTube se video info le raha hoon..."
            $rawOut=&$xYTDLP --dump-json --no-playlist --no-warnings $fetchUrl 2>&1
            # Find the JSON line (starts with {)
            $jsonLine=$rawOut | Where-Object { "$_".TrimStart().StartsWith("{") } | Select-Object -Last 1
            if(-not $jsonLine){
                AddLog "yt-dlp output:"
                $rawOut | ForEach-Object { AddLog "  $_" }
                throw "Video info nahi mili. URL check karo."
            }
            $info=$jsonLine|ConvertFrom-Json
            $script:videoInfo=$info
            $dur=$info.duration
            $chunkMap=@{0=1;1=2;2=3;3=5;4=10;5=15;6=20;7=30}
            $chunkMin=$chunkMap[$fetchChunkIdx]
            $chunkSec=$chunkMin*60
            $intervals=Build-Intervals $dur $chunkSec
            $script:allIntervals=$intervals
            $dM=[int][Math]::Floor($dur/60); $dS=[int]($dur%60)
            $estMB=[Math]::Round($dur/60*8,0)

            $xt=$info.title
            $xmeta="Duration: ${dM}m ${dS}s   |   Chunks: $($intervals.Count)   |   Est: ~${estMB} MB"
            $xivs=$intervals; $xivlbl="$($intervals.Count) intervals selected"
            [void]$xForm.BeginInvoke([Action]{
                $xVT.Text=$xt; $xVM.Text=$xmeta
                $xIB.Visible=$true; $xPB.Visible=$true
                $xBS.Enabled=$true; $xBD.Enabled=$true
                $xICL.Items.Clear()
                foreach($iv in $xivs){ $xICL.Items.Add($iv.Label,$true)|Out-Null }
                $xISL.Text=$xivlbl
            }.GetNewClosure())
            SetProg 100 "Ready! Start Download click karo."
            AddLog "Title: $($info.title)"
            AddLog "Duration: ${dM}m ${dS}s  |  $($intervals.Count) chunks of ${chunkMin}min"
        } catch {
            AddLog "ERROR: $_"
            SetProg 0 "Error hua - console mein dekho"
        } finally {
            $script:running=$false
            [void]$xForm.BeginInvoke([Action]{ $xBF.Enabled=$true; $xSL.Text="  Ready" }.GetNewClosure())
        }
    })
    $t.IsBackground=$true; $t.Start()
})

$ivChecklist.Add_ItemCheck({
    Start-Sleep -Milliseconds 50
    $isl=$ivSelLbl; $icl=$ivChecklist
    [void]$form.BeginInvoke([Action]{ $isl.Text="$($icl.CheckedItems.Count) intervals selected" }.GetNewClosure())
})

$btnSelAll.Add_Click({
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){ $ivChecklist.SetItemChecked($i,$true) }
    $ivSelLbl.Text="$($ivChecklist.Items.Count) intervals selected"
})
$btnSelNone.Add_Click({
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){ $ivChecklist.SetItemChecked($i,$false) }
    $ivSelLbl.Text="0 intervals selected"
})

# ════════════ DOWNLOAD FUNCTION ═══════════════════════════════
function Start-DownloadJob($selectedIndices){
    if($script:running){ return }
    if(-not $script:videoInfo){
        [System.Windows.Forms.MessageBox]::Show("Pehle 'Fetch Info' click karo!","Info nahi hai","OK","Warning")|Out-Null
        return
    }
    $script:running=$true
    $btnStart.Enabled=$false; $btnFetch.Enabled=$false; $btnDlSelected.Enabled=$false
    Switch-Page 0
    $progBorder.Visible=$true; $logBox.Clear(); SetProg 0 "Shuru ho raha hai..."

    $capturedInfo=$script:videoInfo
    $capturedIntervals=$script:allIntervals
    $capturedQual=$qualCombo.SelectedIndex
    $capturedSelected=$selectedIndices
    $xYTDLP2=$YTDLP; $xFFMPEG2=$FFMPEG; $xForm2=$form
    $xBOF=$btnOpenFolder; $xSL2=$statusLbl
    $xBS2=$btnStart; $xBF2=$btnFetch; $xBD2=$btnDlSelected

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

            $fmtMap=@{
                0="bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best"
                1="bestvideo[height<=720][ext=mp4]+bestaudio[ext=m4a]/best[height<=720][ext=mp4]/best"
                2="bestvideo[height<=480][ext=mp4]+bestaudio[ext=m4a]/best[height<=480][ext=mp4]/best"
                3="bestvideo[height<=360][ext=mp4]+bestaudio[ext=m4a]/best[height<=360][ext=mp4]/best"
                4="bestaudio[ext=m4a]/bestaudio"
            }
            $fmt=$fmtMap[$capturedQual]

            SetProg 5 "Video download ho rahi hai..."
            AddLog "Full video download ho rahi hai..."
            $tmpFile="$dlDir\_temp_full.mp4"
            &$xYTDLP2 -f $fmt --merge-output-format mp4 -o $tmpFile --no-playlist --newline $url 2>&1 | ForEach-Object {
                $line="$_"
                if($line -match "(\d+\.?\d*)%"){
                    $pct=[int]([double]$Matches[1]/2)
                    SetProg $pct "Downloading: $($Matches[1])%"
                }
            }

            if(-not(Test-Path $tmpFile)){
                AddLog "Download fail hua!"; SetProg 0 "Error!"; return
            }

            $toDownload=if($capturedSelected){
                $capturedIntervals|Where-Object{$capturedSelected -contains ($_.Index-1)}
            } else {
                $capturedIntervals
            }
            $tot=$toDownload.Count
            AddLog "$tot chunks cut honge..."
            SetProg 50 "Chunks ban rahe hain..."

            $done=0
            foreach($iv in $toDownload){
                AddLog "Part $($iv.Index): cutting..."
                $r=Download-Chunk $iv $tmpFile $dlDir $xFFMPEG2
                $done++
                $pct=50+[int]($done/$tot*50)
                SetProg $pct "Part $done of $tot complete"
                if(Test-Path $r.Path){
                    $ivLabel=("{0:D2}:{1:D2}" -f $iv.SM,$iv.SS) + " to " + ("{0:D2}:{1:D2}" -f $iv.EM,$iv.ES)
                    AddHistItem $iv.Index $ivLabel $r.Name $r.SizeMB
                    AddLog "  OK: $($r.Name) ($($r.SizeMB) MB)"
                }
            }

            Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue
            SetProg 100 "Complete! $tot chunks ready."
            AddLog "Sab chunks ban gaye!"
            AddLog "Folder: $dlDir"
            $bof=$xBOF; $sl=$xSL2; $xt=$tot
            [void]$xForm2.BeginInvoke([Action]{ $bof.Visible=$true; $sl.Text="  Complete - $xt chunks downloaded" }.GetNewClosure())
        } catch {
            AddLog "Error: $_"; SetProg 0 "Error hua!"
        } finally {
            $script:running=$false
            [void]$xForm2.BeginInvoke([Action]{ $xBS2.Enabled=$true; $xBF2.Enabled=$true; $xBD2.Enabled=$true }.GetNewClosure())
        }
    })
    $t.IsBackground=$true; $t.Start()
}

$btnStart.Add_Click({ Start-DownloadJob $null })

$btnDlSelected.Add_Click({
    $sel=@()
    for($i=0;$i-lt$ivChecklist.Items.Count;$i++){
        if($ivChecklist.GetItemChecked($i)){ $sel+=$i }
    }
    if($sel.Count -eq 0){
        [System.Windows.Forms.MessageBox]::Show("Kam az kam ek interval select karo!","Koi selection nahi","OK","Warning")|Out-Null
        return
    }
    Start-DownloadJob $sel
})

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

[System.Windows.Forms.Application]::Run($form)
