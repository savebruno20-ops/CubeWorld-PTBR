param([Parameter(Mandatory=$true)][string]$Game,[switch]$Restore)
$ErrorActionPreference='Stop'
$Game=[IO.Path]::GetFullPath($Game)
$exe=Join-Path $Game 'cubeworld.exe'
$backup=Join-Path $Game 'CubeWorld-PTBR-Backup-1'
$state=Join-Path $backup 'original.txt'
$source=Join-Path $PSScriptRoot 'payload'
$names=@('dict_en.xml','resource1.dat','Mods/LocalizationMod/PTBR.csv','Mods/LocalizationMod/config.txt','Mods/LocalizationMod.dll','CubeModLoader.fip')
$expected=@('4d56cf5b5dfd4fea18b5e6e20310af8edab8546a9acd883599629ded9bf965ee','ecd131952feb9814c1c00e7310679fac47f67873512c02a776b6b393e9bb9908','0ad2c371d792a5a9e25c7021dc2913cd69e21cda6bdda6937a8f5f89a0b89d6d','9929f5fc0a426f1ce02edf7fb9cbd73e9ed32b79fe7767cb6d5a8993259c6abe','2b9259c7eeb8af13dc4799ed6d633a2dc275f14f80f1ed7cc2ade25d7389fc7e','f2c8b840752ba3092df8091a48fe66eb9b2194e06d27bd38af04486bb97256df')
$previous=$expected.Clone()
$previous[1]='b2331a41b6f2a2b5305e258e5f498f385619f14a6fe1c0cc0f562005092ad95b'
$previous[2]='56277043f08bc1eee80fba49ae231697174f24e18e3bda28a9362e44644bb3fc'
function HashArquivo([string]$Path){
 if(!(Test-Path -LiteralPath $Path)){return 'AUSENTE'}
 $obj=Get-Item -Force -LiteralPath $Path
 if($obj.PSIsContainer -or ($obj.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Caminho invalido: $Path"}
 return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}
function CheckGame {
 if(Get-Process -Name 'cubeworld' -ErrorAction SilentlyContinue){throw 'Feche o Cube World antes de continuar.'}
}
CheckGame
if(!(Test-Path -LiteralPath $exe -PathType Leaf)){throw 'Selecione a pasta que contem cubeworld.exe.'}
if(!$Restore -and (HashArquivo $exe) -ne 'A1EFBBD41EEB8DF08395C4D6511194D416CB70A14054B2A2000B9F5CDBCFA65B'){throw 'Versao diferente do Cube World 1.0.0-1 conferido. Nenhum arquivo alterado.'}
foreach($dir in @('Mods','Mods/LocalizationMod','CubeWorld-PTBR-Backup-1')){
 $x=Join-Path $Game $dir
 if((Test-Path -LiteralPath $x) -and ((Get-Item -LiteralPath $x -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Pasta redirecionada: $x"}
}
$ids=0..5
$live=@();$base=@();$files=@();$current=@()
foreach($i in $ids){
 $live+=Join-Path $Game $names[$i]
 $base+=Join-Path $backup "$i.bak"
 $files+=Join-Path $source $names[$i]
 $current+=HashArquivo $live[$i]
 if(!$Restore -and (HashArquivo $files[$i]) -ne $expected[$i]){throw "Falha na verificacao do pacote: $($names[$i])"}
}
if(!$Restore){
 $extra=@(Get-ChildItem -LiteralPath $Game -Filter '*.fip' -File | Where-Object {$_.Name -ne 'CubeModLoader.fip' -and $_.Name -match 'cube|modloader'})
 if($extra.Count){throw 'Existe outro carregador na pasta. Confira os arquivos .fip antes de instalar.'}
 if($current[5] -notin @('AUSENTE','cac2808aee99b7f9528ed5491ddf7133667000b88c1651c3cc60029ad1514130',$expected[5])){throw 'Carregador diferente do 7.1 original. Arquivo preservado.'}
 if($current[4] -notin @('AUSENTE',$expected[4])){throw 'Outra versao de LocalizationMod.dll encontrada. Arquivo preservado.'}
 if($current[1] -notin @('5a54a924d524b51f8fe70f8f7291571e0c808a512f9dcfea8892f9a4607a2a14','b2331a41b6f2a2b5305e258e5f498f385619f14a6fe1c0cc0f562005092ad95b',$expected[1])){throw 'Fonte diferente da original e da fonte incluida no pacote. Arquivo preservado.'}
}
if(Test-Path -LiteralPath $backup){
 if(!(Test-Path -LiteralPath $state -PathType Leaf)){throw "Backup incompleto. Confira $backup antes de continuar."}
 $old=@([IO.File]::ReadAllLines($state))
 if($old.Count -ne 6){throw 'Registro de backup invalido.'}
 foreach($i in $ids){
  if((HashArquivo $base[$i]) -ne $old[$i]){throw "Backup divergente: $($names[$i])"}
  if($current[$i] -notin @($old[$i],$expected[$i],$previous[$i])){throw "Alteracao posterior preservada: $($names[$i])"}
 }
}else{
 if($Restore){throw 'Nenhum backup deste instalador nesta pasta.'}
 $old=$current.Clone()
 $temp=Join-Path $Game ('PTBR-backup-'+[guid]::NewGuid().ToString('N'))
 [void][IO.Directory]::CreateDirectory($temp)
 foreach($i in $ids){
  if($old[$i] -eq 'AUSENTE'){continue}
  $file=Join-Path $temp "$i.bak"
  [IO.File]::Copy($live[$i],$file,$false)
  if((HashArquivo $file) -ne $old[$i]){throw 'Falha ao copiar o backup.'}
 }
 [IO.File]::WriteAllLines((Join-Path $temp 'original.txt'),[string[]]$old)
 [IO.Directory]::Move($temp,$backup)
}
if($Restore){$want=$old;$from=$base;$order=5..0}else{$want=$expected;$from=$files;$order=$ids}
$tx=Join-Path $backup ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tx)
$done=@()
try {
 foreach($i in $order){
  if($current[$i] -eq $want[$i]){continue}
  if($want[$i] -ne 'AUSENTE'){
   $staged=Join-Path $tx "$i.new"
   [IO.File]::Copy($from[$i],$staged,$false)
   if((HashArquivo $staged) -ne $want[$i]){throw 'Erro ao preparar arquivos.'}
  }
 }
 CheckGame
 foreach($i in $order){
  if((HashArquivo $live[$i]) -ne $current[$i]){throw 'Arquivos mudaram durante a operacao.'}
  if($current[$i] -eq $want[$i]){continue}
  $staged=Join-Path $tx "$i.new"
  $prev=Join-Path $tx "$i.old"
  [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($live[$i]))
  if($want[$i] -eq 'AUSENTE'){[IO.File]::Move($live[$i],$prev)}
  elseif($current[$i] -eq 'AUSENTE'){[IO.File]::Move($staged,$live[$i])}
  else{[IO.File]::Replace($staged,$live[$i],$prev)}
  $done=@($i)+$done
  if((HashArquivo $live[$i]) -ne $want[$i]){throw 'Falha na verificacao final.'}
 }
}catch{
 $reason=$_.Exception.Message
 foreach($i in $done){
  $prev=Join-Path $tx "$i.old"
  if($current[$i] -eq 'AUSENTE'){[IO.File]::Delete($live[$i])}
  else{[IO.File]::Copy($prev,$live[$i],$true)}
 }
 throw "Operacao interrompida. $reason Backup: $backup"
}
foreach($i in $done){[IO.File]::Delete((Join-Path $tx "$i.old"))}
[IO.Directory]::Delete($tx)
if($Restore){
 [IO.Directory]::Move($backup,($backup+'-restaurado-'+[guid]::NewGuid().ToString('N').Substring(0,8)))
 Write-Output 'Arquivos anteriores restaurados.'
}else{
 Write-Output 'Traducao instalada. Abra o jogo pela Steam.'
}
