<#
.SYNOPSIS
    Assemble les rendus Blender 5.3.1 headless en planches storyboard 1600x900 annotees (System.Drawing).
.DESCRIPTION
    Lit les vignettes dans storyboards/_renders/ et genere :
      - 11 planches finales dans storyboards/planches_finales/*.png
      - 3 planches rejetees/veto dans storyboards/versions_rejetees/*.png
    Palette stricte GW2 Moderne 2026 : #1C2B3A, #26384B, #A9BDC4, #FFD859, #49C652.
#>

param(
    [string]$RootPrep = "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$RendersDir  = Join-Path $RootPrep "storyboards\_renders"
$FinalDir    = Join-Path $RootPrep "storyboards\planches_finales"
$RejectedDir = Join-Path $RootPrep "storyboards\versions_rejetees"

New-Item -ItemType Directory -Force -Path $FinalDir | Out-Null
New-Item -ItemType Directory -Force -Path $RejectedDir | Out-Null

function New-Color([string]$hex, [int]$alpha = 255) {
    $h = $hex.TrimStart('#')
    $r = [Convert]::ToInt32($h.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($h.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($h.Substring(4, 2), 16)
    return [System.Drawing.Color]::FromArgb($alpha, $r, $g, $b)
}

function New-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = [Math]::Min($r * 2.0, [Math]::Min($w, $h))
    if ($d -le 0.5) {
        $gp.AddRectangle([System.Drawing.RectangleF]::new($x, $y, $w, $h))
        return $gp
    }
    $gp.AddArc($x, $y, $d, $d, 180, 90)
    $gp.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $gp.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $gp.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $gp.CloseFigure()
    return $gp
}

function Draw-Pill([System.Drawing.Graphics]$g, [string]$text, [float]$x, [float]$y, [System.Drawing.Font]$font, [System.Drawing.Color]$bgCol, [System.Drawing.Color]$fgCol, [System.Drawing.Color]$borderCol, [switch]$AlignRight) {
    $sz = $g.MeasureString($text, $font)
    $pw = [float]($sz.Width + 14)
    $ph = [float]($sz.Height + 6)
    $px = if ($AlignRight) { $x - $pw } else { $x }
    $path = New-RoundedRectPath $px $y $pw $ph 6
    $brush = New-Object System.Drawing.SolidBrush($bgCol)
    $pen   = New-Object System.Drawing.Pen($borderCol, 1.5)
    $tBrush = New-Object System.Drawing.SolidBrush($fgCol)
    $g.FillPath($brush, $path)
    $g.DrawPath($pen, $path)
    $g.DrawString($text, $font, $tBrush, ($px + 7), ($y + 3))
    $path.Dispose(); $brush.Dispose(); $pen.Dispose(); $tBrush.Dispose()
    return $pw
}

function Draw-VectorArrow([System.Drawing.Graphics]$g, [float]$rx, [float]$ry, [float]$rw, [float]$rh, [string]$kind) {
    $cap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(5, 5, $true)
    $colHex = "#5AE4FF"
    switch -Wildcard ($kind) {
        "squash*"  { $colHex = "#FFD859" }
        "stretch*" { $colHex = "#49C652" }
        "recoil*"  { $colHex = "#FF695A" }
        "spin*"    { $colHex = "#5AE4FF" }
        "orbit*"   { $colHex = "#FFD859" }
        "boss*"    { $colHex = "#C078FF" }
        "veto*"    { $colHex = "#FF4C5B" }
    }
    $pen = New-Object System.Drawing.Pen((New-Color $colHex 235), 3.2)
    $pen.CustomEndCap = $cap

    switch ($kind) {
        "squash_down" {
            $x1 = $rx + $rw * 0.50; $y1 = $ry + $rh * 0.14
            $x2 = $rx + $rw * 0.50; $y2 = $ry + $rh * 0.42
            $g.DrawLine($pen, $x1, $y1, $x2, $y2)
            $g.DrawLine($pen, ($rx + $rw * 0.25), ($ry + $rh * 0.78), ($rx + $rw * 0.12), ($ry + $rh * 0.80))
            $g.DrawLine($pen, ($rx + $rw * 0.75), ($ry + $rh * 0.78), ($rx + $rw * 0.88), ($ry + $rh * 0.80))
        }
        "stretch_fwd" {
            $pts = [System.Drawing.PointF[]]@(
                [System.Drawing.PointF]::new($rx + $rw * 0.28, $ry + $rh * 0.68),
                [System.Drawing.PointF]::new($rx + $rw * 0.50, $ry + $rh * 0.34),
                [System.Drawing.PointF]::new($rx + $rw * 0.84, $ry + $rh * 0.36)
            )
            $g.DrawCurve($pen, $pts, 0.5)
        }
        "stretch_up" {
            $g.DrawLine($pen, ($rx + $rw * 0.22), ($ry + $rh * 0.70), ($rx + $rw * 0.22), ($ry + $rh * 0.22))
            $g.DrawLine($pen, ($rx + $rw * 0.78), ($ry + $rh * 0.70), ($rx + $rw * 0.78), ($ry + $rh * 0.22))
        }
        "recoil_back" {
            $pts = [System.Drawing.PointF[]]@(
                [System.Drawing.PointF]::new($rx + $rw * 0.68, $ry + $rh * 0.32),
                [System.Drawing.PointF]::new($rx + $rw * 0.42, $ry + $rh * 0.28),
                [System.Drawing.PointF]::new($rx + $rw * 0.22, $ry + $rh * 0.44)
            )
            $g.DrawCurve($pen, $pts, 0.5)
        }
        "idle_sway" {
            $pts = [System.Drawing.PointF[]]@(
                [System.Drawing.PointF]::new($rx + $rw * 0.30, $ry + $rh * 0.20),
                [System.Drawing.PointF]::new($rx + $rw * 0.50, $ry + $rh * 0.14),
                [System.Drawing.PointF]::new($rx + $rw * 0.70, $ry + $rh * 0.20)
            )
            $g.DrawCurve($pen, $pts, 0.5)
        }
        "spin_ccw" {
            $pts = [System.Drawing.PointF[]]@(
                [System.Drawing.PointF]::new($rx + $rw * 0.22, $ry + $rh * 0.55),
                [System.Drawing.PointF]::new($rx + $rw * 0.52, $ry + $rh * 0.72),
                [System.Drawing.PointF]::new($rx + $rw * 0.78, $ry + $rh * 0.48),
                [System.Drawing.PointF]::new($rx + $rw * 0.58, $ry + $rh * 0.22)
            )
            $g.DrawCurve($pen, $pts, 0.6)
        }
        "orbit_in" {
            $g.DrawLine($pen, ($rx + $rw * 0.16), ($ry + $rh * 0.22), ($rx + $rw * 0.38), ($ry + $rh * 0.42))
            $g.DrawLine($pen, ($rx + $rw * 0.84), ($ry + $rh * 0.22), ($rx + $rw * 0.62), ($ry + $rh * 0.42))
        }
        "boss_slam" {
            $g.DrawLine($pen, ($rx + $rw * 0.50), ($ry + $rh * 0.15), ($rx + $rw * 0.50), ($ry + $rh * 0.65))
            $g.DrawLine($pen, ($rx + $rw * 0.34), ($ry + $rh * 0.85), ($rx + $rw * 0.14), ($ry + $rh * 0.85))
            $g.DrawLine($pen, ($rx + $rw * 0.66), ($ry + $rh * 0.85), ($rx + $rw * 0.86), ($ry + $rh * 0.85))
        }
        "veto_cross" {
            $penNoCap = New-Object System.Drawing.Pen((New-Color "#FF4C5B" 200), 4.5)
            $g.DrawLine($penNoCap, ($rx + $rw * 0.82), ($ry + $rh * 0.16), ($rx + $rw * 0.94), ($ry + $rh * 0.34))
            $g.DrawLine($penNoCap, ($rx + $rw * 0.94), ($ry + $rh * 0.16), ($rx + $rw * 0.82), ($ry + $rh * 0.34))
            $penNoCap.Dispose()
        }
    }
    $pen.Dispose(); $cap.Dispose()
}

function Compose-Sheet([hashtable]$spec, [string]$outPath, [bool]$isRejected) {
    $W = 1600; $H = 900
    $bmp = New-Object System.Drawing.Bitmap($W, $H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    # Fond principal ardoise profond #1C2B3A
    $g.Clear((New-Color "#1C2B3A"))

    # Cadre exterieur acier-menthe GW2 #A9BDC4 (ou rouge VETO si rejete)
    $outerCol = if ($isRejected) { New-Color "#E84A5F" } else { New-Color "#A9BDC4" }
    $outerPen = New-Object System.Drawing.Pen($outerCol, 6)
    $g.DrawRectangle($outerPen, 3, 3, ($W - 6), ($H - 6))
    $outerPen.Dispose()

    $innerPen = New-Object System.Drawing.Pen((New-Color "#33495F"), 2)
    $g.DrawRectangle($innerPen, 9, 9, ($W - 18), ($H - 18))
    $innerPen.Dispose()

    # Fonts
    $fTitle    = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
    $fSub      = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Regular)
    $fBadge    = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $fPanelTit = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $fCap      = New-Object System.Drawing.Font("Segoe UI", 9.0, [System.Drawing.FontStyle]::Regular)
    $fCapBold  = New-Object System.Drawing.Font("Segoe UI", 9.0, [System.Drawing.FontStyle]::Bold)

    $bPrimary = New-Object System.Drawing.SolidBrush((New-Color "#F4F9FF"))
    $bSteel   = New-Object System.Drawing.SolidBrush((New-Color "#A9BDC4"))
    $bGold    = New-Object System.Drawing.SolidBrush((New-Color "#FFD859"))
    $bSlatePanel = New-Object System.Drawing.SolidBrush((New-Color "#223344"))
    $bStripTop   = New-Object System.Drawing.SolidBrush((New-Color "#26384B"))
    $bStripBot   = New-Object System.Drawing.SolidBrush((New-Color "#152230"))

    # Header bar
    $hdrPath = New-RoundedRectPath 18 16 ($W - 36) 76 10
    $g.FillPath($bStripTop, $hdrPath)
    $hdrPen = New-Object System.Drawing.Pen((New-Color "#466078"), 1.5)
    $g.DrawPath($hdrPen, $hdrPath)
    $hdrPath.Dispose(); $hdrPen.Dispose()

    $g.DrawString($spec.Title, $fTitle, $bPrimary, 32, 22)
    $g.DrawString($spec.Subtitle, $fSub, $bSteel, 34, 60)

    # Badges en haut a droite
    $rxRight = [float]($W - 30)
    if ($isRejected) {
        $pw1 = Draw-Pill $g "VETO JUGE / REJETE" $rxRight 26 $fBadge (New-Color "#7A1D2B") (New-Color "#FFD6DC") (New-Color "#FF5A65") -AlignRight
        $null = Draw-Pill $g "ARCHIVAGE PREUVE" ($rxRight - $pw1 - 10) 26 $fBadge (New-Color "#33495F") (New-Color "#FFD859") (New-Color "#FFD859") -AlignRight
    } else {
        $pw1 = Draw-Pill $g "800x360 MOBILE OK" $rxRight 24 $fBadge (New-Color "#1E5B2A") (New-Color "#E9FFEC") (New-Color "#49C652") -AlignRight
        $pw2 = Draw-Pill $g "CHARTE NIV. 4 (MODE B)" ($rxRight - $pw1 - 10) 24 $fBadge (New-Color "#3A3114") (New-Color "#FFD859") (New-Color "#FFD859") -AlignRight
        $null = Draw-Pill $g $spec.ArchTag ($rxRight - $pw1 - $pw2 - 20) 24 $fBadge (New-Color "#163547") (New-Color "#9BE9FF") (New-Color "#5AE4FF") -AlignRight
        $g.DrawString($spec.GwRefs, $fCap, $bGold, ($W - 560), 61)
    }

    # Grille des panneaux
    $panels = $spec.Panels
    $cols = if ($panels.Count -le 4) { 2 } else { 3 }
    $rows = 2
    $marginX = 20
    $gapX = 16
    $gapY = 14
    $startY = 104
    $gridH = 754
    $pwCell = [float](($W - 2 * $marginX - ($cols - 1) * $gapX) / $cols)
    $phCell = [float](($gridH - ($rows - 1) * $gapY) / $rows)

    for ($i = 0; $i -lt $panels.Count; $i++) {
        $p = $panels[$i]
        $c = $i % $cols
        $r = [Math]::Floor($i / $cols)
        $px = [float]($marginX + $c * ($pwCell + $gapX))
        $py = [float]($startY + $r * ($phCell + $gapY))

        # Boite panneau
        $pPath = New-RoundedRectPath $px $py $pwCell $phCell 8
        $g.FillPath($bSlatePanel, $pPath)
        $pBorder = if ($isRejected) { New-Color "#C84255" } else { New-Color "#4B657E" }
        $pPen = New-Object System.Drawing.Pen($pBorder, 2)
        $g.DrawPath($pPen, $pPath)
        $pPath.Dispose(); $pPen.Dispose()

        # Bandeau titre panneau (32 px)
        $g.FillRectangle($bStripTop, ($px + 2), ($py + 2), ($pwCell - 4), 32)
        $numBg = if ($isRejected) { New-Color "#E84A5F" } else { New-Color "#FFD859" }
        $numFg = if ($isRejected) { New-Color "#FFFFFF" } else { New-Color "#1C2B3A" }
        $numW = Draw-Pill $g ("#" + ($i + 1)) ($px + 8) ($py + 5) $fBadge $numBg $numFg $numBg
        $g.DrawString($p.Title, $fPanelTit, $bPrimary, ($px + 14 + $numW), ($py + 6))
        $null = Draw-Pill $g $p.Time ($px + $pwCell - 8) ($py + 5) $fBadge (New-Color "#142636") (New-Color "#5AE4FF") (New-Color "#3C6E8A") -AlignRight

        # Zone image Blender (y + 36 .. y + ph - 62)
        $imgY = [float]($py + 36)
        $imgH = [float]($phCell - 98)
        $imgW = [float]($pwCell - 8)
        $imgX = [float]($px + 4)

        $renderPath = Join-Path $RendersDir (Join-Path $spec.Folder ("p" + ($i + 1) + ".png"))
        if (Test-Path $renderPath) {
            $srcBmp = [System.Drawing.Image]::FromFile($renderPath)
            try {
                $scale = [Math]::Min($imgW / $srcBmp.Width, $imgH / $srcBmp.Height)
                $dw = [float]($srcBmp.Width * $scale)
                $dh = [float]($srcBmp.Height * $scale)
                $dx = [float]($imgX + ($imgW - $dw) * 0.5)
                $dy = [float]($imgY + ($imgH - $dh) * 0.5)
                $g.DrawImage($srcBmp, $dx, $dy, $dw, $dh)
            } finally {
                $srcBmp.Dispose()
            }
        }

        # Fleche vectorielle de mouvement
        if ($p.Arrow) {
            Draw-VectorArrow $g $imgX $imgY $imgW $imgH $p.Arrow
        }

        # Badges cinetiques (SQUASH / STRETCH / RECOIL / OVERSHOOT / VETO)
        if ($p.Badge) {
            $bBg = New-Color "#1A2E21" 230; $bFg = New-Color "#9BFFAA"; $bBd = New-Color "#49C652"
            if ($p.Badge -match "SQUASH") { $bBg = New-Color "#3B2E12" 235; $bFg = New-Color "#FFD859"; $bBd = New-Color "#FFD859" }
            elseif ($p.Badge -match "RECOIL") { $bBg = New-Color "#471D23" 235; $bFg = New-Color "#FF9AA5"; $bBd = New-Color "#FF695A" }
            elseif ($p.Badge -match "OVERSHOOT|HAT|LOCKED") { $bBg = New-Color "#153244" 235; $bFg = New-Color "#9BE9FF"; $bBd = New-Color "#5AE4FF" }
            elseif ($p.Badge -match "VETO|INTERDIT|CASSE") { $bBg = New-Color "#631420" 240; $bFg = New-Color "#FFFFFF"; $bBd = New-Color "#FF4C5B" }
            $null = Draw-Pill $g $p.Badge ($px + 10) ($imgY + 6) $fBadge $bBg $bFg $bBd
        }

        # Bandeau pied panneau (58 px)
        $botY = [float]($py + $phCell - 60)
        $g.FillRectangle($bStripBot, ($px + 2), $botY, ($pwCell - 4), 58)
        $g.DrawString($p.Line1, $fCapBold, $bGold, ($px + 10), ($botY + 6))
        $g.DrawString($p.Line2, $fCap, $bSteel, ($px + 10), ($botY + 28))
    }

    # Footer global
    $g.DrawString($spec.FooterLeft, $fCap, $bSteel, 22, 868)
    $sfRight = New-Object System.Drawing.StringFormat
    $sfRight.Alignment = [System.Drawing.StringAlignment]::Far
    $g.DrawString($spec.FooterRight, $fCapBold, $bGold, ($W - 22), 868, $sfRight)
    $sfRight.Dispose()

    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $fTitle.Dispose(); $fSub.Dispose(); $fBadge.Dispose(); $fPanelTit.Dispose(); $fCap.Dispose(); $fCapBold.Dispose()
    $bPrimary.Dispose(); $bSteel.Dispose(); $bGold.Dispose(); $bSlatePanel.Dispose(); $bStripTop.Dispose(); $bStripBot.Dispose()
    $g.Dispose(); $bmp.Dispose()
    Write-Output "COMPOSED: $outPath"
}

# ==============================================================================
# DEFINITIONS DES 11 PLANCHES FINALES + 3 REJETEES
# ==============================================================================

$FinalSheets = @(
    @{
        File = "SB_01_RafflesiaToxique.png"
        Folder = "SB_01_RafflesiaToxique"
        Title = "SB_01 — RAFFLESIA TOXIQUE (Pilote 1 • Bruiser Lourd)"
        Subtitle = "6 Organes Motor6D.C0 • Attaque Souffle Toxique (+X) + Canons d'Epaule • Aucun ScaleTo()"
        ArchTag = "6 ORGANES Motor6D.C0"
        GwRefs = "Ref GW transposees : gw1-07, bfn-37, bfn-38, bfn-46, bfn-51"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : RafflesiaToxique (Idle / Anticipation / Shoot / Special / Hit / PDeath & Victory)"
        FooterRight = "Cible Charte Niv. 4 : Anticipation 0.075s (1.35x) • Retour CFrame.identity 0.34s"
        Panels = @(
            @{ Title = "Idle — Respiration Lourde"; Time = "0.00-2.10s"; Badge = "IDLE LOOP"; Arrow = "idle_sway"; Line1 = "Base ancree • Stem +-4 deg • Corolle Head vivante"; Line2 = "Appear 0.48s / Move 0.40s • gw1-06/bfn-46 : poids massif" },
            @{ Title = "Anticipation — Compression"; Time = "0.00->0.074s"; Badge = "SQUASH"; Arrow = "squash_down"; Line1 = "Stem -14 deg, Base py=-0.025m, Limbs armes"; Line2 = "Anticipation lourde 1.35x (Charte §3.1) avant projection" },
            @{ Title = "Attaque — Souffle Toxique"; Time = "Shoot 0.66s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Stem +16 deg, Core +14 deg vers +X, Limbs -18 deg"; Line2 = "Contrepoids bfn-38 + sparks verts (0 fumee grise)" },
            @{ Title = "Speciale — Double Canons"; Time = "Special 0.80s"; Badge = "RECOIL + HAT LAG"; Arrow = "recoil_back"; Line1 = "Limbs -22 deg soupapes Muzzle_L/R + Hat lag 0.035s"; Line2 = "Transposition gw2-26 : purge corolle + 0 ShockRing tir" },
            @{ Title = "Degats & Ralentissement"; Time = "Hit 0.43s"; Badge = "OVERSHOOT"; Arrow = "recoil_back"; Line1 = "Stem -16 deg arriere, Hat +14 deg fouette"; Line2 = "IsSlowed garde bfn-48, retour amorti propre" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "VICTORY FLEX"; Arrow = "stretch_up"; Line1 = "Victory double-flex bfn-45 • PDeath clone wilt 0.42s"; Line2 = "Clone client detache sur Destroy() sans bloquer serveur" }
        )
    },
    @{
        File = "SB_02_PimentTurbo.png"
        Folder = "SB_02_PimentTurbo"
        Title = "SB_02 — PIMENT TURBO (Pilote 2 • Sprinter Racing)"
        Subtitle = "6 Organes Motor6D.C0 • Haute Frequence Moteur • Drapeaux Damier & Casque Echappement"
        ArchTag = "6 ORGANES Motor6D.C0"
        GwRefs = "Ref GW transposees : gw2-17, gw2-19, gw2-21, bfn-36, bfn-40"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : PimentTurbo (Idle 1.15s / Appear 0.34s / Move 0.28s / Shoot 0.46s / Special 0.60s)"
        FooterRight = "Anticipation 0.055s • Piste arrieres non bloquante (800x360 OK)"
        Panels = @(
            @{ Title = "Idle — Fremissement Moteur"; Time = "0.00-1.15s"; Badge = "IDLE RAPIDE"; Arrow = "idle_sway"; Line1 = "Base micro-rebonds 2x • Limbs drapeaux alternes"; Line2 = "Transposition bfn-36 : ralenti V8 nerveux permanent" },
            @{ Title = "Apparition & Move (Vrille)"; Time = "0.34s / 0.28s"; Badge = "STRETCH + SPIN"; Arrow = "spin_ccw"; Line1 = "Appear 0.34s / Move 0.28s : vrille + saut py=+0.08m"; Line2 = "Transposition gw2-17 : pose lisible meme en miniature" },
            @{ Title = "Anticipation — Aero Tuck"; Time = "0.00->0.055s"; Badge = "SQUASH"; Arrow = "squash_down"; Line1 = "Stem -14 deg, Limbs replies -20 deg vers l'arriere"; Line2 = "Compaction gw2-19 en 0.055s (Charte Mode B)" },
            @{ Title = "Attaque — Tir Turbo"; Time = "Shoot 0.46s"; Badge = "RECOIL"; Arrow = "stretch_fwd"; Line1 = "Core +12 deg vers +X, etincelles echappement arriere"; Line2 = "Transposition gw2-21 : cycle court 0.46s (cadence 0.85s)" },
            @{ Title = "Speciale & Coup de Jus"; Time = "0.60s / JB 4s"; Badge = "OVERSHOOT"; Arrow = "stretch_fwd"; Line1 = "Special 0.60s drapeaux X • JB 4.00s Low Dash (bfn-40)"; Line2 = "Rubans cyan-or fins • 0 secousse camera sur tir" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "BACKFLIP"; Arrow = "stretch_up"; Line1 = "Victory drapeau F1 1.60s • PDeath affaissement 0.42s"; Line2 = "Hit 0.38s • Retour strict CFrame.identity fin d'action" }
        )
    },
    @{
        File = "SB_03_BambouSniper.png"
        Folder = "SB_03_BambouSniper"
        Title = "SB_03 — BAMBOU SNIPER (Pilote 3 • Tireur d'Elite Zen)"
        Subtitle = "6 Organes Motor6D.C0 • Limbs Armes (Muzzle_R) + 35% Elan Stem • Chapeau Conique Narratif"
        ArchTag = "LIMBS ARMES + 35% STEM"
        GwRefs = "Ref GW transposees : gw1-03, gw2-20, gw2-26, bfn-42"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : BambouSniper (Idle 2.20s / Appear 0.38s / Move 0.30s / Shoot 0.62s / Special 0.76s)"
        FooterRight = "Priorite hybride Limbs > Core • Zero ShockRing sur tir normal"
        Panels = @(
            @{ Title = "Idle — Garde Zen & Chapeau"; Time = "0.00-2.20s"; Badge = "IDLE CALME"; Arrow = "idle_sway"; Line1 = "Stem balayage lent • Hat conique bas (+5 deg)"; Line2 = "Appear 0.38s / Move 0.30s • Transposition bfn-42 zen" },
            @{ Title = "Anticipation — Visée Lock"; Time = "0.00->0.055s"; Badge = "SQUASH"; Arrow = "stretch_fwd"; Line1 = "Hat releve -5 deg • Limbs verrouille vers +X"; Line2 = "Ligne de visee claire gw2-26 avant depart DeagleBullet" },
            @{ Title = "Attaque — Recul Sec Fusil"; Time = "Shoot 0.62s"; Badge = "RECOIL"; Arrow = "recoil_back"; Line1 = "Limbs -18 deg / -0.036m + Stem suit a 35% (-10 deg)"; Line2 = "Zero ShockRing au sol (Special perforant 0.76s)" },
            @{ Title = "Overshoot & Hat Lag"; Time = "0.22->0.62s"; Badge = "OVERSHOOT + HAT"; Arrow = "idle_sway"; Line1 = "Hat retarde 0.035s amortit le recul puis revient a 0"; Line2 = "Stabilite stricte sur les hybrides armes" },
            @{ Title = "Degats & Ralentissement"; Time = "Hit 0.40s"; Badge = "GARDE"; Arrow = "recoil_back"; Line1 = "Stem -14 deg • Hat bas protege le visage (bfn-48)"; Line2 = "IsSlowed tremble fin sur le canon sans casser le rig" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "SALUT"; Arrow = "stretch_up"; Line1 = "Victory salut chapeau & fusil vertical (gw2-31)"; Line2 = "PDeath pliage bambou propre en 0.42s" }
        )
    },
    @{
        File = "SB_04_DioneeCroqueuse.png"
        Folder = "SB_04_DioneeCroqueuse"
        Title = "SB_04 — DIONEE CROQUEUSE (Pilote 4 • Predateur Punk)"
        Subtitle = "6 Organes Motor6D.C0 • Morsure + Mastication 4.45s (0.52+3.23+0.70s) • Crete Punk & Limbs"
        ArchTag = "6 ORGANES Motor6D.C0"
        GwRefs = "Ref GW transposees : gw1-03, gw1-07, gw1-09, gw2-18, bfn-37"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : DioneeCroqueuse (Idle 1.40s / Appear 0.42s / Move 0.36s / Chew 4.45s)"
        FooterRight = "Courbe C-Curve gw1-09 • Contrepoids Limbs bfn-38"
        Panels = @(
            @{ Title = "Idle — Haletement Punk"; Time = "0.00-1.40s"; Badge = "IDLE PUNK"; Arrow = "idle_sway"; Line1 = "Limbs garde boxe asymetrique (gw1-03) • Crete mobile"; Line2 = "Appear 0.42s / Move 0.36s • Haletement sur Core/Base" },
            @{ Title = "Anticipation — Repli en C"; Time = "0.00->0.074s"; Badge = "SQUASH"; Arrow = "recoil_back"; Line1 = "Stem -16 deg, Core -14 deg en arriere, Base tassement"; Line2 = "Ressort bande gw1-07 (0.068-0.074s) avant morsure" },
            @{ Title = "Acte I+II — Morsure & Chew"; Time = "4.45s total"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Fente 0.52s + 6 machonnements 3.23s + deglutition 0.70s"; Line2 = "Arc C-curve gw1-09 + etincelles d'impact cartoon" },
            @{ Title = "Acte III — Deglutition & Lag"; Time = "3.75->4.45s"; Badge = "OVERSHOOT + HAT"; Arrow = "recoil_back"; Line1 = "Deglutition 0.70s + Hat (crete) lag 0.035s -> 0"; Line2 = "Retour a CFrame.identity avant morsure 4.50s" },
            @{ Title = "Speciale 0.65s & Degats"; Time = "Hit 0.40s"; Badge = "RECOIL"; Arrow = "recoil_back"; Line1 = "Special perce-armure 0.65s vs sursaut Hit 0.40s"; Line2 = "Aucune fumee opaque sur la machoire" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "SKY YAWN"; Arrow = "stretch_up"; Line1 = "Victory grand baillement vers le ciel (gw2-18)"; Line2 = "PDeath tassement flasque sur Base en 0.42s" }
        )
    },
    @{
        File = "SB_05_MaisPopcorn.png"
        Folder = "SB_05_MaisPopcorn"
        Title = "SB_05 — MAIS POPCORN (Pilote 5 • Showbiz Akimbo L/R)"
        Subtitle = "LOCKED_HEAD_SPECIES = true • Alternance Akimbo ShootL/R 0.48s (burstCount=1) • Pop-Stun 0.62s"
        ArchTag = "LOCKED_HEAD + AKIMBO"
        GwRefs = "Ref GW transposees : gw1-02, gw2-20, gw2-29, bfn-34"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : MaisPopcorn (Idle 1.50s / Appear 0.38s / Move 0.34s / ShootL/R 0.48s)"
        FooterRight = "Head = CFrame.identity (0 glissement lunettes) • burstCount = 1 alterne"
        Panels = @(
            @{ Title = "Idle — Rebond Pop-Pop"; Time = "0.00-1.50s"; Badge = "LOCKED_HEAD"; Arrow = "idle_sway"; Line1 = "Head = Identity sur Core (0 drift lunettes 3D!)"; Line2 = "Appear 0.38s / Move 0.34s • Hat popcorn rebondit" },
            @{ Title = "ShootL — Akimbo Gauche"; Time = "0.00->0.48s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Stem yaw -9 deg, Limbs L tire Muzzle_L (burstCount=1)"; Line2 = "Alternance impaire claire meme en vue 800x360" },
            @{ Title = "ShootR — Akimbo Droit"; Time = "0.00->0.48s"; Badge = "RECOIL"; Arrow = "stretch_fwd"; Line1 = "Stem yaw +9 deg, Limbs R tire Muzzle_R (burstCount=1)"; Line2 = "isArmedLimbs=true • Micro-batch serveur 0.06s" },
            @{ Title = "Speciale — Pop-Stun + Hat"; Time = "Special 0.62s"; Badge = "OVERSHOOT + HAT"; Arrow = "stretch_up"; Line1 = "4e tir Pop-Stun 0.62s + Hat saute py=+0.14st (0.035s lag)"; Line2 = "Mise en valeur Hat gw2-29 sans detacher les lunettes" },
            @{ Title = "Degats & Coup de Jus"; Time = "0.40s / 4.0s"; Badge = "SQUASH"; Arrow = "recoil_back"; Line1 = "Hit 0.40s lunettes redressees vs JB 4.00s survolte"; Line2 = "Lunettes 3D solidaires de Core a 100% du temps" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "DISCO STAR"; Arrow = "stretch_up"; Line1 = "Victory pose diagonale Disco-Star (bfn-34) akimbo leve"; Line2 = "PDeath tassement sur feuilles de mais 0.42s" }
        )
    },
    @{
        File = "SB_06_LotusCristal.png"
        Folder = "SB_06_LotusCristal"
        Title = "SB_06 — LOTUS CRISTAL (Pilote 6 • Support Cristallin)"
        Subtitle = "6 Organes Motor6D.C0 • Courbe en S 2.40s • Levitation Douce & Ouverture Radiale 0.82s"
        ArchTag = "6 ORGANES Motor6D.C0"
        GwRefs = "Ref GW transposees : gw1-04, gw1-05, gw2-22, gw2-23, bfn-47"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : LotusCristal (Idle 2.40s / Appear 0.46s / Move 0.40s / Shoot 0.72s / Special 0.82s)"
        FooterRight = "Zero saccade • Prefigure directement SB_11 Frutiger Aero"
        Panels = @(
            @{ Title = "Idle — Levitation en S"; Time = "0.00-2.40s"; Badge = "COURBE EN S"; Arrow = "idle_sway"; Line1 = "Stem balancier lent • Hat halo flotte (+0.028m)"; Line2 = "Appear 0.46s / Move 0.40s • Nenuphar ancre gw2-22/23" },
            @{ Title = "Anticipation — Rassemblement"; Time = "0.00->0.065s"; Badge = "SQUASH"; Arrow = "squash_down"; Line1 = "Limbs cristaux convergent (+14 deg) • Stem -9 deg"; Line2 = "Preparation fluide gw1-04 avant ouverture" },
            @{ Title = "Attaque — Tir Gel & Orb"; Time = "Shoot 0.72s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Petales & Limbs s'ouvrent • Tir depuis Muzzle_Core/Orb_Top"; Line2 = "Eclat cyan net <=4 part., 0 brouillard opaque" },
            @{ Title = "Soin / Special — Couronne"; Time = "Special 0.82s"; Badge = "OVERSHOOT"; Arrow = "stretch_up"; Line1 = "Stem +8% hauteur + ouverture radiale Zone Gel +20%"; Line2 = "Transposition gw1-05 : ShockRing sol court 0.34s" },
            @{ Title = "Degats & Ralentissement"; Time = "Hit 0.42s"; Badge = "RECOIL"; Arrow = "recoil_back"; Line1 = "Bascule amortie -12 deg, petales replies en garde"; Line2 = "Miroitement flat shading bfn-47 en pose lente 0.45x" },
            @{ Title = "Mort (PDeath) & Victoire"; Time = "0.42s / 1.60s"; Badge = "REVERENCE"; Arrow = "stretch_fwd"; Line1 = "Victory reverence gracieuse (gw2-31) • PDeath repli"; Line2 = "Retour strict CFrame.identity sans saut brusque" }
        )
    },
    @{
        File = "SB_07_ZombieBasique.png"
        Folder = "SB_07_ZombieBasique"
        Title = "SB_07 — ZOMBIE BASIQUE (Pilote 7 • 17 Os Mesh_Body Continu)"
        Subtitle = "Bone.Transform Model-Space (-X Avant) • Walk_V2 1.133s (56/44%) • ZHit 0 Highlight & ZDeath Shrink"
        ArchTag = "ARMATURE 17 OS CONTINU"
        GwRefs = "Ref GW transposees : gw1-10, gw1-11, gw1-09, bfn-37, bfn-45"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : ZombieBasique (Idle 1.20s / ZSpawn 0.50s / Walk 1.133s / Bite 0.70s / ZReact 0.72s)"
        FooterRight = "ZHit flash SurfaceAppearance 0.075s (0 Highlight, 0 blanc) • ZDeath shrink 0.18s"
        Panels = @(
            @{ Title = "Idle & ZSpawn — Asymetrie"; Time = "1.20s / 0.50s"; Badge = "ASYMETRIE"; Arrow = "idle_sway"; Line1 = "Idle 1.20s (Spine -11 deg, bras 34/14 deg) • ZSpawn 0.50s"; Line2 = "Transposition gw1-10/11 : genoux flechis permanents" },
            @{ Title = "Walk_V2 — Boiterie 56/44%"; Time = "0.00-1.133s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Boiterie asymetrique 56/44% • Bras L68 / R48 deg"; Line2 = "1 maillage continu 17 os : aucune couture cassee" },
            @{ Title = "ZAnticipate & Morsure Bite"; Time = "0.32s / 0.70s"; Badge = "SQUASH->STRETCH"; Arrow = "stretch_fwd"; Line1 = "ZAnticipate 0.32s (-0.16st) -> Bite 0.70s (+0.26st)"; Line2 = "Coups de griffes + secousse de tete avant retour" },
            @{ Title = "Degats — Sursaut ZHit"; Time = "0.18s / 0.075s"; Badge = "RECOIL (0 HIGHLIGHT)"; Arrow = "recoil_back"; Line1 = "Sursaut additif Head +0.34rad • Flash Corail (255,105,90)"; Line2 = "Charte §3.4 : jamais lerp vers (1,1,1), 0 Highlight" },
            @{ Title = "Frozen, BuffReact & ZReact"; Time = "0.38s / 0.72s"; Badge = "BUFF & DOUBLE-FLEX"; Arrow = "squash_down"; Line1 = "IsFrozen 0.48x • BuffReact 0.38s • ZReact 0.72s double-flex"; Line2 = "Double-flex bancal bfn-45 + regard biceps gauche" },
            @{ Title = "Mort — Chute & Shrink-Pop"; Time = "0.80s + 0.18s"; Badge = "OVERSHOOT + SHRINK"; Arrow = "recoil_back"; Line1 = "Pelvis +84 deg, yaw +14 deg chute dos en X (gw1-09)"; Line2 = "Shrink-pop 0.18s progressif a t+0.62s (0 vanish sec)" }
        )
    },
    @{
        File = "SB_08_HerbesCriardes.png"
        Folder = "SB_08_HerbesCriardes"
        Title = "SB_08 — HERBES CRIARDES : PANIQUILLE (6 Etats Complets)"
        Subtitle = "Hold ProximityPrompt 0.35s + ClickDetector • Invariant Annulation Strict 0.0000 st • Vrille Client 0.38s"
        ArchTag = "6 ETATS PANIQUILLE"
        GwRefs = "Ref GW transposees : bfn-35, bfn-40, bfn-46, bfn-48, gw2-17"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : WeedFarmService + VFXManager (Idle / Cri / Panique / Arrachage / Recompense / Disparition)"
        FooterRight = "Annulation Hold -> stopActiveWeedHold restaure exactement 0.0000 st"
        Panels = @(
            @{ Title = "1. Idle — Fremissement"; Time = "Loop Client"; Badge = "ETAT 1 : IDLE"; Arrow = "idle_sway"; Line1 = "Roots_Mound fixe • Body tasse (scale 1.02,1.02,0.96)"; Line2 = "Desactive >90st & mode Leger (0 trafic reseau)" },
            @{ Title = "2. Cri — Hold 0.35s"; Time = "0.00->0.35s"; Badge = "STRETCH"; Arrow = "stretch_up"; Line1 = "Mouth_Jaw +38 deg grand ouvert (bfn-46) + vibration"; Line2 = "PromptButtonHoldBegan -> cri pitche selon rarete" },
            @{ Title = "3. Panique — Annulation Safe"; Time = "Hold Cancel"; Badge = "SQUASH (0.0000 st)"; Arrow = "squash_down"; Line1 = "Oscillation +-14 deg rasante (bfn-40) si menace/hold"; Line2 = "INVARIANT : PromptButtonHoldEnded -> reset 0.0000 st" },
            @{ Title = "4. Arrachage — Vrille"; Time = "0.38s"; Badge = "STRETCH + SPIN"; Arrow = "spin_ccw"; Line1 = "Clone client vrille +145 deg + anneau terre discret"; Line2 = "Transposition gw2-17 : silhouette comique immediate" },
            @{ Title = "5. Recompense — Orbes & Bulles"; Time = "0.14s Pop"; Badge = "OVERSHOOT"; Arrow = "stretch_up"; Line1 = "<=7 SparkleBubble + bulles UIScale bounce (+$/+Gear)"; Line2 = "Borne par MAX_ACTIVE_BILLBOARDS (28 Eleve / 14 Leger)" },
            @{ Title = "6. Disparition — Shrink-Pop"; Time = "0.18s"; Badge = "CLEAN RESET"; Arrow = "squash_down"; Line1 = "Reduction propre 1.0 -> 0.0 puis Debris cleanup"; Line2 = "0 particule residuelle, terrain 100% propre" }
        )
    },
    @{
        File = "SB_09_Labo_Greffe_Hybride.png"
        Folder = "SB_09_Labo_Greffe_Hybride"
        Title = "SB_09 — MOMENTS SPECIAUX (1/3) : LABO 3D, GREFFE & HYBRIDE"
        Subtitle = "OrganViewportPreview (ViewportFrame + WorldModel) • 0 ParticleEmitter • Anneaux & Eclats 3D Neon • Trove"
        ArchTag = "VIEWPORTFRAME 3D"
        GwRefs = "Ref GW transposees : gw1-13, gw1-14, gw2-27, gw2-29"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : OrganViewportPreview (Assemble / Explode / GraftOut / GraftIn / Birth / DNA Rings)"
        FooterRight = "Reset Trove garanti si fermeture < 0.4s • Boutons/X >=12px marge"
        Panels = @(
            @{ Title = "1. Hero Framing Labo (22 deg)"; Time = "Idle Spin"; Badge = "HERO 22 DEG"; Arrow = "idle_sway"; Line1 = "Socle ardoise • Yaw initial 22 deg (gw1-13)"; Line2 = "skipRig=true dans WorldModel pour pivots libres" },
            @{ Title = "2. Vue Eclatee (Back.Out)"; Time = "0.06s + 0.32s"; Badge = "STRETCH"; Arrow = "orbit_in"; Line1 = "Micro-tremble 0.06s -> EXPLODE_OFFSETS Back.Out"; Line2 = "6 pilules ExplodedLabel_* anti-chevauchement" },
            @{ Title = "3. Greffe Out — Ejection"; Time = "0.07s + 0.26s"; Badge = "SQUASH"; Arrow = "spin_ccw"; Line1 = "Pullback 0.07s -> sortie tournoyante 0.26s Back.In"; Line2 = "Anneau socket cyan 3D (0 ParticleEmitter!)" },
            @{ Title = "4. Greffe In — Squash Pop"; Time = "0.28s + 0.14s"; Badge = "OVERSHOOT"; Arrow = "orbit_in"; Line1 = "Nouvel organe entre Back.Out + squash 3D 0.14s"; Line2 = "Halo socket or 3D au verrouillage exact" },
            @{ Title = "5. Naissance Hybride Spirale"; Time = "0.46s + 0.05s"; Badge = "STRETCH + SPIN"; Arrow = "spin_ccw"; Line1 = "6 organes convergent en cascade (+0.05s stagger)"; Line2 = "Cadrage focal gw2-27 vers le Core hybride" },
            @{ Title = "6. Hybride — Triple ADN 3D"; Time = "0.45s"; Badge = "TRIPLE ADN 3D"; Arrow = "orbit_in"; Line1 = "3 anneaux neon Or/Cyan + 10 eclats etoiles 3D"; Line2 = "Flash GoldBg module (jamais blanc pur #FFFFFF)" }
        )
    },
    @{
        File = "SB_10_BossStomp_CoupDeJus_Orbes.png"
        Folder = "SB_10_BossStomp_CoupDeJus_Orbes"
        Title = "SB_10 — MOMENTS SPECIAUX (2/3) : COUP DE JUS, BOSS STOMP & ORBES"
        Subtitle = "Survoltage 4s • ZombieBoss 17 Os Arrivee/Stomp • TriggerStunAt Plante • Orbes Paraboliques (HUD <= 1.26x)"
        ArchTag = "CHARTE NIV. 4 (B)"
        GwRefs = "Ref GW transposees : gw1-05, gw2-21, gw2-25, gw2-32, bfn-39, bfn-50, bfn-51"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : CombatEngine + BossService + VFXManager (JB 4s / Arrival / Windup / Slam / Stun+Orbs / Reset)"
        FooterRight = "Mode Leger : 0 CameraShake, vignette >= 0.86 Transp • Pulse HUD <= 1.26x"
        Panels = @(
            @{ Title = "1. Coup de Jus — Survoltage"; Time = "JB 4.00s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Clip JB + squash 1.20x + rubans electric cyan/or"; Line2 = "Visibilite 100% conservee devant la plante" },
            @{ Title = "2. Boss Arrivee — Wide Stance"; Time = "Arrival"; Badge = "HEAVY STANCE"; Arrow = "squash_down"; Line1 = "ZombieBoss ecart large (bfn-51) + double anneau"; Line2 = "Micro-shake 0.38s Eleve (0 en Leger)" },
            @{ Title = "3. Boss Stomp — Levee Lourde"; Time = "0.00->0.38s"; Badge = "STRETCH"; Arrow = "stretch_up"; Line1 = "Arms +140 deg haut, Pelvis +0.07m, Thigh.L +36 deg"; Line2 = "Contraste echelle bfn-50 : anticipation lisible" },
            @{ Title = "4. Boss Stomp — Slam & Onde"; Time = "0.38->0.58s"; Badge = "BOSS SLAM"; Arrow = "boss_slam"; Line1 = "Double ShockRing pourpre/or + BossShockBeam"; Line2 = "Vignette bordure >=0.76 transp (0 mur opaque)" },
            @{ Title = "5. Plante Etourdie & Orbes"; Time = "0.14s / 2.20st"; Badge = "OVERSHOOT"; Arrow = "orbit_in"; Line1 = "TriggerStunAt tremble Motor6D • Arc orbes 2.20 st"; Line2 = "BrainCash vert/or + Gear cyan avec anneau rotatif" },
            @{ Title = "6. Aimantation HUD & Reset"; Time = "+5.00s"; Badge = "PULSE <= 1.26x"; Arrow = "idle_sway"; Line1 = "Filtre strict isOwner==true • Badge pulse <= 1.26x"; Line2 = "GetActiveVFXCount()==0 & CFrame.identity a +5s" }
        )
    },
    @{
        File = "SB_11_FrutigerAero_Variantes.png"
        Folder = "SB_11_FrutigerAero_Variantes"
        Title = "SB_11 — MOMENTS SPECIAUX (3/3) : VARIANTES FUTURES FRUTIGER AERO"
        Subtitle = "Memes Rigs 6 Organes & Budgets Reseau (< 2 Ko/s) • Rebonds Aquatiques / Elastiques & Micro-Bulles Glossy"
        ArchTag = "MEMES RIGS 6 ORGANES"
        GwRefs = "Ref GW transposees : gw2-19, gw2-22, gw2-33, bfn-47"
        FooterLeft = "Brainrot Garden M2A • Mapping exact : FrutigerAeroAnimMod (Aquatic Idle / Water Squash / Aqua Wave / Gel Bounce / Bright Test / Reset)"
        FooterRight = "Zero nouvel os • Zero ScaleTo() 60 FPS • Compatible fond clair 800x360"
        Panels = @(
            @{ Title = "1. Idle Aquatique — Flottaison"; Time = "Loop 2.20s"; Badge = "FLOTTAISON"; Arrow = "idle_sway"; Line1 = "Courbe sinus adoucie sur Stem/Limbs/Hat (+0.042m)"; Line2 = "2-3 micro-bulles glossy montantes (<=90st)" },
            @{ Title = "2. Anticipation — Goutte d'Eau"; Time = "0.00->0.065s"; Badge = "SQUASH"; Arrow = "squash_down"; Line1 = "Compression souple via Motor6D.C0 (0 ScaleTo!)"; Line2 = "Anneau aqua fin au pied + courbure elastique" },
            @{ Title = "3. Action — Onde Verre / Eau"; Time = "0.065->0.34s"; Badge = "STRETCH"; Arrow = "stretch_fwd"; Line1 = "Deploiement fluide +14 deg + <=5 bulles cyan/or"; Line2 = "Transposition gw2-19 : reflet net sans masquer" },
            @{ Title = "4. Overshoot — Rebond Gelatine"; Time = "0.34->0.72s"; Badge = "OVERSHOOT + HAT"; Arrow = "recoil_back"; Line1 = "Double amorti elastique + Hat lag allonge 0.045s"; Line2 = "Signature tactile aquatique sur rig existant" },
            @{ Title = "5. Test Contraste Fond Clair"; Time = "800x360 UI"; Badge = "CONTRASTE OK"; Arrow = "idle_sway"; Line1 = "Lisibilite validee sur ciel aqua lumineux (gw2-33)"; Line2 = "Contour sombre & couleurs vives (0 white-out)" },
            @{ Title = "6. Invariant Rig & Retour Zero"; Time = "CFrame.identity"; Badge = "0 MODIF RIG"; Arrow = "stretch_up"; Line1 = "100% compatible Hybrides + UnreliableRemote <2 Ko/s"; Line2 = "Switch theme sans casser PlantAnimationController" }
        )
    }
)

$RejectedSheets = @(
    @{
        File = "REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png"
        Folder = "REJET_01_Rafflesia_Statue_Raide"
        Title = "REJET_01 — VETO JUGE & TECHNIQUE : BROUILLON STATUE RAIDE (RAFFLESIA)"
        Subtitle = "Preuve archivee Veto -> Refonte (Remplace par SB_01_RafflesiaToxique.png)"
        FooterLeft = "Archivage M2A — Candidate 0 / Brouillon Raide rejete par Agent Juge Beaute + Agent Technique"
        FooterRight = "CORRECTION APPLIQUEE -> Voir SB_01_RafflesiaToxique.png"
        Panels = @(
            @{ Title = "1. Idle Statue Figee (0 deg)"; Time = "INTERDIT"; Badge = "VETO JUGE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Aucune respiration, Base/Stem/Hat a 0.00 deg"; Line2 = "Viole Pilier 1 GW (gw1-06/bfn-46) : plante morte sans ame" },
            @{ Title = "2. Tir Instantane (0.000s Anticip.)"; Time = "INTERDIT"; Badge = "VETO CRITIQUE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Core avance seul sans anticipation ni contrepoids"; Line2 = "Viole Charte Niv. 4 (0.075s requis) & contrepoids bfn-38" },
            @{ Title = "3. Model:ScaleTo() a 60 FPS"; Time = "CASSE RIG"; Badge = "VETO TECHNIQUE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Deforme les proportions et casse Motor6D.C0"; Line2 = "Interdit strict Charte §3.2 : utiliser Base/Stem C0" },
            @{ Title = "4. Hat Flottant Decorelle"; Time = "CASSE RIG"; Badge = "VETO TECHNIQUE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Couronne saute verticalement sans suivi retarde"; Line2 = "Remplace par lissage dephase 0.035s dans SB_01" }
        )
    },
    @{
        File = "REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png"
        Folder = "REJET_02_HeadDrift_Et_VFX_Bloquant"
        Title = "REJET_02 — VETO TECHNIQUE & CHARTE : HEAD DRIFT + FUMEE BLOQUANTE"
        Subtitle = "Preuve archivee Veto -> Refonte (Remplace par SB_04 & SB_05)"
        FooterLeft = "Archivage M2A — Violation LOCKED_HEAD_SPECIES & Interdits Charte Niveau 4 §5"
        FooterRight = "CORRECTION APPLIQUEE -> Voir SB_04 & SB_05"
        Panels = @(
            @{ Title = "1. MaisPopcorn : Head Drift"; Time = "BUG VISUEL"; Badge = "VETO TECHNIQUE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Head debloque -> lunettes 3D glissent hors du Core"; Line2 = "Contrat LOCKED_HEAD_SPECIES=true obligatoire sur MaisPopcorn" },
            @{ Title = "2. Fumee Opaque + ShockRing Tir"; Time = "CHARTE §5"; Badge = "VETO CHARTE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Boule grise opaque + anneau rouge sur tir normal"; Line2 = "Cache les zombies en 800x360 + allowGroundRingNormalShot=false" },
            @{ Title = "3. Dionee : Coup Sec Sans Arc C"; Time = "INTERDIT"; Badge = "VETO JUGE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Tete tourne seule sans Stem ni contre-balancier Limbs"; Line2 = "Viole gw1-07/gw1-09 : aucune sensation de morsure puissante" },
            @{ Title = "4. Flash Blanc Pur (1,1,1)"; Time = "INTERDIT"; Badge = "VETO CHARTE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Emission blanc pur aveuglante sur modele"; Line2 = "Interdit Charte §5.5 : utiliser teinte vive modulee 0.075s" }
        )
    },
    @{
        File = "REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png"
        Folder = "REJET_03_ZombieBasique_Symetrique_Et_Sec"
        Title = "REJET_03 — VETO JUGE BEAUTE : ZOMBIE ROBOTIQUE & MORT SECHE"
        Subtitle = "Preuve archivee Veto -> Refonte (Remplace par SB_07_ZombieBasique.png)"
        FooterLeft = "Archivage M2A — Violation Asymetrie GW (gw1-10/11) & ZDeath Shrink-Pop (Charte §2.4)"
        FooterRight = "CORRECTION APPLIQUEE -> Voir SB_07_ZombieBasique.png"
        Panels = @(
            @{ Title = "1. Idle Robot Symetrique (0 deg)"; Time = "INTERDIT"; Badge = "VETO JUGE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Colonne droite, bras identiques, regard vide"; Line2 = "Viole gw1-10 : un zombie exige cou casse & asymetrie" },
            @{ Title = "2. Marche Jambes Raides"; Time = "INTERDIT"; Badge = "VETO CRITIQUE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Genoux a 0 deg, bras immobiles, pas de roulis"; Line2 = "Viole gw1-11 : flexion genoux + bras tendus asymetriques" },
            @{ Title = "3. Hit Flash Blanc + Highlight"; Time = "INTERDIT"; Badge = "VETO CHARTE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Lerp vers (1,1,1) + Highlight (limite 31 moteur)"; Line2 = "Remplace par SurfaceAppearance Corail (255,105,90) 0.075s" },
            @{ Title = "4. Disparition Seche Sans ZDeath"; Time = "INTERDIT"; Badge = "VETO CHARTE"; Arrow = "veto_cross"; Line1 = "DEFAUT : Mesh disparait d'un coup sans chute ni shrink-pop"; Line2 = "Charte §2.4 : chute dos + shrink-pop progressif 0.18s" }
        )
    }
)

foreach ($s in $FinalSheets) {
    $outP = Join-Path $FinalDir $s.File
    Compose-Sheet $s $outP $false
}

foreach ($s in $RejectedSheets) {
    $outP = Join-Path $RejectedDir $s.File
    Compose-Sheet $s $outP $true
}

Write-Output "ALL_STORYBOARD_SHEETS_COMPOSED_OK"
