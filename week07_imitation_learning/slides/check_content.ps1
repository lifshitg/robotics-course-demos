# Source and arithmetic checks for authored material, not Python runtime tests.
$sourceChecks=New-Object System.Collections.Generic.List[string]
$contentChecks=New-Object System.Collections.Generic.List[string]
function ContainsSource([string]$file,[string]$fragment){$source=Get-Content (Join-Path $root ('demo/'+$file)) -Raw -Encoding UTF8;if(-not $source.Contains($fragment)){throw "Source differs: $file / $fragment"};$sourceChecks.Add("$file / $fragment")}
foreach($pair in @(
 @('expert.py','np.clip(4*obs[:2] - 3*obs[2:], -LIMIT, LIMIT)'),
 @('learning.py','np.linalg.lstsq(design[train_mask],y[train_mask],rcond=None)'),
 @('learning.py','train_mask=ids<80'),
 @('learning.py','np.clip(self.weights@x+self.bias,-LIMIT,LIMIT)'),
 @('task.py','CONTROL_DT = .02'),@('task.py','STEPS = 250'),@('task.py','LIMIT = 10.'),
 @('task.py','obs = np.r_[self.target-self.data.qpos, self.data.qvel]'),
 @('task.py','observations.append(obs.copy())'),@('task.py','obs, applied = task.step(policy(obs))'),
 @('task.py','np.all(distances[-26:] < .03) and np.all(speeds[-26:] < .05)'),
 @('task.py','mujoco.mj_step(self.model, self.data, nstep=2)'),
 @('demo.py','cases=scenarios(7,100)'),@('demo.py','cases=scenarios(42,20)'),
 @('demo.py',"for name in ['expert','learner','zero']"),
 @('demo.py','return Policy.load(output/'),
 @('robot.xml','timestep="0.01" gravity="0 0 0"'),
 @('robot.xml','mass="1"'),@('requirements.txt','mujoco==3.14.0')
)){ContainsSource $pair[0] $pair[1]}
$learning=Get-Content (Join-Path $root 'demo/learning.py') -Raw -Encoding UTF8
if($learning -match '(?m)^\s*(from expert|import expert)'){throw 'Learner imports expert'}
$contentChecks.Add('Learning module does not import expert')
$task=Get-Content (Join-Path $root 'demo/task.py') -Raw -Encoding UTF8
if($task.IndexOf('observations.append(obs.copy())') -gt $task.IndexOf('obs, applied = task.step(policy(obs))')){throw 'Observation/action order differs'}
$contentChecks.Add('Observation recorded before applied action')
function AssertNear([string]$label,[double]$actual,[double]$expected){if([math]::Abs($actual-$expected) -gt 1e-11){throw "${label}: $actual != $expected"};$contentChecks.Add($label)}
AssertNear 'Expert example force x' (4*.3-3*.1) .9
AssertNear 'Expert example force y' (4*(-.2)-3*0) (-.8)
AssertNear 'Dataset row count' (100*250) 25000
AssertNear 'Training row count' (80*250) 20000
AssertNear 'Validation row count' (20*250) 5000
AssertNear 'Episode duration' (250*.02) 5
AssertNear 'Control frequency' (1/.02) 50
AssertNear 'Physics frequency' (1/.01) 100
AssertNear 'Last sample window includes 26 points' ((5-4.5)/.02+1) 26
if($lesson.Count -ne 29 -or @($lesson | Where-Object {$_.backup -or $_.section -eq 'backup'}).Count){throw 'Expected 29 visible slides with no optional backups'}
$contentChecks.Add('29 visible slides; no optional or hidden slides')
$expectedSections=[ordered]@{mujoco=5;setup=3;bc=8;dagger=5;irl=6;gail=4;comparison=1;demo=8;recap=5}
foreach($section in $expectedSections.Keys){
 AssertNear ("Timing: "+$section) (($lesson | Where-Object {$_.section -eq $section} | Measure-Object minutes -Sum).Sum) $expectedSections[$section]
}
AssertNear 'Total timing' (($lesson | Measure-Object minutes -Sum).Sum) 45
$teachingOrder=@($lesson | Where-Object {$_.section -in @('setup','bc','dagger','irl','gail','comparison')} | Select-Object -ExpandProperty section -Unique)
if(($teachingOrder -join ',') -ne 'setup,bc,dagger,irl,gail,comparison'){throw 'Lecture section order differs'}
$contentChecks.Add('Motivation → BC → DAgger → IRL → GAIL → comparison')
if($lesson[8].kind -ne 'threads' -or $lesson[8].title -ne 'Three IL Threads'){throw 'Original graph must be slide 9'}
$graphMetadata=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'assets/three_il_threads_source.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if($graphMetadata.page -ne 7 -or $graphMetadata.source_filename -ne '13-ImitationLearning.pdf'){throw 'Lecture figure provenance differs'}
if((Get-FileHash -LiteralPath (Join-Path $PSScriptRoot 'assets/three_il_threads.png')).Hash.ToLowerInvariant() -ne $graphMetadata.image_sha256){throw 'Lecture graph checksum differs'}
$contentChecks.Add('Original lecture-slide-7 graph checksum/provenance; placed on slide 9')
if(@($protectedPaths).Count -ne 10 -or @($protectedPaths | Where-Object {$_ -notlike 'demo/*'}).Count){throw 'Protect exactly the ten original demo files'}
$contentChecks.Add('Protection manifest contains only the ten unchanged demo files')
