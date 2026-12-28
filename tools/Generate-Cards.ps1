$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$assets=Join-Path $root 'assets'
if(-not(Test-Path -LiteralPath $assets)){New-Item -ItemType Directory -Path $assets | Out-Null}
function Brush([string]$c){return [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($c))}
function Rect($g,[int]$x,[int]$y,[int]$w,[int]$h,[string]$color){$b=Brush $color;$g.FillRectangle($b,$x,$y,$w,$h);$b.Dispose()}
function Txt($g,[string]$s,[int]$x,[int]$y,[int]$size,[string]$color,[bool]$bold=$false,[int]$maxX=1040){
  $style=if($bold){[Drawing.FontStyle]::Bold}else{[Drawing.FontStyle]::Regular}
  $font=[Drawing.Font]::new('Segoe UI',$size,$style,[Drawing.GraphicsUnit]::Pixel)
  $b=Brush $color
  $w=$g.MeasureString($s,$font).Width
  if(($x+$w) -gt $maxX){throw "Text overflow: $s ($w)"}
  $g.DrawString($s,$font,$b,[single]$x,[single]$y);$font.Dispose();$b.Dispose()
}
foreach($card in $cards){
 $bmp=[Drawing.Bitmap]::new(1080,320);$g=[Drawing.Graphics]::FromImage($bmp)
 $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
 $g.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
 $g.Clear([Drawing.ColorTranslator]::FromHtml('#FFFFFF'))
 Rect $g 0 0 1080 72 $card.accent
 Txt $g ($card.id.Substring(0,2)+'  '+$card.title) 30 13 40 '#FFFFFF' $true
 Rect $g 0 72 10 248 $card.accent
 $rows=@($card.c,$card.a,$card.r)
 for($i=0;$i -lt 3;$i++){
  $y=82+$i*76
  if($i -eq 2){Rect $g 10 $y 1070 76 $card.light}
  Rect $g 30 ($y+8) 58 54 $card.accent
  Txt $g (@('C','A','R')[$i]) 43 ($y+11) 36 '#FFFFFF' $true
  Txt $g $rows[$i] 112 ($y+10) 36 '#172B42' ($i -eq 2) 1000
 }
 Txt $g '→' 1008 234 44 $card.accent $true 1070
 $bmp.Save((Join-Path $assets ($card.id+'.png')),[Drawing.Imaging.ImageFormat]::Png)
 $g.Dispose();$bmp.Dispose()
}
