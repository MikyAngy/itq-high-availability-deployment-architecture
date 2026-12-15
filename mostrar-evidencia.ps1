param(
    [Parameter(Mandatory)][ValidateSet('1.1','1.2','1.3','2.1','2.2')][string]$Practica,
    [Parameter(Mandatory)][int]$Captura
)
$ErrorActionPreference = 'Stop'
$lab = $Practica.Replace('.','-')
$unit = if ($Practica.StartsWith('1')) {'unidad-1-ha-architecture'} else {'unidad-2-kubernetes'}
$folder = Join-Path $PSScriptRoot "$unit/02-laboratorio/laboratorio-clase-$lab/evidencias"
$items = switch ($Practica) {
 '1.1' { @(
    @{Name='01-resultados'; Files=@('01-availability-baseline.txt'); Tail=$false},
    @{Name='02-health-original'; Files=@('03-health-version-original.txt'); Tail=$false}
 ) }
 '1.2' { @(
    @{Name='01-diff'; Files=@('03-catalog-resource.diff'); Tail=$false},
    @{Name='02-build-success'; Files=@('05-compilacion-contenedor.txt'); Tail=$true}
 ) }
 '1.3' { @(
    @{Name='01-docker-push'; Files=@('04-docker-push.txt'); Tail=$true},
    @{Name='03-yaml'; Files=@('02-deployment.yaml'); Tail=$false},
    @{Name='04-pod-running'; Files=@('06-pods.txt'); Tail=$false},
    @{Name='05-probes-eventos'; Files=@('07-describe-pod.txt'); Tail=$false},
    @{Name='06-endpoints'; Files=@('08-endpoints.txt'); Tail=$false}
 ) }
 '2.1' { @(
    @{Name='01-control-plane'; Files=@('01-control-plane.txt','02-componentstatuses.txt'); Tail=$false},
    @{Name='02-eventos'; Files=@('03-eventos.txt'); Tail=$false},
    @{Name='03-red-plana'; Files=@('04-ips.txt','05-pod-a-pod.txt'); Tail=$false},
    @{Name='04-jerarquia'; Files=@('06-jerarquia.txt'); Tail=$false}
 ) }
 '2.2' { @(
    @{Name='01-despliegue'; Files=@('01-despliegue.txt'); Tail=$false},
    @{Name='02-probes'; Files=@('02-probes.txt'); Tail=$false},
    @{Name='03-autocuracion'; Files=@('03-autocuracion.txt'); Tail=$false},
    @{Name='04-rolling-update'; Files=@('05-rolling-update.txt'); Tail=$false},
    @{Name='05-trafico'; Files=@('08-resumen-trafico.txt'); Tail=$false},
    @{Name='06-rollback'; Files=@('07-rollback.txt'); Tail=$false}
 ) }
}
if ($Captura -lt 1 -or $Captura -gt $items.Count) { throw "Captura válida: 1 a $($items.Count)" }
$item = $items[$Captura - 1]
try { Clear-Host } catch { } # También permite mostrar los logs en una terminal sin consola interactiva.
Write-Host "LABORATORIO $Practica - $($item.Name)" -ForegroundColor Cyan
Write-Host 'Evidencia de ejecucion registrada (no es una nueva prueba).'
if ($Practica -eq '1.1' -and $Captura -eq 1) {
    $lines = @(Get-Content (Join-Path $folder '01-availability-baseline.txt'))
    $records = @($lines | ForEach-Object {
        if ($_ -match '^(\d+)\s+(\d{3})\s+([\d.]+)\s+(.*)$') {
            [pscustomobject]@{
                Solicitud = $Matches[1]; HTTP = [int]$Matches[2]
                Tiempo_s = [double]::Parse($Matches[3], [Globalization.CultureInfo]::InvariantCulture)
                Body = $Matches[4]
            }
        }
    })
    if ($records.Count -ne $lines.Count) { throw 'Hay registros que no pudieron analizarse.' }
    Write-Host "`nFuente: 01-availability-baseline.txt ($($records.Count) solicitudes)"
    Write-Host 'Extracto del archivo; cuerpos truncados a 100 caracteres.'
    Write-Host 'Solicitud HTTP Tiempo_s Respuesta'
    foreach ($record in @($records | Select-Object -First 6) + @($records | Select-Object -Last 2)) {
        $body = $record.Body
        if ($body.Length -gt 100) { $body = $body.Substring(0, 100) + '...' }
        Write-Host ('{0}       {1}  {2:F6} {3}' -f $record.Solicitud, $record.HTTP, $record.Tiempo_s, $body)
    }
    $http200 = @($records | Where-Object { $_.HTTP -eq 200 }).Count
    $success = @($records | Where-Object { $_.Body -like '*"status":"SUCCESS"*' }).Count
    $times = @($records.Tiempo_s | Sort-Object)
    Write-Host "`nRESUMEN CALCULADO SOBRE EL ARCHIVO COMPLETO" -ForegroundColor Green
    Write-Host "Total: $($records.Count) | SUCCESS: $success | HTTP 200: $http200 | HTTP distinto de 200: $($records.Count - $http200)"
    Write-Host ('Disponibilidad HTTP observada: {0:F2}%' -f (100 * $http200 / $records.Count))
    Write-Host ('Latencia (s): media {0:F6} | P95 {1:F6} | maxima {2:F6}' -f ($times | Measure-Object -Average).Average, $times[[math]::Ceiling(.95 * $times.Count) - 1], $times[-1])
    return
}
foreach ($file in $item.Files) {
    Write-Host "`nFuente: $file" -ForegroundColor Green
    if ($item.Tail) { Get-Content (Join-Path $folder $file) -Tail 28 } else { Get-Content (Join-Path $folder $file) }
}
