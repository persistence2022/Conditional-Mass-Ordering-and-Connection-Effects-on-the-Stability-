param(
 [string]$Python='python',
 [string]$OutDirectory,
 [string]$Master,
 [string]$Scene,
 [string]$PowerPointPath,
 [switch]$ExportOnly
)
$ErrorActionPreference='Stop'
if(!$Master){
 $parent=Split-Path $PSScriptRoot -Parent
 $masters=@(Get-ChildItem -LiteralPath $parent -File -Filter '*.pptx' | Where-Object { !$_.Name.StartsWith('~') })
 if($masters.Count -ne 1){throw 'Supply the path of a single native PowerPoint master.'}
 $Master=$masters[0].FullName
}
$Master=(Resolve-Path -LiteralPath $Master).Path
if(!$Scene){$Scene=Join-Path $PSScriptRoot 'scene.json'}
if(!$OutDirectory){$OutDirectory=Join-Path ([IO.Path]::GetTempPath()) ('lattice_drawing_'+[guid]::NewGuid())}
$root=[IO.Path]::GetFullPath($OutDirectory)
if(Test-Path -LiteralPath $root){
 if((Get-ChildItem -LiteralPath $root -Force | Measure-Object).Count -gt 0){throw 'Use an empty output directory.'}
}else{[IO.Directory]::CreateDirectory($root)|Out-Null}
$root=(Resolve-Path -LiteralPath $root).Path.TrimEnd('\')
$dir=$root
$app=$null
$pres=$null
$AUTHORIZED_TARGET_PPTX=$null
$running=@(Get-Process -Name POWERPNT -ErrorAction SilentlyContinue|Select-Object Id,StartTime)
function Get-ColourValue([string]$Code){ return [Convert]::ToInt32($Code.Substring(0,2),16)+256*[Convert]::ToInt32($Code.Substring(2,2),16)+65536*[Convert]::ToInt32($Code.Substring(4,2),16) }
function Get-PointValue($v){return [single]([double]$v*0.75)}
function Assert-TargetFile($p,[string]$f){
 if([IO.Path]::GetFullPath($p.FullName) -ne $f -or !$f.StartsWith($root+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'The presentation is outside the authorised output set.'}
 if($p.ReadOnly -ne 0){throw 'Target is read only.'}
}
function Open-ScopedPresentation($app,$file){
 if(-not [IO.File]::Exists($file)){throw 'Missing target.'}
 foreach($opened in $app.Presentations){if($opened.FullName -eq $file){throw "Target is already open. $file"}}
 $pp=$app.Presentations.Open($file,0,0,0)
 Assert-TargetFile $pp $file
 return $pp
}
function Write-NativeDiagram($pres,$scene){
 $sld=$pres.Slides.Item(1)
 if($pres.Slides.Count -ne 1 -or $sld.Shapes.Count -ne 0){throw 'A blank single slide is required.'}
 $pres.PageSetup.SlideWidth=Get-PointValue $scene.width
 $pres.PageSetup.SlideHeight=Get-PointValue $scene.height
 $groups=@{}
 foreach($e in $scene.elements){
  $s=$null
  if($e.kind -eq 'text'){
   $s=$sld.Shapes.AddTextbox(1,(Get-PointValue $e.x),(Get-PointValue $e.y),(Get-PointValue $e.w),(Get-PointValue $e.h))
   $tf=$s.TextFrame2
   $tf.MarginLeft=0
   $tf.MarginRight=0
   $tf.MarginTop=0
   $tf.MarginBottom=0
   $tf.WordWrap=0
   $tf.AutoSize=0
   $tf.VerticalAnchor=1
   $tr=$tf.TextRange
   $tr.Text=$e.text
   $tr.Font.Name='Times New Roman'
   $tr.Font.Size=Get-PointValue $e.size
   $tr.Font.Bold=0
   if($e.bold){$tr.Font.Bold=-1}
   $tr.Font.Fill.ForeColor.RGB=Get-ColourValue $e.color
   $tr.ParagraphFormat.SpaceBefore=0
   $tr.ParagraphFormat.SpaceAfter=0
   $tr.ParagraphFormat.Alignment=1
   if($e.align -eq 'center'){$tr.ParagraphFormat.Alignment=2}
   $s.TextFrame.AutoSize=0
   $s.Width=Get-PointValue $e.w
   $s.Height=Get-PointValue $e.h
   $s.Left=Get-PointValue $e.x
   $s.Top=Get-PointValue $e.y
  }elseif($e.kind -eq 'line'){
   if($e.arrow -or $e.name -match 'rail|branch|repair_return|coverage|combine|refine|enclosure_join|forces_to'){
    $s=$sld.Shapes.AddConnector(1,(Get-PointValue $e.x),(Get-PointValue $e.y),(Get-PointValue $e.x2),(Get-PointValue $e.y2))
   }else{
    $s=$sld.Shapes.AddLine((Get-PointValue $e.x),(Get-PointValue $e.y),(Get-PointValue $e.x2),(Get-PointValue $e.y2))
   }
   $s.Line.ForeColor.RGB=Get-ColourValue $e.color
   $s.Line.Weight=Get-PointValue $e.width
   if($e.arrow){$s.Line.EndArrowheadStyle=3;$s.Line.EndArrowheadLength=2;$s.Line.EndArrowheadWidth=2}
   if($e.dash){$s.Line.DashStyle=4}
  }elseif($e.kind -eq 'polygon' -or $e.kind -eq 'polyline'){
   $points=$e.points
   $path=$sld.Shapes.BuildFreeform(0,(Get-PointValue $points[0][0]),(Get-PointValue $points[0][1]))
   for($k=1;$k -lt $points.Count;$k++){$path.AddNodes(0,0,(Get-PointValue $points[$k][0]),(Get-PointValue $points[$k][1]))}
   if($e.kind -eq 'polygon'){$path.AddNodes(0,0,(Get-PointValue $points[0][0]),(Get-PointValue $points[0][1]))}
   $s=$path.ConvertToShape()
  }else{
   $kindCode=1
   if($e.kind -eq 'ellipse'){$kindCode=9}
   if($e.kind -eq 'triangle'){$kindCode=7}
   $s=$sld.Shapes.AddShape($kindCode,(Get-PointValue $e.x),(Get-PointValue $e.y),(Get-PointValue $e.w),(Get-PointValue $e.h))
  }
  $s.Name=$e.name
  $s.AlternativeText=$e.name.Replace('_',' ')
  if($e.kind -ne 'line' -and $e.kind -ne 'text'){
   if($e.fill -and $e.fill -ne 'none'){$s.Fill.Solid();$s.Fill.ForeColor.RGB=Get-ColourValue $e.fill}else{$s.Fill.Visible=0}
   if($e.stroke -and $e.stroke -ne 'none'){$s.Line.Visible=-1;$s.Line.ForeColor.RGB=Get-ColourValue $e.stroke;$s.Line.Weight=Get-PointValue $e.width}else{$s.Line.Visible=0}
  }
  $s.Shadow.Visible=0
  if($e.rotation){$s.Rotation=[single]$e.rotation}
  if($e.group){if(-not $groups.ContainsKey($e.group)){$groups[$e.group]=@()};$groups[$e.group]+=$e.name}
 }
 foreach($g in @($groups.Keys|Sort-Object)){
  if($groups[$g].Count -gt 1){$group=$sld.Shapes.Range([object[]]$groups[$g]).Group();$group.Name=$g}
 }
 $sld.NotesPage.Shapes.Placeholders.Item(2).TextFrame.TextRange.Text=$scene.notes
}
function Export-VectorArtwork($slide,$dir,$pres){
 $pad=$slide.Shapes.AddShape(1,0,0,$pres.PageSetup.SlideWidth,$pres.PageSetup.SlideHeight)
 $pad.Fill.Solid();$pad.Fill.ForeColor.RGB=16777215;$pad.Line.Visible=0;$pad.Name='Full_canvas';$pad.ZOrder(1)
 $slide.Export((Join-Path $dir 'rendered.emf'),'EMF')
 $svgdir=Join-Path $dir 'svg_elements'
 New-Item -ItemType Directory -Path $svgdir -Force | Out-Null
 $list=@();$idx=0
 foreach($sh in $slide.Shapes){
  $idx++
  $f=Join-Path $svgdir ('shape_'+$idx.ToString('D3')+'.svg')
  $sh.Export($f,6)
  $list += [PSCustomObject]@{Index=$idx;Name=$sh.Name;File=$f}
 }
 $list|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $dir 'svg_elements.json') -Encoding utf8
 [ordered]@{Width=$pres.PageSetup.SlideWidth/0.75;Height=$pres.PageSetup.SlideHeight/0.75}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $dir 'svg_canvas.json') -Encoding utf8
}

try{
 if($ExportOnly){
  [IO.File]::Copy($Master,(Join-Path $dir 'rendered.pptx'),$false)
 }else{
  & $Python -B -X utf8 (Join-Path $PSScriptRoot 'create_seed.py') $Master $Scene $dir
  if($LASTEXITCODE -ne 0){throw 'Slide preparation failed.'}
 }
 if($running.Count -eq 0){
  if(!$PowerPointPath){$PowerPointPath=Join-Path $env:ProgramFiles 'Microsoft Office\Root\Office16\POWERPNT.EXE'}
  if(Test-Path -LiteralPath $PowerPointPath){
   $start=Start-Process -FilePath $PowerPointPath -ArgumentList '/Automation' -WindowStyle Hidden -PassThru
  }
 }
 for($i=0;$i -lt 26;$i++){try{$app=New-Object -ComObject PowerPoint.Application;break}catch{if($i -eq 25){throw};Start-Sleep -Milliseconds 450}}
 if($null -eq $app){throw 'Microsoft PowerPoint is unavailable.'}
 $existing=@($app.Presentations|ForEach-Object {$_.FullName})
 if(!$ExportOnly){
  $definition=Get-Content -LiteralPath (Join-Path $dir 'scene.json') -Raw -Encoding utf8|ConvertFrom-Json
  $AUTHORIZED_TARGET_PPTX=Join-Path $dir 'native.pptx'
  $pres=Open-ScopedPresentation $app $AUTHORIZED_TARGET_PPTX
  Write-NativeDiagram $pres $definition
  Assert-TargetFile $pres $AUTHORIZED_TARGET_PPTX
  $pres.Save()
  $pres.Close()
  [Runtime.InteropServices.Marshal]::FinalReleaseComObject($pres)|Out-Null
  $pres=$null
  & $Python -B -X utf8 (Join-Path $PSScriptRoot 'insert_office_math.py') $dir
  if($LASTEXITCODE -ne 0){throw 'Office math insertion failed.'}
 }
 $AUTHORIZED_TARGET_PPTX=Join-Path $dir 'rendered.pptx'
 $pres=Open-ScopedPresentation $app $AUTHORIZED_TARGET_PPTX
 Assert-TargetFile $pres $AUTHORIZED_TARGET_PPTX
 if($pres.Slides.Count -ne 1){throw 'Expected one scientific figure.'}
 if(!$ExportOnly){$pres.Save()}
 $slide=$pres.Slides.Item(1)
 $range=$pres.PrintOptions.Ranges.Add(1,1)
 $pres.ExportAsFixedFormat((Join-Path $dir 'rendered.pdf'),2,2,0,1,1,0,$range,4,'',$false,$true,$false,$false,$false)
 Export-VectorArtwork $slide $dir $pres
 $pres.Saved=-1
 $pres.Close()
 [Runtime.InteropServices.Marshal]::FinalReleaseComObject($pres)|Out-Null
 $pres=$null
 & $Python -B -X utf8 (Join-Path $PSScriptRoot 'compose_svg.py') $dir
 if($LASTEXITCODE -ne 0){throw 'Cannot assemble the vector drawing.'}
 Write-Output $dir
}finally{
 if($null -ne $pres -and $pres.FullName -eq $AUTHORIZED_TARGET_PPTX -and $existing -notcontains $pres.FullName){$pres.Saved=-1;$pres.Close();[Runtime.InteropServices.Marshal]::FinalReleaseComObject($pres)|Out-Null}
 if($null -ne $app){[Runtime.InteropServices.Marshal]::FinalReleaseComObject($app)|Out-Null}
}

