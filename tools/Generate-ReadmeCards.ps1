$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$utf8=[Text.UTF8Encoding]::new($false)
function E([string]$s){[Security.SecurityElement]::Escape($s)}
$bannerDir=Join-Path $root 'assets\car-headers'
[void](New-Item -ItemType Directory -Force -Path $bannerDir)
$blocks=foreach($card in $cards){
  $title=$card.id.Substring(0,2)+'. '+$card.title
  $et=E $title
  # Native GitHub HTML strips custom CSS; keep the body selectable and color only the header.
  $bg='#234D72'; $ink='#FFFFFF'
  $svg=@"
<svg xmlns="http://www.w3.org/2000/svg" width="400" height="36" viewBox="0 0 400 36" role="img" aria-label="$et">
<rect width="400" height="36" rx="3" fill="$bg"/>
<text x="12" y="24" font-family="Arial, Helvetica, sans-serif" font-size="17" font-weight="700" fill="$ink">$et</text>
</svg>
"@
  [void][xml]$svg
  [IO.File]::WriteAllText((Join-Path $bannerDir ($card.id+'.svg')),$svg,$utf8)
  $link=E $card.link; $c=E $card.c; $a=E $card.a; $r=E $card.r
@"
<table width="100%">
<tr><td colspan="2" width="1000"><img src="assets/car-headers/$($card.id).svg" width="400" alt="$et"></td></tr>
<tr><td width="50" align="center"><strong>C</strong></td><td width="950">$c</td></tr>
<tr><td align="center"><strong>A</strong></td><td>$a</td></tr>
<tr><td align="center"><strong>R</strong></td><td><strong><a href="$link">$r &#8599;</a></strong></td></tr>
</table>
"@
}
$path=Join-Path $root 'README.md'
$md=[IO.File]::ReadAllText($path)
$first=$md.IndexOf('<table width="100%">',$md.IndexOf('# FROM LEGACY SYSTEMS'))
$end=$md.IndexOf('Truchas 2.0.0 and 2.5.3 are laboratory solver versions',$first)
if($first -lt 0 -or $end -lt $first){throw 'CAR section not found'}
$body=$blocks -join "`n`n<p align=`"center`">&#8595;</p>`n`n"
$md=$md.Substring(0,$first)+$body+"`n`n"+$md.Substring($end)
[IO.File]::WriteAllText($path,$md,$utf8)
