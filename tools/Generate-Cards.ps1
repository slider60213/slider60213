
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$assets=Join-Path $root 'assets'
function B([string]$c){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($c))}
function NewCanvas([int]$h){
  $bmp=[Drawing.Bitmap]::new(2200,($h*2),[Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g=[Drawing.Graphics]::FromImage($bmp)
  $g.ScaleTransform(2.0,2.0)
  $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $g.Clear([Drawing.Color]::Transparent)
  return @($bmp,$g)
}
function Rounded($g,[int]$x,[int]$y,[int]$w,[int]$h,[int]$r,[string]$fill,[string]$border){
  $path=[Drawing.Drawing2D.GraphicsPath]::new();$d=2*$r
  $path.AddArc($x,$y,$d,$d,180,90);$path.AddArc(($x+$w-$d),$y,$d,$d,270,90)
  $path.AddArc(($x+$w-$d),($y+$h-$d),$d,$d,0,90);$path.AddArc($x,($y+$h-$d),$d,$d,90,90);$path.CloseFigure()
  $brush=B $fill;$pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml($border),1.6)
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
function Arrow($g,[int]$top,[int]$bottom,[string]$color){
  $pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml($color),3)
  $pen.StartCap=[Drawing.Drawing2D.LineCap]::Round
  $g.DrawLine($pen,550,$top,550,($bottom-8))
  $g.DrawLine($pen,539,($bottom-17),550,($bottom-5))
  $g.DrawLine($pen,561,($bottom-17),550,($bottom-5))
  $pen.Dispose()
}
$themes=@{
  light=@{surface='#F6F8FA'; border='#D0D7DE'; ink='#24292F'; muted='#57606A'; arrow='#8C959F'; title='#24292F'; blue='#0969DA'; blueFill='#DDF4FF'; amber='#9A6700'; amberFill='#FFF8C5'}
  dark=@{surface='#161B22'; border='#30363D'; ink='#E6EDF3'; muted='#8B949E'; arrow='#6E7681'; title='#E6EDF3'; blue='#58A6FF'; blueFill='#172B42'; amber='#E3B341'; amberFill='#302A19'}
}
foreach($mode in @('light','dark')){
  $t=$themes[$mode]
  foreach($card in $cards){
    $n=[int]$card.id.Substring(0,2)
    $accent=if($n -eq 4){$t.amber}else{$t.blue}
    $result=if($n -eq 4){$t.amberFill}else{$t.blueFill}
    $leading=if($n -gt 0){36}else{0}
    $canvas=NewCanvas (188+$leading);$bmp=$canvas[0];$g=$canvas[1]
    if($leading){Arrow $g 3 33 $t.arrow}
    $y=4+$leading
    Rounded $g 3 $y 1094 103 12 $t.surface $t.border
    T $g ($card.id.Substring(0,2)+'  '+$card.title) 28 ($y+5) 1038 41 27 $t.title $true
    T $g 'C' 23 ($y+43) 56 56 37 $t.muted $true $true
    T $g $card.c 92 ($y+43) 982 56 33 $t.ink
    $ay=$y+112
    Rounded $g 3 $ay 1094 67 12 $t.surface $t.border
    T $g 'A' 23 ($ay+3) 56 61 37 $t.muted $true $true
    T $g $card.a 92 ($ay+3) 982 61 33 $t.ink
    $name=$card.id+'-'+$mode+'-2x.png'
    $bmp.Save((Join-Path $assets $name),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
    $canvas=NewCanvas 78;$bmp=$canvas[0];$g=$canvas[1]
    Rounded $g 3 3 1094 72 12 $result $accent
    T $g 'R' 23 6 56 66 37 $accent $true $true
    T $g $card.r 92 6 918 66 33 $accent $true
    $pen=[Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml($accent),3)
    $g.DrawLine($pen,1043,50,1064,29);$g.DrawLine($pen,1049,29,1064,29);$g.DrawLine($pen,1064,29,1064,44);$pen.Dispose()
    $bmp.Save((Join-Path $assets ($card.id+'-result-'+$mode+'-2x.png')),[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose()
  }
}