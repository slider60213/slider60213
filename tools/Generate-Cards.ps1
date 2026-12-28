
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$assets=Join-Path $root 'assets'
function B([string]$c){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($c))}
function NewCanvas([int]$h){
  $bmp=[Drawing.Bitmap]::new(760,$h,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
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
  $rect=[Drawing.RectangleF]::new($x,$y,$w,$h)
  $measure=$g.MeasureString($s,$font,[int]$w)
  if($measure.Height -gt $h+2){throw "Overflow $s : $($measure.Height) > $h"}
  $g.DrawString($s,$font,$brush,$rect,$fmt)
  $brush.Dispose();$font.Dispose();$fmt.Dispose()
}
function Arrow($g,[int]$top,[int]$bottom){
  $pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#8794A6'),4)
  $pen.StartCap=[Drawing.Drawing2D.LineCap]::Round
  $g.DrawLine($pen,380,$top,380,($bottom-8))
  $g.DrawLine($pen,369,($bottom-17),380,($bottom-5))
  $g.DrawLine($pen,391,($bottom-17),380,($bottom-5))
  $pen.Dispose()
}
foreach($card in $cards){
  $n=[int]$card.id.Substring(0,2)
  $leading=if($n -in @(2,3,4)){40}else{0}
  $canvas=NewCanvas (350+$leading);$bmp=$canvas[0];$g=$canvas[1]
  if($leading){Arrow $g 0 38}
  $y=8+$leading
  Rounded $g 16 $y 728 158 26 $card.light $card.accent
  T $g ($card.id.Substring(0,2)+'  '+$card.title) 40 ($y+3) 680 49 30 $card.accent $true
  T $g 'C' 42 ($y+54) 55 88 49 $card.accent $true $true
  T $g $card.c 112 ($y+50) 600 100 36 '#172B42'
  Arrow $g ($y+160) ($y+196)
  $ay=$y+198
  Rounded $g 16 $ay 728 122 26 $card.light $card.accent
  T $g 'A' 42 ($ay+10) 55 102 49 $card.accent $true $true
  T $g $card.a 112 ($ay+9) 600 104 36 '#172B42'
  Arrow $g ($ay+124) ($ay+144)
  $bmp.Save((Join-Path $assets ($card.id+'.png')),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
  $canvas=NewCanvas 136;$bmp=$canvas[0];$g=$canvas[1]
  Rounded $g 16 3 728 130 26 $card.accent $card.accent
  T $g 'R' 42 12 55 110 49 '#FFFFFF' $true $true
  T $g $card.r 112 13 548 110 36 '#FFFFFF' $true
  # External navigation icon (vector, not a font glyph).
  $pen=[Drawing.Pen]::new([Drawing.Color]::White,4)
  $g.DrawLine($pen,678,81,704,55);$g.DrawLine($pen,687,55,704,55);$g.DrawLine($pen,704,55,704,72);$pen.Dispose()
  $bmp.Save((Join-Path $assets ($card.id+'-result.png')),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
}
