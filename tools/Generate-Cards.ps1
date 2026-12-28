
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$assets=Join-Path $root 'assets'
function B([string]$c){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($c))}
function NewCanvas([int]$h){
  $bmp=[Drawing.Bitmap]::new(1100,$h,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g=[Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $g.Clear([Drawing.Color]::Transparent)
  return @($bmp,$g)
}
function Rounded($g,[int]$x,[int]$y,[int]$w,[int]$h,[int]$r,[string]$fill,[string]$border){
  $path=[Drawing.Drawing2D.GraphicsPath]::new();$d=2*$r
  $path.AddArc($x,$y,$d,$d,180,90);$path.AddArc(($x+$w-$d),$y,$d,$d,270,90)
  $path.AddArc(($x+$w-$d),($y+$h-$d),$d,$d,0,90);$path.AddArc($x,($y+$h-$d),$d,$d,90,90);$path.CloseFigure()
  $brush=B $fill;$pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml($border),3)
  $g.FillPath($brush,$path);$g.DrawPath($pen,$path);$brush.Dispose();$pen.Dispose();$path.Dispose()
}
function T($g,[string]$s,[single]$x,[single]$y,[single]$w,[single]$h,[int]$size,[string]$color,[bool]$bold=$false,[bool]$center=$false){
  $style=if($bold){[Drawing.FontStyle]::Bold}else{[Drawing.FontStyle]::Regular}
  $font=[Drawing.Font]::new('Segoe UI',$size,$style,[Drawing.GraphicsUnit]::Pixel)
  $brush=B $color;$fmt=[Drawing.StringFormat]::new()
  $fmt.Alignment=if($center){[Drawing.StringAlignment]::Center}else{[Drawing.StringAlignment]::Near}
  $fmt.LineAlignment=[Drawing.StringAlignment]::Center
  $fmt.FormatFlags=[Drawing.StringFormatFlags]::NoWrap
  $rect=[Drawing.RectangleF]::new($x,$y,$w,$h)
  $measure=$g.MeasureString($s,$font,[int]::MaxValue)
  if($measure.Width -gt $w){throw "Width overflow $s : $($measure.Width) > $w"}
  if($measure.Height -gt $h+2){throw "Overflow $s : $($measure.Height) > $h"}
  $g.DrawString($s,$font,$brush,$rect,$fmt)
  $brush.Dispose();$font.Dispose();$fmt.Dispose()
}
function Arrow($g,[int]$top,[int]$bottom){
  $pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#8794A6'),4)
  $pen.StartCap=[Drawing.Drawing2D.LineCap]::Round
  $g.DrawLine($pen,550,$top,550,($bottom-8))
  $g.DrawLine($pen,539,($bottom-17),550,($bottom-5))
  $g.DrawLine($pen,561,($bottom-17),550,($bottom-5))
  $pen.Dispose()
}
foreach($card in $cards){
  $n=[int]$card.id.Substring(0,2)
  $leading=if($n -gt 1){46}else{0}
  $canvas=NewCanvas (216+$leading);$bmp=$canvas[0];$g=$canvas[1]
  if($leading){Arrow $g 5 40}
  $y=6+$leading
  Rounded $g 12 $y 1076 116 23 $card.light $card.accent
  T $g ($card.id.Substring(0,2)+'  '+$card.title) 36 ($y+3) 1010 44 30 $card.accent $true
  T $g 'C' 34 ($y+42) 58 67 44 $card.accent $true $true
  T $g $card.c 108 ($y+42) 943 67 36 '#172B42'

  $ay=$y+126
  Rounded $g 12 $ay 1076 80 23 $card.light $card.accent
  T $g 'A' 34 ($ay+4) 58 72 44 $card.accent $true $true
  T $g $card.a 108 ($ay+4) 943 72 36 '#172B42'

  $bmp.Save((Join-Path $assets ($card.id+'.png')),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
  $canvas=NewCanvas 94;$bmp=$canvas[0];$g=$canvas[1]
  Rounded $g 12 3 1076 88 23 $card.accent $card.accent
  T $g 'R' 34 7 58 80 44 '#FFFFFF' $true $true
  T $g $card.r 108 7 908 80 36 '#FFFFFF' $true
  $pen=[Drawing.Pen]::new([Drawing.Color]::White,4)
  $g.DrawLine($pen,1030,61,1056,35);$g.DrawLine($pen,1039,35,1056,35);$g.DrawLine($pen,1056,35,1056,52);$pen.Dispose()
  $bmp.Save((Join-Path $assets ($card.id+'-result.png')),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
}