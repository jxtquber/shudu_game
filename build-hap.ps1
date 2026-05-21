$ErrorActionPreference = 'Stop'

$env:DEVECO_SDK_HOME = 'C:\Program Files\Huawei\DevEco Studio\sdk'
$env:JAVA_HOME = 'C:\Program Files\Huawei\DevEco Studio\jbr'
$env:PATH = "$env:JAVA_HOME\bin;C:\Program Files\Huawei\DevEco Studio\tools\node;$env:PATH"

& 'C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat' `
  --mode module `
  -p module=entry@default `
  -p product=default `
  -p buildMode=debug `
  clean assembleHap `
  --no-daemon
