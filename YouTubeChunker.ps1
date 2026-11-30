Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$TOOLS = "$PSScriptRoot\tools"
$YTDLP = "$TOOLS\yt-dlp.exe"
$FFMPEG = "$TOOLS\ffmpeg.exe"
$FFPROBE = "$TOOLS\ffprobe.exe"
New-Item -ItemType Directory -Force -Path $TOOLS | Out-Null

# ── COLORS ──────────────────────────────────────────────
$BG       = [System.Drawing.Color]::FromArgb(15,15,19)
$SURFACE  = [System.Drawing.Color]::FromArgb(26,26,36)
$SURFACE2 = [System.Drawing.Color]::FromArgb(34,34,47)
$BORDER   = [System.Drawing.Color]::FromArgb(42,42,61)
$ACCENT   = [System.Drawing.Color]::FromArgb(255,68,68)
$ACCENT2  = [System.Drawing.Color]::FromArgb(255,107,53)
$GREEN    = [System.Drawing.Color]::FromArgb(34,197,94)
$BLUE     = [System.Drawing.Color]::FromArgb(59,130,246)
$TEXT     = [System.Drawing.Color]::FromArgb(232,232,240)
$MUTED    = [System.Drawing.Color]::FromArgb(100,100,130)
$WHITE    = [System.Drawing.Color]::White

# ── HELPERS ─────────────────────────────────────────────
function New-Label($text,$x,$y,$w,$h,$size=11,$bold=$false,$color=$null){
    $l = New-Object System.Windows.Forms.Label
    $l.Text=$text; $l.Location=[System.Drawing.Point]::new($x,$y)
    $l.Size=[System.Drawing.Size]::new($w,$h)
    $l.ForeColor = if($color){$color}else{$TEXT}
    $l.BackColor=[System.Drawing.Color]::Transparent
    $style = if($bold){[System.Drawing.FontStyle]::Bold}else{[System.Drawing.FontStyle]::Regular}
    $l.Font=New-Object System.Drawing.Font("Segoe UI",$size,$style)
    $l.AutoSize=$false; return $l
}
function New-TextBox($x,$y,$w,$h,$ph=""){
    $t = New-Object System.Windows.Forms.TextBox
    $t.Location=[System.Drawing.Point]::new($x,$y)
    $t.Size=[System.Drawing.Size]::new($w,$h)
    $t.BackColor=$SURFACE2; $t.ForeColor=$TEXT
    $t.Font=New-Object System.Drawing.Font("Segoe UI",11)
    $t.BorderStyle=[System.Windows.Forms.BorderStyle]::None
    if($ph){
        $t.Text=$ph; $t.ForeColor=$MUTED
        $t.Add_Enter({if($this.ForeColor -eq $MUTED){$this.Text="";$this.ForeColor=$TEXT}})
        $t.Add_Leave({if($this.Text -eq ""){$this.Text=$ph;$this.ForeColor=$MUTED}})
    }
    return $t
}
function New-Panel($x,$y,$w,$h,$bg=$SURFACE){
    $p=New-Object System.Windows.Forms.Panel
    $p.Location=[System.Drawing.Point]::new($x,$y)
    $p.Size=[System.Drawing.Size]::new($w,$h)
    $p.BackColor=$bg; return $p
}
function New-Btn($text,$x,$y,$w,$h,$fg=$WHITE,$bg=$ACCENT){
    $b=New-Object System.Windows.Forms.Button
    $b.Text=$text; $b.Location=[System.Drawing.Point]::new($x,$y)
    $b.Size=[System.Drawing.Size]::new($w,$h)
    $b.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize=0
    $b.BackColor=$bg; $b.ForeColor=$fg
    $b.Font=New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
    $b.Cursor=[System.Windows.Forms.Cursors]::Hand
    return $b
}
function New-Combo($x,$y,$w,$h,$items){
    $c=New-Object System.Windows.Forms.ComboBox
    $c.Location=[System.Drawing.Point]::new($x,$y)
    $c.Size=[System.Drawing.Size]::new($w,$h)
    $c.BackColor=$SURFACE2; $c.ForeColor=$TEXT
    $c.Font=New-Object System.Drawing.Font("Segoe UI",10)
    $c.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $c.DropDownStyle=[System.Windows.Forms.ComboBoxStyle]::DropDownList
    foreach($i in $items){$c.Items.Add($i)|Out-Null}
    return $c
}

# ── MAIN FORM ───────────────────────────────────────────
$form = New-Object System.Windows.Forms.Form
$form.Text = "YouTube Chunk Downloader"
$form.Size = New-Object System.Drawing.Size(820,620)
$form.MinimumSize = New-Object System.Drawing.Size(820,620)
$form.BackColor = $BG
$form.ForeColor = $TEXT
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::Sizable
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.Font = New-Object System.Drawing.Font("Segoe UI",10)

# Title bar accent strip
$strip = New-Panel 0 0 820 4 $ACCENT
$form.Controls.Add($strip)

# ── HEADER ──────────────────────────────────────────────
$header = New-Panel 0 4 820 56 ([System.Drawing.Color]::FromArgb(10,10,15))
$hTitle = New-Label "✂  YouTube Chunk Downloader" 20 14 400 30 15 $true $ACCENT
$hVer   = New-Label "v3.0 Pro" 680 20 100 20 9 $false $MUTED
$header.Controls.AddRange(@($hTitle,$hVer))
$form.Controls.Add($header)

# ── LEFT SIDEBAR ────────────────────────────────────────
$sidebar = New-Panel 0 60 180 560 ([System.Drawing.Color]::FromArgb(13,13,23))
$form.Controls.Add($sidebar)

$pages = @("⬇  Download","🎬  Chunks","ℹ  About")
$navBtns = @()
$pageIdx = 0

for($i=0;$i-lt$pages.Count;$i++){
    $nb = New-Btn $pages[$i] 0 (40+$i*44) 180 42 $MUTED ([System.Drawing.Color]::FromArgb(13,13,23))
    $nb.Font=New-Object System.Drawing.Font("Segoe UI",10)
    $nb.TextAlign=[System.Drawing.ContentAlignment]::MiddleLeft
    $nb.Padding=New-Object System.Windows.Forms.Padding(16,0,0,0)
    $navBtns += $nb
    $sidebar.Controls.Add($nb)
}

$sideBottom = New-Label "Windows Native App" 10 520 160 20 8 $false $MUTED
$sidebar.Controls.Add($sideBottom)

# ── CONTENT AREA ────────────────────────────────────────
$content = New-Panel 180 60 640 560 $BG
$form.Controls.Add($content)

# ═══════════════ PAGE: DOWNLOAD ═════════════════════════
$pgDownload = New-Panel 0 0 640 560 $BG

$pgDownload.Controls.Add((New-Label "Video Download" 20 20 400 32 16 $true))
$pgDownload.Controls.Add((New-Label "YouTube link dalo, chunks mein download karo" 20 55 500 20 10 $false $MUTED))

# URL card
$urlCard = New-Panel 20 85 600 110 $SURFACE
$urlCard.Controls.Add((New-Label "VIDEO URL" 16 12 200 16 8 $true $MUTED))
$urlBox = New-TextBox 16 36 568 30 "https://www.youtube.com/watch?v=..."
$urlCard.Controls.Add($urlBox)

$urlCard.Controls.Add((New-Label "CHUNK SIZE" 16 76 100 16 8 $true $MUTED))
$chunkCombo = New-Combo 120 72 130 28 @("1 Minute","2 Minutes","3 Minutes","5 Minutes","10 Minutes","15 Minutes","20 Minutes","30 Minutes")
$chunkCombo.SelectedIndex = 3
$urlCard.Controls.Add($chunkCombo)
$pgDownload.Controls.Add($urlCard)

# Start button
$startBtn = New-Btn "▶   Start Download" 20 206 200 40
$pgDownload.Controls.Add($startBtn)

# Status card
$statusCard = New-Panel 20 260 600 280 $SURFACE
$statusCard.Visible = $false

$statusCard.Controls.Add((New-Label "STATUS" 16 12 100 16 8 $true $MUTED))
$statusLbl = New-Label "Tayar hai..." 16 32 400 20 10 $false $MUTED
$statusCard.Controls.Add($statusLbl)

$statusCard.Controls.Add((New-Label "PROGRESS" 16 62 200 16 8 $true $MUTED))
$progBar = New-Object System.Windows.Forms.ProgressBar
$progBar.Location=[System.Drawing.Point]::new(16,82)
$progBar.Size=[System.Drawing.Size]::new(568,12)
$progBar.Style=[System.Windows.Forms.ProgressBarStyle]::Continuous
$progBar.MarqueeAnimationSpeed=0
$statusCard.Controls.Add($progBar)

$pctLbl = New-Label "0%" 540 62 50 16 9 $false $MUTED
$statusCard.Controls.Add($pctLbl)

$statusCard.Controls.Add((New-Label "LOG" 16 102 100 16 8 $true $MUTED))
$logBox = New-Object System.Windows.Forms.RichTextBox
$logBox.Location=[System.Drawing.Point]::new(16,122)
$logBox.Size=[System.Drawing.Size]::new(568,140)
$logBox.BackColor=[System.Drawing.Color]::FromArgb(10,10,16)
$logBox.ForeColor=[System.Drawing.Color]::FromArgb(100,100,160)
$logBox.Font=New-Object System.Drawing.Font("Consolas",9)
$logBox.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$logBox.ReadOnly=$true; $logBox.ScrollBars="Vertical"
$statusCard.Controls.Add($logBox)

$pgDownload.Controls.Add($statusCard)
$content.Controls.Add($pgDownload)

# ═══════════════ PAGE: CHUNKS ═══════════════════════════
$pgChunks = New-Panel 0 0 640 560 $BG
$pgChunks.Visible = $false

$pgChunks.Controls.Add((New-Label "Downloaded Chunks" 20 20 400 32 16 $true))
$pgChunks.Controls.Add((New-Label "Sab downloaded parts yahan hain" 20 55 400 20 10 $false $MUTED))

$chunksCard = New-Panel 20 85 600 440 $SURFACE
$chunksCard.Controls.Add((New-Label "CHUNKS" 16 12 200 16 8 $true $MUTED))

$chunkCountLbl = New-Label "0 parts" 500 12 90 16 8 $false $MUTED
$chunkCountLbl.TextAlign=[System.Drawing.ContentAlignment]::MiddleRight
$chunksCard.Controls.Add($chunkCountLbl)

$openFolderBtn = New-Btn "📁 Folder Kholo" 16 36 140 32 $TEXT $SURFACE2
$openFolderBtn.Visible=$false; $chunksCard.Controls.Add($openFolderBtn)

$chunkListBox = New-Object System.Windows.Forms.ListBox
$chunkListBox.Location=[System.Drawing.Point]::new(16,80)
$chunkListBox.Size=[System.Drawing.Size]::new(568,340)
$chunkListBox.BackColor=$SURFACE2; $chunkListBox.ForeColor=$TEXT
$chunkListBox.Font=New-Object System.Drawing.Font("Consolas",9)
$chunkListBox.BorderStyle=[System.Windows.Forms.BorderStyle]::None
$chunkListBox.SelectionMode=[System.Windows.Forms.SelectionMode]::MultiExtended
$chunksCard.Controls.Add($chunkListBox)

$pgChunks.Controls.Add($chunksCard)
$content.Controls.Add($pgChunks)

# ═══════════════ PAGE: ABOUT ════════════════════════════
$pgAbout = New-Panel 0 0 640 560 $BG
$pgAbout.Visible = $false

$pgAbout.Controls.Add((New-Label "About" 20 20 400 32 16 $true))
$pgAbout.Controls.Add((New-Label "YouTube Chunk Downloader v3.0 Pro" 20 55 500 20 10 $false $MUTED))

$aboutCard = New-Panel 20 85 600 300 $SURFACE
$features = @(
    "✓  Real Windows app — koi browser nahi",
    "✓  yt-dlp & ffmpeg auto-download (pehli baar)",
    "✓  Real-time progress bar",
    "✓  Custom chunk size (1-30 min)",
    "✓  Chunks list with folder open",
    "✓  Professional dark UI",
    "✓  Koi installation nahi — sirf double-click"
)
$aboutCard.Controls.Add((New-Label "FEATURES" 16 12 200 16 8 $true $MUTED))
for($i=0;$i-lt$features.Count;$i++){
    $fl=New-Label $features[$i] 16 (36+$i*32) 560 24 10 $false $TEXT
    $aboutCard.Controls.Add($fl)
}
$pgAbout.Controls.Add($aboutCard)
$content.Controls.Add($pgAbout)

# ── PAGE SWITCHING ───────────────────────────────────────
$allPages = @($pgDownload,$pgChunks,$pgAbout)
function Switch-Page($idx){
    for($i=0;$i-lt$allPages.Count;$i++){
        $allPages[$i].Visible=($i-eq$idx)
        if($i-eq$idx){
            $navBtns[$i].BackColor=[System.Drawing.Color]::FromArgb(26,10,10)
            $navBtns[$i].ForeColor=$ACCENT
        } else {
            $navBtns[$i].BackColor=[System.Drawing.Color]::FromArgb(13,13,23)
            $navBtns[$i].ForeColor=$MUTED
        }
    }
}
Switch-Page 0

$navBtns[0].Add_Click({Switch-Page 0})
$navBtns[1].Add_Click({Switch-Page 1})
$navBtns[2].Add_Click({Switch-Page 2})

# ── DOWNLOAD TOOLS ──────────────────────────────────────
function Download-FileSync($url,$dest){
    $wc=New-Object System.Net.WebClient
    $wc.Headers.Add("User-Agent","Mozilla/5.0")
    $wc.DownloadFile($url,$dest)
}

function Ensure-Tools($log){
    if(-not(Test-Path $YTDLP)){
        &$log "yt-dlp download ho raha hai..."
        Download-FileSync "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" $YTDLP
        &$log "yt-dlp ready!"
    }
    if(-not(Test-Path $FFMPEG)){
        &$log "ffmpeg download ho raha hai (50MB)..."
        $zip="$TOOLS\ff.zip"
        Download-FileSync "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" $zip
        &$log "ffmpeg extract ho raha hai..."
        Expand-Archive -Path $zip -DestinationPath $TOOLS -Force
        $ff=Get-ChildItem $TOOLS -Recurse -Filter "ffmpeg.exe" | Select-Object -First 1
        $fp=Get-ChildItem $TOOLS -Recurse -Filter "ffprobe.exe" | Select-Object -First 1
        Copy-Item $ff.FullName $FFMPEG -Force
        Copy-Item $fp.FullName $FFPROBE -Force
        Remove-Item $zip -Force
        &$log "ffmpeg ready!"
    }
}

# ── STATE ───────────────────────────────────────────────
$script:chunks = @()
$script:folderPath = ""
$script:running = $false

function Add-Log($msg){
    $logBox.Invoke([Action]{
        $logBox.AppendText("> $msg`n")
        $logBox.ScrollToCaret()
    })
}

function Set-Progress($pct,$label){
    $form.Invoke([Action]{
        $progBar.Value=[Math]::Min($pct,100)
        $pctLbl.Text="$pct%"
        $statusLbl.Text=$label
    })
}

function Add-Chunk($name,$path){
    $script:chunks += [PSCustomObject]@{Name=$name;Path=$path}
    $form.Invoke([Action]{
        $chunkListBox.Items.Add("  [$($script:chunks.Count)]  $name")|Out-Null
        $chunkCountLbl.Text="$($script:chunks.Count) parts"
    })
}

# ── START BUTTON ─────────────────────────────────────────
$startBtn.Add_Click({
    if($script:running){return}
    $url=$urlBox.Text.Trim()
    if($url-eq"https://www.youtube.com/watch?v=..."-or$url-eq""){
        [System.Windows.Forms.MessageBox]::Show("URL dalna zaroori hai!","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }
    $cm=@{0=1;1=2;2=3;3=5;4=10;5=15;6=20;7=30}
    $chunkMin=$cm[$chunkCombo.SelectedIndex]

    $script:running=$true
    $script:chunks=@()
    $script:folderPath=""
    $chunkListBox.Items.Clear()
    $chunkCountLbl.Text="0 parts"
    $openFolderBtn.Visible=$false
    $logBox.Clear()
    $statusCard.Visible=$true
    $startBtn.Enabled=$false
    $progBar.Value=0

    $job = [System.Threading.Thread]::new({
        try{
            Add-Log "Tools check ho rahe hain..."
            Ensure-Tools {param($m) Add-Log $m}

            Add-Log "Video info le raha hoon..."
            $infoJson=&$YTDLP --dump-json --no-playlist $url 2>&1
            $info=$infoJson|ConvertFrom-Json
            $dur=$info.duration
            $title=$info.title
            Add-Log "Title: $title"
            $safeTitle=($title-replace'[\\/:*?"<>|]','')-replace'\s+','_'
            if($safeTitle.Length-gt50){$safeTitle=$safeTitle.Substring(0,50)}
            $dlDir="$([System.Environment]::GetFolderPath('MyDocuments'))\YouTube_Chunks\$safeTitle"
            New-Item -ItemType Directory -Force -Path $dlDir|Out-Null
            $script:folderPath=$dlDir

            Set-Progress 5 "Video download ho rahi hai..."
            Add-Log "Video download ho rahi hai..."
            $tmpFile="$dlDir\_temp.mp4"
            &$YTDLP -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" --merge-output-format mp4 -o $tmpFile --no-playlist $url 2>&1|ForEach-Object{
                if($_-match'(\d+\.?\d*)%'){Set-Progress([int]$Matches[1]/2) "Video download ho rahi hai... $($Matches[1])%"}
            }
            Set-Progress 50 "Chunks ban rahe hain..."
            Add-Log "Chunks ban rahe hain..."

            $durRaw=&$FFPROBE -v quiet -print_format json -show_format $tmpFile 2>&1
            $duration=[double]($durRaw|ConvertFrom-Json).format.duration
            $chunkSec=$chunkMin*60
            $total=[Math]::Ceiling($duration/$chunkSec)

            for($i=0;$i-lt$total;$i++){
                $start=$i*$chunkSec
                $sM=[string][Math]::Floor($start/60); $sS=[string][Math]::Floor($start%60)
                $end=[Math]::Min(($i+1)*$chunkSec,$duration)
                $eM=[string][Math]::Floor($end/60); $eS=[string][Math]::Round($end%60)
                $fname="part_{0:D2}_{1:D2}m{2:D2}s_to_{3:D2}m{4:D2}s.mp4" -f ($i+1),[int]$sM,[int]$sS,[int]$eM,[int]$eS
                $outFile="$dlDir\$fname"
                &$FFMPEG -y -ss $start -i $tmpFile -t $chunkSec -c copy $outFile 2>&1|Out-Null
                if(Test-Path $outFile){
                    Add-Chunk $fname $outFile
                    Add-Log "Part $($i+1)/$total done"
                }
                $pct=50+[int](($i+1)/$total*50)
                Set-Progress $pct "Chunks ban rahe hain... ($($i+1)/$total)"
            }

            Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue
            Set-Progress 100 "Tayar! $total chunks ban gaye."
            Add-Log "Sab kuch complete! Files: $dlDir"
            $form.Invoke([Action]{$openFolderBtn.Visible=$true})
        }catch{
            Add-Log "Error: $_"
            Set-Progress 0 "Error hua!"
        }finally{
            $script:running=$false
            $form.Invoke([Action]{$startBtn.Enabled=$true})
        }
    })
    $job.IsBackground=$true
    $job.Start()
})

$openFolderBtn.Add_Click({
    if($script:folderPath){Start-Process explorer $script:folderPath}
})

$chunkListBox.Add_DoubleClick({
    $idx=$chunkListBox.SelectedIndex
    if($idx-ge0-and$idx-lt$script:chunks.Count){
        Start-Process $script:chunks[$idx].Path
    }
})

$form.Add_Resize({$strip.Width=$form.Width})

[System.Windows.Forms.Application]::Run($form)
