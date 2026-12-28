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
    $leading=if($n -gt 0){36}else{0}
    $h=188+$leading;$y=4+$leading;$ay=$y+112
    $title=E ($card.id.Substring(0,2)+'  '+$card.title);$c=E $card.c;$a=E $card.a;$r=E $card.r
    $arrow=if($leading){'<path d="M550 3 V25 M541 17 L550 27 L559 17" stroke="'+$t.arrow+'" stroke-width="2.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'}else{''}
    $font='system-ui, -apple-system, BlinkMacSystemFont, Segoe UI, Arial, sans-serif'
    $svg=@"
<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="$h" viewBox="0 0 1100 $h" role="img" aria-label="$title">
  $arrow
  <g shape-rendering="geometricPrecision" stroke-width="1.8">
    <rect x="3" y="$y" width="1094" height="103" rx="8" fill="$($t.surface)" stroke="$($t.border)"/>
    <rect x="3" y="$ay" width="1094" height="67" rx="8" fill="$($t.surface)" stroke="$($t.border)"/>
  </g>
  <g font-family="$font" text-rendering="geometricPrecision">
    <text x="28" y="$($y+34)" font-size="27" font-weight="700" fill="$($t.ink)">$title</text>
    <text x="51" y="$($y+80)" font-size="37" text-anchor="middle" font-weight="700" fill="$($t.muted)">C</text>
    <text x="92" y="$($y+80)" font-size="33" font-weight="500" fill="$($t.ink)">$c</text>
    <text x="51" y="$($ay+45)" font-size="37" text-anchor="middle" font-weight="700" fill="$($t.muted)">A</text>
    <text x="92" y="$($ay+45)" font-size="33" font-weight="500" fill="$($t.ink)">$a</text>
  </g>
</svg>
"@
    $rsvg=@"
<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="78" viewBox="0 0 1100 78" role="img" aria-label="$r">
  <rect x="3" y="3" width="1094" height="72" rx="8" stroke="$rborder" fill="$result" stroke-width="2"/>
  <g font-family="$font" font-weight="700" fill="$accent" text-rendering="geometricPrecision">
    <text x="51" y="52" font-size="37" text-anchor="middle">R</text>
    <text x="92" y="52" font-size="33">$r</text>
  </g>
  <path d="M1043 50 L1064 29 M1049 29 H1064 V44" stroke="$accent" stroke-width="3" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
</svg>
"@
    [IO.File]::WriteAllText((Join-Path $assets ($card.id+'-'+$mode+'.svg')),$svg,$utf8)
    [IO.File]::WriteAllText((Join-Path $assets ($card.id+'-result-'+$mode+'.svg')),$rsvg,$utf8)
    [void][xml]$svg;[void][xml]$rsvg
  }
}