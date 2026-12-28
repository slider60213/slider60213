$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$cards=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'cards.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$assets=Join-Path $root 'assets'
$utf8=[Text.UTF8Encoding]::new($false)
function E([string]$s){[Security.SecurityElement]::Escape($s)}
$themes=@{
  light=@{surface='#F6F8FA';border='#AFB8C1';ink='#1F2328';muted='#424A53';arrow='#57606A';blue='#0550AE';blueFill='#DDF4FF';blueBorder='#0969DA';amber='#7D4E00';amberFill='#FFF8C5';amberBorder='#9A6700'}
  dark=@{surface='#161B22';border='#484F58';ink='#F0F6FC';muted='#B1BAC4';arrow='#8B949E';blue='#79C0FF';blueFill='#172B42';blueBorder='#58A6FF';amber='#F2CC60';amberFill='#302A19';amberBorder='#D29922'}
}
foreach($mode in @('light','dark')){
  $t=$themes[$mode]
  foreach($card in $cards){
    $n=[int]$card.id.Substring(0,2)
    $accent=if($n -eq 4){$t.amber}else{$t.blue}
    $result=if($n -eq 4){$t.amberFill}else{$t.blueFill}
    $rborder=if($n -eq 4){$t.amberBorder}else{$t.blueBorder}
    $leading=if($n -gt 0){28}else{0}
    $h=135+$leading;$y=3+$leading;$ay=$y+79
    $title=E ($card.id.Substring(0,2)+'  '+$card.title);$c=E $card.c;$a=E $card.a;$r=E $card.r
   $arrow=if($leading){'<path d="M550 3 V19 M542 13 L550 21 L558 13" stroke="'+$t.arrow+'" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'}else{''}
    $font='system-ui, -apple-system, BlinkMacSystemFont, Segoe UI, Arial, sans-serif'
    $svg=@"
<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="$h" viewBox="0 0 1100 $h" role="img" aria-label="$title">
 $arrow
  <g shape-rendering="geometricPrecision" stroke-width="1.8">
    <rect x="3" y="$y" width="1094" height="128" rx="10" fill="$($t.surface)" stroke="$($t.border)"/>
    <path d="M22 $($y+42) H1078 M22 $($y+83) H1078" stroke="$($t.border)" opacity="0.55" stroke-width="1"/>
  </g>
  <g font-family="$font" text-rendering="geometricPrecision">
    <text x="24" y="$($y+29)" font-size="24" font-weight="700" fill="$($t.ink)">$title</text>
    <text x="45" y="$($y+70)" font-size="26" text-anchor="middle" font-weight="700" fill="$($t.muted)">C</text>
    <text x="82" y="$($y+70)" font-size="25" font-weight="400" fill="$($t.ink)">$c</text>
    <text x="45" y="$($y+110)" font-size="26" text-anchor="middle" font-weight="700" fill="$($t.muted)">A</text>
    <text x="82" y="$($y+110)" font-size="25" font-weight="400" fill="$($t.ink)">$a</text>
  </g>
</svg>
"@
    $rsvg=@"
<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="55" viewBox="0 0 1100 55" role="img" aria-label="$r">
  <rect x="3" y="3" width="1094" height="49" rx="10" stroke="$rborder" fill="$result" stroke-width="2"/>
  <g font-family="$font" font-weight="700" fill="$accent" text-rendering="geometricPrecision">
    <text x="45" y="36" font-size="26" text-anchor="middle">R</text>
    <text x="82" y="36" font-size="25">$r</text>
  </g>
  <path d="M1046 35 L1063 18 M1051 18 H1063 V30" stroke="$accent" stroke-width="3" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
</svg>
"@
    $svg=[regex]::Replace($svg,'(?m)^\s+$','')
    [IO.File]::WriteAllText((Join-Path $assets ($card.id+'-'+$mode+ '-compact.svg')),$svg,$utf8)
    [IO.File]::WriteAllText((Join-Path $assets ($card.id+'-result-'+$mode+ '-compact.svg')),$rsvg,$utf8)
    [void][xml]$svg;[void][xml]$rsvg
  }
}