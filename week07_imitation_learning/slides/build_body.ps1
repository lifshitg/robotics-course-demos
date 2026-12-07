Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'check_content.ps1')

function SmallCard([double]$x,[double]$y,[double]$w,[double]$h,[string]$title,[string]$body,[int]$fill=$C.paleBlue){
 Box $x $y $w $h $fill
 Text ($x+16) ($y+12) ($w-32) 36 $title 26 $C.blue $true
 if($body){Text ($x+16) ($y+54) ($w-32) ($h-61) $body 24}
}
function Steps([string[]]$labels,[double]$y=247){
 $count=$labels.Count;$gap=22;$width=(852-($count-1)*$gap)/$count
 for($j=0;$j -lt $count;$j++){
  $x=54+$j*($width+$gap);Box $x $y $width 85 $(if($j%2){$C.paleTeal}else{$C.paleBlue})
  Text ($x+8) ($y+25) ($width-16) 56 $labels[$j] 24 $C.blue $true 2
  if($j -lt $count-1){Line ($x+$width+3) ($y+42) ($x+$width+$gap-3) ($y+42) $C.teal $true}
 }
}
function PictureFit([string]$path,[double]$x,[double]$y,[double]$w,[double]$h){
 $img=[Drawing.Image]::FromFile($path)
 try{$scale=[math]::Min($w/$img.Width,$h/$img.Height);$iw=$img.Width*$scale;$ih=$img.Height*$scale}
 finally{$img.Dispose()}
 $pic=$script:slide.Shapes.AddPicture($path,0,-1,($x+($w-$iw)/2),($y+($h-$ih)/2),$iw,$ih)
 return $pic
}
function RobotSketch([double]$x=54,[double]$y=211,[double]$side=350){
 Box $x $y $side 230 $C.white $C.line
 Line ($x+40) ($y+186) ($x+$side-23) ($y+186) $C.line $true
 Line ($x+40) ($y+186) ($x+40) ($y+20) $C.line $true
 Text ($x+$side-30) ($y+193) 30 33 'x' 24 $C.muted
 Text ($x+13) ($y+11) 30 33 'y' 24 $C.muted
 Dot ($x+95) ($y+147) 21 $C.teal;Dot ($x+$side-70) ($y+60) 16 $C.amber
 Line ($x+119) ($y+137) ($x+$side-94) ($y+76) $C.blue $true $true
 Text ($x+52) ($y+177) 128 33 'Robot' 24 $C.teal $true
 Text ($x+$side-135) ($y+21) 132 33 'Target' 24 $C.amber $true
}
function FormulaPanel([double]$y,[string]$value,[double]$size=31,[int]$fill=$C.paleBlue){
 Box 54 $y 852 73 $fill
 Formula 70 ($y+16) 820 52 $value $size $C.ink 2
}

$lines=New-Object System.Collections.Generic.List[string]
$lines.Add('# Week 7 — MuJoCo and Imitation Learning');$lines.Add('')
$lines.Add('Lecture 13 revision: **MuJoCo 5 minutes; imitation learning 27 minutes; demo 8 minutes; recap 5 minutes.** English, 16:9, light background and blue/teal accents. 29 visible slides (including two untimed dividers); no optional or hidden slides. MaxEnt IRL follows the professor''s data → constrained problem → resulting reward sequence; Lagrange multipliers are named without a derivation. GAIL keeps occupancy on slide 23, explains its two learners on slide 24, and presents a plain objective and compact workflow on slide 25. Entropy is explained verbally, without a separate definition equation or numerical examples. Native editable diagrams/equations; the original professor graph and saved demo comparison are images. Demo files and dependencies remain unchanged.')
$lines.Add('');$lines.Add('## Sequence and timing');$lines.Add('');$lines.Add('| Slide | Topic | Section | Minutes |');$lines.Add('|---|---|---|---:|')
for($i=0;$i -lt $lesson.Count;$i++){$item=$lesson[$i];$lines.Add("| $($i+1) | $($item.title)$(if($item.backup){' (hidden)'}) | $($item.section) | $($item.minutes) |")}
$lines.Add('');$lines.Add('## Speaker guidance and visuals')
for($i=0;$i -lt $lesson.Count;$i++){
 $item=$lesson[$i];$lines.Add('');$lines.Add("### $($i+1). $($item.title)");$lines.Add('')
 $lines.Add("$($item.subtitle) Timing: $($item.minutes) minutes. Visual: $($item.kind).");$lines.Add('');$lines.Add($item.notes)
 if($item.cards){$lines.Add('');foreach($card in $item.cards){$lines.Add("- $($card[0]): $($card[1])")}}
 if($item.footer){$lines.Add('');$lines.Add($item.footer)}
 $lines.Add('');foreach($ref in $item.refs){$lines.Add("- $($sources[$ref])")}
}
$lines.Add('');$lines.Add('## Validation and preparation');$lines.Add('')
$lines.Add('The supplied 34-slide Lecture 13 PDF was read. Slide 9 reuses its original slide-7 graph with image/source checksums. Rebuild, render and reopen 29 visible slides; check no optional/hidden slides, all notes/sources, 29 PDF pages and 5+27+8+5 timing. Within the 27-minute IL part, GAIL has four minutes and the comparison one minute. Verify ten unchanged demo-file hashes. PowerShell checks inspect source/arithmetic; they do not run MuJoCo. Saved demo outcomes are historical. The simulator is not installed in the current Python environment; classroom viewer rehearsal remains separate. See slides/README.md and the current validation reports for checks actually executed.')
[IO.File]::WriteAllText($planPath,($lines -join "`r`n"),[Text.UTF8Encoding]::new($false))

$app=$null;$presentation=$null;$hadExistingPresentations=$true
try{
 $app=New-Object -ComObject PowerPoint.Application;$hadExistingPresentations=($app.Presentations.Count -gt 0)
 $presentation=$app.Presentations.Add(0);$presentation.PageSetup.SlideWidth=$W;$presentation.PageSetup.SlideHeight=$H
 foreach($item in $lesson){
  $refs=($item.refs | ForEach-Object {$sources[$_]}) -join "`r`n"
  NewSlide $item.title $item.subtitle $item.minutes ("TIMING: $($item.minutes) minutes.`r`n$($item.notes)`r`n`r`nSOURCES`r`n$refs") ([bool]$item.backup) $item.section ($item.kind -in @('threads','gail_learners','gail_objective_workflow'))
  switch($item.kind){
   'title' {
    Card 54 211 410 205 'Part 1 · MuJoCo' "Physics and experimentation`n5 minutes"
    Card 486 211 420 205 'Part 2 · Imitation' "BC · DAgger · IRL · GAIL`n27 minutes" $C.paleTeal $C.teal
    Text 54 449 852 39 '32 min explanation · 8 min demo · 5 min recap' 27 $C.muted $true
   }
   'divider' {Text 54 216 852 66 $item.headline 34 $C.blue $true;Steps $item.tags 325}
   'loop' {Steps $item.tags 230;Line 805 330 805 391 $C.teal;Line 805 391 157 391 $C.teal;Line 157 391 157 330 $C.teal $true;Text 290 360 380 40 'New observation; repeat.' 27 $C.teal $true 2}
   'four' {for($j=0;$j -lt 4;$j++){SmallCard (54+432*($j%2)) (205+119*[math]::Floor($j/2)) 420 108 $item.cards[$j][0] $item.cards[$j][1] $(if($j%2){$C.paleTeal}else{$C.paleBlue})}}
   'comparison' {
    SmallCard 54 203 410 242 'MuJoCo' "Compact control tasks`nDirect state/action access`nLearning experiments`n`nAdd ROS integration as needed."
    SmallCard 486 203 420 242 'Gazebo' "ROS + sensor workflows`nWorlds, systems and plugins`nRobot-system integration`n`nA broader system setup." $C.paleTeal
   }
   'gpu' {SmallCard 54 211 272 137 'Rendering' 'Draw images.';SmallCard 344 211 272 137 'Policy training' 'Fit model parameters.' $C.paleTeal;SmallCard 634 211 272 137 'Physics' 'Advance robot states.';Text 54 378 852 68 'Standard MuJoCo: CPU physics. MJX / Warp: accelerator simulation.' 28 $C.teal $true}
   'setup' {
    FormulaPanel 204 'MDP: (S, A, Tr, R, γ)       R is not observed' 30
    Steps @('Expert policy','Demonstrations','Learner policy') 306
    Text 54 409 852 34 'Goal: match expert behavior and ideally its performance.' 27 $C.teal $true
   }
   'threads' {
    $graph=PictureFit (Join-Path $PSScriptRoot 'assets/three_il_threads.png') 54 111 852 363
    $graph.Name='lecture13_slide7_original';$graph.AlternativeText='Original Three IL Threads diagram from Ronen I. Brafman, Lecture 13, slide 7: action matching (BC, DAgger), distribution matching (GAIL), reward matching (IRL, MaxEnt IRL).'
    Text 54 477 852 17 'Source: Ronen I. Brafman · Lecture 13: Imitation Learning · slide 7 (original diagram)' 13 $C.muted
   }
   'bc_objective' {
    Steps @('Expert pairs','Fit a policy','Deploy alone') 207
    Formula 70 324 820 55 'θ^{*} = arg min_{θ} E_{(s,a)∼D}[−log π_{θ}(a|s)]' 30 $C.blue
    Formula 70 392 820 49 'Continuous-action example:  ℓ = ‖a − μ_{θ}(s)‖^{2}' 28 $C.teal
   }
   'drift_bound' {
    Text 54 209 176 35 'Expert states' 25 $C.teal $true
    Line 242 228 884 228 $C.teal $true
    Text 54 279 176 35 'Learner path' 25 $C.blue $true
    Line 242 297 431 297 $C.blue;Line 431 297 639 326 $C.blue;Line 639 326 884 347 $C.blue $true
    Text 581 278 325 37 'Unfamiliar states' 25 $C.blue $true
    FormulaPanel 374 'Worst-case extra cost: O(ε T^{2})' 34
   }
   'multimodal' {
    Dot 130 324 15 $C.teal;Dot 820 324 15 $C.teal;Dot 490 324 40 $C.ink
    Line 148 314 310 235 $C.teal;Line 310 235 660 235 $C.teal;Line 660 235 800 314 $C.teal $true
    Line 148 334 310 414 $C.teal;Line 310 414 660 414 $C.teal;Line 660 414 800 334 $C.teal $true
    Line 151 324 440 324 $C.amber $true $true
    Text 328 194 380 35 'Expert mode 1' 26 $C.teal $true 2
    Text 328 420 380 32 'Expert mode 2' 26 $C.teal $true 2
    Text 201 344 240 36 'Mean action' 26 $C.amber $true
    Text 542 305 210 36 'Obstacle' 25 $C.muted
   }
   'causal' {
    Steps @('Pedestrian','Expert brakes','Brake indicator') 226
    Line 760 316 760 369 $C.amber $false $true;Line 760 369 480 369 $C.amber $false $true;Line 480 369 480 317 $C.amber $true $true
    Text 159 394 699 42 'Shortcut: use the indicator to predict braking.' 28 $C.amber $true 2
   }
   'bc_practical' {
    SmallCard 54 205 410 237 'Favorable conditions' "Short horizon`nSmall distribution shift`nStabilizing feedback"
    SmallCard 486 205 420 237 'Practical improvements' "Label-preserving augmentation`nUncertainty + fallback`nRecovery demonstrations`nClosed-loop evaluation" $C.paleTeal
   }
   'dagger' {
    Steps @('Run learner','Ask expert','Aggregate','Retrain') 224
    Line 805 317 805 366 $C.teal;Line 805 366 157 366 $C.teal;Line 157 366 157 317 $C.teal $true
    Text 277 341 409 35 'Repeat with more data.' 26 $C.teal $true 2
    Formula 54 397 852 42 'Rollout: π_{i} = β_{i} π_{E} + (1 − β_{i}) π̂_{i}     β_{i} → 0' 27 $C.blue 2
   }
   'dagger_bound' {
    FormulaPanel 205 'BC: extra cost O(ε T^{2})' 34
    FormulaPanel 302 'DAgger: J(π̂) ≤ J(π_{E}) + u T ε_{N} + O(1)' 31 $C.paleTeal
    Formula 54 405 852 40 'u: error recovery cost    ε_{N}: loss on collected distributions' 25 $C.muted
   }
   'dagger_cost' {
    SmallCard 54 211 272 226 'Availability' "The expert must answer`nduring training."
    SmallCard 344 211 272 226 'Labeling cost' "Many new states,`nincluding recovery states." $C.paleTeal
    SmallCard 634 211 272 226 'Rollout risk' "A partial policy drives.`nUse care on hardware."
   }
   'irl_why' {
    Card 54 211 410 222 'Reinforcement learning' "Given a reward,`nfind a good policy."
    Card 486 211 420 222 'Inverse RL' "Given demonstrations,`ninfer a reward,`nthen find a policy." $C.paleTeal $C.teal
   }
   'irl_ambiguity' {
    SmallCard 54 207 272 123 'Zero reward' 'Every policy is optimal.'
    SmallCard 344 207 272 123 'Positive scaling' 'Same optimal policies.' $C.paleTeal
    SmallCard 634 207 272 123 'Potential shaping' 'Same optimal policies.*'
    Formula 54 354 852 47 'R′(s,a,s′) = R(s,a,s′) + γ Ψ(s′) − Ψ(s)' 30 $C.blue 2
    Text 54 415 852 28 '* Under standard discount/boundary conditions; see notes.' 21 $C.muted
   }
   'maxent_features' {
    Text 54 195 852 30 'Given: N expert trajectories' 25 $C.blue $true
    Formula 54 234 852 45 'D = {τ_{1}, …, τ_{N}}     τ = (s_{0}, a_{0}, …, s_{T})' 29 $C.ink 2
    Formula 54 290 852 34 'Choose φ(s,a): features such as obstacle distance and speed.' 25 $C.muted
    Box 54 338 410 106 $C.paleBlue;Box 486 338 420 106 $C.paleTeal
    Text 70 350 378 30 'Feature total for one trajectory' 23 $C.blue $true
    Text 502 350 388 30 'Average over expert trajectories' 23 $C.teal $true
    Formula 70 389 378 45 'Φ(τ) = ∑_{t=0}^{T−1} γ^{t} φ(s_{t}, a_{t})' 25 $C.blue 2
    Formula 502 389 388 45 'μ̂_{E} = (1/N) ∑_{i=1}^{N} Φ(τ_{i})' 27 $C.teal 2
   }
   'maxent_problem' {
    Formula 54 195 852 42 'Find p(τ): a probability for each feasible trajectory.' 26 $C.ink
    FormulaPanel 251 'max_{p} H(p) = −∑_{τ} p(τ) log p(τ)' 32
    Text 54 331 852 28 'Subject to:' 22 $C.muted
    Text 54 367 290 33 'Match feature totals' 24 $C.blue $true
    Formula 371 361 535 43 'E_{τ∼p}[Φ(τ)] = μ̂_{E}' 32 $C.blue 2
    Text 54 413 290 33 'Valid probabilities' 24 $C.teal $true
    Formula 371 407 535 43 '∑_{τ} p(τ) = 1,    p(τ) ≥ 0' 29 $C.teal 2
   }
   'maxent_reward' {
    FormulaPanel 205 'p_{w}(τ) = exp(w^{T} Φ(τ)) / Z(w)' 34
    Text 54 290 852 35 'w: feature-constraint multipliers · Z(w): normalizer' 24 $C.muted
    FormulaPanel 338 'R_{w}(s,a) = w^{T} φ(s,a)' 34 $C.paleTeal
    Formula 54 423 852 31 'w^{T} Φ(τ) is the discounted return under this reward.' 24 $C.muted
   }
   'occupancy' {
    FormulaPanel 206 'ρ_{π}(s,a) = ∑_{t=0}^{∞} γ^{t} Pr(s_{t}=s, a_{t}=a | π)' 29
    Card 54 307 410 135 'Meaning' 'Discounted visit counts.'
    Card 486 307 420 135 'Matching goal' '' $C.paleTeal $C.teal
    Formula 504 372 384 52 'ρ_{π} ≈ ρ_{πE}' 32 $C.teal
   }
   'gail_learners' {
    Box 54 180 410 260 $C.paleBlue
    Text 74 198 370 42 '1 · Discriminator D' 29 $C.blue $true
    Text 74 252 370 34 'Expert and learner (s,a) pairs' 23 $C.ink
    Text 74 293 370 34 'Learns expert = 1, learner = 0' 23 $C.ink
    Text 74 334 370 34 'Predicts expert probability' 23 $C.ink
    Tag 74 386 370 'Update D · keep π fixed' $C.white $C.blue
    Box 486 180 420 260 $C.paleTeal
    Text 506 198 380 42 '2 · Policy π' 29 $C.teal $true
    Text 506 252 380 34 'Produces actions and rollouts.' 23 $C.ink
    Text 506 293 380 34 'Seeks higher rewards from D.' 23 $C.ink
    Text 506 329 380 55 "Entropy bonus encourages`nstochasticity and exploration." 22 $C.ink
    Tag 506 386 380 'Update π · keep D fixed' $C.white $C.teal
   }
   'gail_objective_workflow' {
    # A plain two-line objective; nested indices stay editable native text.
    Formula 130 199 140 50 'min_{π} max_{D}' 30 $C.ink
    Text 270 162 55 111 '{' 80 $C.ink $false 1 'Cambria Math'
    $expertRuns=@(@('E',1,0),@('(s,a)∼d',.72,-.22),@('π',.60,-.44),@('E',.50,-.64),@('[log D(s,a)]',1,0))
    MathRuns 318 171 500 51 $expertRuns 30
    $learnerRuns=@(@('+ E',1,0),@('(s,a)∼d',.72,-.22),@('π',.60,-.44),@('[log(1 − D(s,a))] − λ H(π)',1,0))
    MathRuns 318 222 500 51 $learnerRuns 30
    Text 781 162 55 111 '}' 80 $C.ink $false 1 'Cambria Math'
    Text 54 282 852 35 'λ controls the entropy bonus: stochasticity and exploration.' 23 $C.muted
    Formula 595 326 295 35 'r_{D}(s,a) = −log(1 − D(s,a))' 22 $C.ink 2
    Text 326 326 219 25 'Stored expert demos' 18 $C.muted $true 2
    Line 435 351 435 368 $C.blue $true
    Line 742 351 742 368 $C.teal $true
    Box 54 368 238 72 $C.paleBlue
    Text 70 378 206 31 'Collect rollouts' 24 $C.blue $true
    Text 70 411 206 26 'Current policy π' 20 $C.ink
    Box 326 368 219 72 $C.paleBlue
    Text 342 378 187 31 'Train D' 24 $C.blue $true
    Text 342 411 187 26 'Keep π fixed' 20 $C.ink
    Box 579 368 327 72 $C.paleTeal
    Text 595 378 295 31 'Improve π using RL' 24 $C.teal $true
    Text 595 411 295 26 'D fixed · reward + entropy' 20 $C.ink
    Line 292 404 326 404 $C.teal $true
    Line 545 404 579 404 $C.teal $true
    Line 742 440 742 479 $C.teal
    Line 742 479 173 479 $C.teal
    Line 173 479 173 440 $C.teal $true
    Text 333 449 320 26 'Repeat with fresh learner rollouts' 20 $C.teal $true 2
   }
   'method_table' {
    $cols=@(54,224,409,584,906);$headers=@('Method','Learns','Expert queries','Environment')
    Box 54 202 852 43 $C.paleBlue
    for($column=0;$column -lt 4;$column++){Text ($cols[$column]+10) 212 ($cols[$column+1]-$cols[$column]-20) 31 $headers[$column] 22 $C.blue $true}
    $rows=@(@('BC','Policy','No','None for fitting'),@('DAgger','Policy','Yes','Learner rollouts'),@('IRL / MaxEnt','Reward → policy','No','Model or rollouts'),@('GAIL','Policy','No','Many learner rollouts'))
    for($r=0;$r -lt 4;$r++){
     $ry=247+49*$r;if($r%2 -eq 0){Box 54 $ry 852 48 $C.white}
     for($column=0;$column -lt 4;$column++){Text ($cols[$column]+10) ($ry+11) ($cols[$column+1]-$cols[$column]-20) 35 $rows[$r][$column] 22 $C.ink ($column -eq 0)}
    }
   }
   'demo_task' {RobotSketch;SmallCard 454 211 452 102 'Observation' 'Position error + velocity';SmallCard 454 332 452 111 'Expert action' 'Pull toward target; brake motion.' $C.paleTeal}
   'demo_results' {
    [void](PictureFit (Join-Path $root 'demo/comparison.png') 84 196 792 255)
    Text 54 457 852 33 'Saved result · 2 min data/fit + 4 min learner/evaluation' 24 $C.muted $true
   }
   'recap' {
    SmallCard 54 211 272 226 'Actions' "BC copies labels.`nDAgger adds corrections."
    SmallCard 344 211 272 226 'Objectives' "IRL learns a reward.`nWhich reward is identifiable?" $C.paleTeal
    SmallCard 634 211 272 226 'Distributions' "GAIL matches visitation.`nWhat interaction is needed?"
   }
   default {throw "Unknown visual kind: $($item.kind)"}
  }
  if($item.footer){Text 54 455 852 39 $item.footer 24 $C.muted $true}
 }
 if($presentation.Slides.Count -ne $lesson.Count){throw 'Slide count differs from lesson'}
 foreach($s in $presentation.Slides){foreach($shape in $s.Shapes){
  if($shape.HasTextFrame -eq -1 -and $shape.TextFrame.HasText -eq -1){
   $tr=$shape.TextFrame.TextRange
   if($tr.BoundHeight -gt $shape.Height+2 -or $tr.BoundWidth -gt $shape.Width+2){$script:issues.Add("Slide $($s.SlideIndex): $([math]::Round($tr.BoundWidth,1))×$([math]::Round($tr.BoundHeight,1)) exceeds $($shape.Width)×$($shape.Height): $($tr.Text)")}
  }
 }}
 New-Item -ItemType Directory -Path $previewPath -Force | Out-Null
 if(-not $NoPreview){foreach($s in $presentation.Slides){$s.Export((Join-Path $previewPath ('slide_{0:00}.png' -f $s.SlideIndex)),'PNG',1600,900)}}
 # All authored slides are visible and included in both outputs.
 $presentation.SaveAs($pdfPath,32)
 $presentation.SaveAs($pptxPath,24);$presentation.Close();$presentation=$null
 $check=$app.Presentations.Open($pptxPath,-1,0,0)
 try{
  if($check.Slides.Count -ne $lesson.Count){throw 'Reopened count differs'}
  for($idx=1;$idx -le $lesson.Count;$idx++){
   $s=$check.Slides.Item($idx)
   if(($s.SlideShowTransition.Hidden -eq -1) -ne [bool]$lesson[$idx-1].backup){throw "Hidden state differs: $idx"}
   if($s.NotesPage.Shapes.Placeholders.Item(2).TextFrame.TextRange.Text.Length -lt 100){throw "Missing notes: $idx"}
  }
 }finally{$check.Close()}
 foreach($path in $protectedPaths){if((Get-FileHash (Join-Path $root $path)).Hash -ne $protectedHashes[$path]){throw "Protected file changed: $path"}}
 $sections=[ordered]@{}
 foreach($group in ($lesson | Group-Object section)){$sections[$group.Name]=($group.Group | Measure-Object minutes -Sum).Sum}
 [pscustomobject]@{slides=$script:slides;totalMinutes=45;presentationMinutes=32;mujocoMinutes=5;imitationMinutes=27;demoMinutes=8;recapMinutes=5;sectionMinutes=$sections;slideWidth=$W;slideHeight=$H;layoutIssues=$script:issues;protectedFiles=$protectedHashes;independentContentChecks=$contentChecks;sourceChecks=$sourceChecks;pythonSuiteRun=$false;headlessTraceRun=$false;runtimeLimitation='MuJoCo is not installed in the available Python environment. Demo code unchanged; no runtime or viewer results claimed.';professorPdfReviewed=$true;lectureFigureSlide=9;lectureFigureSourcePage=7;lectureFigureSha256=$graphMetadata.image_sha256;powerPointRendered=(-not $NoPreview);powerPointReopened=$true} | ConvertTo-Json -Depth 7 | Set-Content (Join-Path $PSScriptRoot 'validation.json') -Encoding UTF8
 Write-Output "Created/reopened $($lesson.Count) visible slides; no optional/hidden slides. Ten protected demo files unchanged."
 if($script:issues.Count){$script:issues | ForEach-Object {Write-Output $_}}else{Write-Output 'No text overflow detected.'}
}finally{
 if($null -ne $presentation){try{$presentation.Close()}catch{}}
 if($null -ne $app -and -not $hadExistingPresentations){try{$app.Quit()}catch{}}
 if($null -ne $app){[void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($app)}
 [GC]::Collect();[GC]::WaitForPendingFinalizers()
}
