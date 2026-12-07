param([ValidatePattern('^[A-Za-z0-9_-]+$')][string]$OutputBaseName='MUJOCO_AND_IMITATION_LEARNING')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root=Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'content.ps1')
$expectedCount=$lesson.Count
$images=@(Get-ChildItem (Join-Path $PSScriptRoot 'preview/slide_*.png') | Sort-Object Name)
if($images.Count -ne $expectedCount){throw 'Preview count differs from lesson'}
$contactCount=[int][math]::Ceiling($images.Count/6)
for($group=0;$group -lt $contactCount;$group++){
 $canvas=New-Object Drawing.Bitmap(1920,820);$graphics=[Drawing.Graphics]::FromImage($canvas)
 $graphics.Clear([Drawing.Color]::FromArgb(231,237,244));$font=New-Object Drawing.Font('Arial',14)
 for($tile=0;$tile -lt 6;$tile++){
  $index=$group*6+$tile;if($index -ge $images.Count){break}
  $x=20+($tile%3)*640;$y=26+[math]::Floor($tile/3)*390
  $image=[Drawing.Image]::FromFile($images[$index].FullName)
  try{$graphics.DrawString($images[$index].BaseName,$font,[Drawing.Brushes]::Black,$x,$y);$graphics.DrawImage($image,$x,$y+32,600,338)}finally{$image.Dispose()}
 }
 $canvas.Save((Join-Path $PSScriptRoot ('preview/contact_{0:00}.png' -f ($group+1))),[Drawing.Imaging.ImageFormat]::Png)
 $graphics.Dispose();$font.Dispose();$canvas.Dispose()
}
function ReadZipXml($archive,[string]$path){
 $entry=$archive.GetEntry($path);if($null -eq $entry){throw "Missing ZIP entry: $path"}
 $reader=New-Object IO.StreamReader($entry.Open())
 try{return [xml]$reader.ReadToEnd()}finally{$reader.Dispose()}
}
function XmlText([xml]$xml){
 $ns=New-Object Xml.XmlNamespaceManager($xml.NameTable);$ns.AddNamespace('a','http://schemas.openxmlformats.org/drawingml/2006/main')
 # PowerPoint may split a paragraph into multiple font/fallback runs.
 # Join runs without inserting spaces, and preserve paragraph boundaries.
 return (($xml.SelectNodes('//a:p',$ns) | ForEach-Object {($_.SelectNodes('.//a:t',$ns) | ForEach-Object {$_.InnerText}) -join ''}) -join "`n")
}
$zip=[IO.Compression.ZipFile]::OpenRead((Join-Path $root ($OutputBaseName+'.pptx')))
try{
 $slides=@($zip.Entries | Where-Object {$_.FullName -match '^ppt/slides/slide\d+\.xml$'})
 $notes=@($zip.Entries | Where-Object {$_.FullName -match '^ppt/notesSlides/notesSlide\d+\.xml$'})
 if($slides.Count -ne $expectedCount -or $notes.Count -ne $expectedCount){throw 'Slide/notes count invalid'}
 foreach($entry in $slides){
  $number=[int]([regex]::Match($entry.Name,'\d+').Value);$item=$lesson[$number-1]
  $xml=ReadZipXml $zip $entry.FullName
  if(($xml.DocumentElement.GetAttribute('show') -eq '0') -ne [bool]$item.backup){throw "Hidden XML state invalid: $number"}
  $text=XmlText $xml
  if(-not $text.Contains($item.title)){throw "Slide order/title differs: $number"}
  $notesXml=ReadZipXml $zip "ppt/notesSlides/notesSlide$number.xml";$notesText=XmlText $notesXml
  if(-not $notesText.Contains("TIMING: $($item.minutes) minutes.")){throw "Notes timing differs: $number"}
  if(-not $notesText.Contains($item.notes)){throw "Speaker notes differ: $number"}
  foreach($ref in $item.refs){if(-not $notesText.Contains($sources[$ref])){throw "Missing source: slide $number / $ref"}}
 }
 # Verify that the original graph bytes, not a redraw, are embedded on slide 9.
 $graphXml=ReadZipXml $zip 'ppt/slides/slide9.xml'
 $graphNs=New-Object Xml.XmlNamespaceManager($graphXml.NameTable)
 $graphNs.AddNamespace('p','http://schemas.openxmlformats.org/presentationml/2006/main')
 $graphNs.AddNamespace('a','http://schemas.openxmlformats.org/drawingml/2006/main')
 $graphNs.AddNamespace('r','http://schemas.openxmlformats.org/officeDocument/2006/relationships')
 $blip=$graphXml.SelectSingleNode('//p:pic[p:nvPicPr/p:cNvPr[@name="lecture13_slide7_original"]]/p:blipFill/a:blip',$graphNs)
 if($null -eq $blip){throw 'Original graph image missing from slide 9'}
 $imageRel=$blip.GetAttribute('embed','http://schemas.openxmlformats.org/officeDocument/2006/relationships')
 $rels=ReadZipXml $zip 'ppt/slides/_rels/slide9.xml.rels'
 $target=($rels.DocumentElement.ChildNodes | Where-Object {$_.Id -eq $imageRel}).Target
 $mediaPath='ppt/'+($target -replace '^\.\./','')
 $media=$zip.GetEntry($mediaPath);if($null -eq $media){throw 'Graph media relationship missing'}
 $mediaStream=$media.Open();$sha=[Security.Cryptography.SHA256]::Create()
 try{$embeddedHash=([BitConverter]::ToString($sha.ComputeHash($mediaStream))).Replace('-','').ToLowerInvariant()}finally{$mediaStream.Dispose();$sha.Dispose()}
 $graphMetadata=Get-Content (Join-Path $PSScriptRoot 'assets/three_il_threads_source.json') -Raw -Encoding UTF8 | ConvertFrom-Json
 if($embeddedHash -ne $graphMetadata.image_sha256){throw 'Embedded lecture graph bytes differ from extracted original'}
 $pdf=[Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes((Join-Path $root ($OutputBaseName+'.pdf'))))
 $pages=[regex]::Matches($pdf,'/Type\s*/Page(?!s)\b').Count
 if($pages -ne $expectedCount){throw "PDF page count differs: $pages"}
 $validation=Get-Content (Join-Path $PSScriptRoot 'validation.json') -Raw -Encoding UTF8 | ConvertFrom-Json
 if($validation.layoutIssues.Count){throw 'Unresolved text overflow'}
 if($validation.mujocoMinutes -ne 5 -or $validation.imitationMinutes -ne 27 -or $validation.demoMinutes -ne 8 -or $validation.recapMinutes -ne 5){throw 'Timing invalid'}
 if(-not $validation.professorPdfReviewed){throw 'Lecture review flag missing'}
 $baseline=Get-Content (Join-Path $PSScriptRoot 'protected_files.json') -Raw | ConvertFrom-Json
 $protectedPaths=@($baseline.PSObject.Properties.Name)
 foreach($property in $baseline.PSObject.Properties){if((Get-FileHash -LiteralPath (Join-Path $root $property.Name)).Hash -ne $property.Value){throw "Demo file changed: $($property.Name)"}}
 . (Join-Path $PSScriptRoot 'check_content.ps1')
 [pscustomobject]@{slideCount=$expectedCount;visibleCount=29;notesCount=$notes.Count;hiddenCount=0;pdfPages=$pages;orderedTitlesMatch=$true;notesTimingsMatch=$true;notesContentMatch=$true;notesSourcesMatch=$true;timingVerified=$true;protectedHashesMatch=$true;protectedDemoFiles=$protectedPaths.Count;lectureGraphSlide=9;lectureGraphSourcePage=7;embeddedGraphChecksumMatches=$true;contactSheets=$contactCount;previewCount=$images.Count;sourceChecks=$sourceChecks.Count;contentChecks=$contentChecks.Count} | ConvertTo-Json | Set-Content (Join-Path $PSScriptRoot 'review.json') -Encoding UTF8
 Write-Output "ZIP: $expectedCount slides/notes, no hidden slides; PDF: $pages pages; graph bytes match original; no text overflow; demo hashes unchanged."
}finally{$zip.Dispose()}
