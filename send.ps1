param([string]$Code='#status',[int]$Timeout=90)
$ErrorActionPreference='Stop'
$cmd=Join-Path $PSScriptRoot command.ms
$result=Join-Path $PSScriptRoot result.txt
$lock=[IO.File]::Open("$PSScriptRoot\client.lock",'OpenOrCreate','ReadWrite','None')
try {
 if(Test-Path $cmd){throw 'Command pending'}
 if(Test-Path $result){throw 'Unread result.txt'}
 if($Code.Length -gt 1200 -or $Code.Contains([char]0)){throw 'Invalid script'}
 [IO.File]::WriteAllText("$cmd.tmp",$Code)
 [IO.File]::Move("$cmd.tmp",$cmd)
 $end=[datetime]::UtcNow.AddSeconds($Timeout)
 while(!(Test-Path $result)){
  if([datetime]::UtcNow -gt $end){
   if(Test-Path $cmd){[IO.File]::Delete($cmd)}
   throw 'Timeout. Check Max before retrying.'
  }
  Start-Sleep -Milliseconds 250
 }
 [IO.File]::ReadAllText($result)
 [IO.File]::Delete($result)
} finally {$lock.Dispose()}
