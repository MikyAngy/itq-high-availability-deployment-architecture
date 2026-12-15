param([ValidateSet('Preparar','1-3','2-1','2-2')][string]$Practica = 'Preparar')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function K {
    & kubectl --context docker-desktop @args
    if ($LASTEXITCODE -ne 0) { throw "kubectl falló: $args" }
}
$u1 = 'unidad-1-ha-architecture/02-laboratorio'
$u2 = 'unidad-2-kubernetes/02-laboratorio'
if ($Practica -eq 'Preparar') {
    foreach ($lab in @('1-3','2-1','2-2')) {
        K create namespace "evidencias-$lab"
    }
    K -n evidencias-1-3 apply -f "$u1/proyecto-base-unidad-01/catalog-service/k8s/01-deployment.yaml" -f "$u1/proyecto-base-unidad-01/catalog-service/k8s/02-service.yaml"
    K -n evidencias-1-3 patch deployment catalog-service --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/imagePullPolicy","value":"Always"}]'
    # La guía 2.1 fija namespace: default; la copia cambia únicamente el namespace.
    $demo = Get-Content "$u2/demo-deployment.yaml" -Raw
    $demo.Replace('namespace: default','namespace: evidencias-2-1') | Set-Content "$u2/laboratorio-clase-2-1/evidencias/00-demo-aislada.yaml" -Encoding utf8
    K apply -f "$u2/laboratorio-clase-2-1/evidencias/00-demo-aislada.yaml"
    K -n evidencias-2-2 apply -f "$u2/proyecto-base-unidad-02/catalog-service/k8s/01-deployment.yaml" -f "$u2/proyecto-base-unidad-02/catalog-service/k8s/02-service.yaml"
    git show '3f5cb43:unidad-2-kubernetes/02-laboratorio/proyecto-base-unidad-02/inventory-service/k8s/deployment-service.yaml' | Set-Content "$u2/laboratorio-clase-2-2/evidencias/00-inventory-lab-2-2.yaml" -Encoding utf8
    K -n evidencias-2-2 apply -f "$u2/laboratorio-clase-2-2/evidencias/00-inventory-lab-2-2.yaml"
    foreach ($lab in @('1-3','2-1','2-2')) {
        $deployment = if ($lab -eq '2-1') { 'core-demo-quarkus' } else { 'catalog-service' }
        K -n "evidencias-$lab" rollout status "deployment/$deployment" --timeout=180s
    }
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s
    return
}
if ($Practica -eq '1-3') {
    $e = "$u1/laboratorio-clase-1-3/evidencias"
    K -n evidencias-1-3 get pods -o wide | Tee-Object "$e/06-pods.txt"
    $pod = K -n evidencias-1-3 get pods -l app=catalog-service -o 'jsonpath={.items[0].metadata.name}'
    K -n evidencias-1-3 describe pod $pod | Tee-Object "$e/07-describe-pod.txt"
    foreach ($endpoint in @('v1/products','health','ready','live')) {
        "GET /$endpoint" | Tee-Object "$e/08-endpoints.txt" -Append
        K -n evidencias-1-3 exec $pod '--' curl -sS -i "http://localhost:8080/$endpoint" | Tee-Object "$e/08-endpoints.txt" -Append
    }
    return
}
if ($Practica -eq '2-1') {
    $e = "$u2/laboratorio-clase-2-1/evidencias"
    K get pods -n kube-system -o wide | Tee-Object "$e/01-control-plane.txt"
    K get componentstatuses | Tee-Object "$e/02-componentstatuses.txt"
    K -n evidencias-2-1 get events --sort-by=.metadata.creationTimestamp | Tee-Object "$e/03-eventos.txt"
    K -n evidencias-2-1 get pods '-o=custom-columns=NAME:.metadata.name,IP:.status.podIP,NODE:.spec.nodeName' | Tee-Object "$e/04-ips.txt"
    $pods = (K -n evidencias-2-1 get pods -l app=core-demo -o json | ConvertFrom-Json).items
    "Origen: $($pods[1].metadata.name); destino: $($pods[0].metadata.name) ($($pods[0].status.podIP))" | Tee-Object "$e/05-pod-a-pod.txt"
    K -n evidencias-2-1 exec $pods[1].metadata.name '--' curl -sS -i "http://$($pods[0].status.podIP):8080/v1/products" | Tee-Object "$e/05-pod-a-pod.txt" -Append
    K -n evidencias-2-1 get 'deployment,replicaset,pods' -l app=core-demo | Tee-Object "$e/06-jerarquia.txt"
    return
}
if ($Practica -eq '2-2') {
    $e = "$u2/laboratorio-clase-2-2/evidencias"
    K -n evidencias-2-2 get 'pods,svc' -o wide | Tee-Object "$e/01-despliegue.txt"
    $pod = K -n evidencias-2-2 get pods -l app=inventory-service -o 'jsonpath={.items[0].metadata.name}'
    K -n evidencias-2-2 describe pod $pod | Tee-Object "$e/02-probes.txt"
    "$(Get-Date -Format o) Eliminación manual: $pod" | Tee-Object "$e/03-autocuracion.txt"
    K -n evidencias-2-2 delete pod $pod | Tee-Object "$e/03-autocuracion.txt" -Append
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s | Tee-Object "$e/03-autocuracion.txt" -Append
    K -n evidencias-2-2 get pods -l app=inventory-service | Tee-Object "$e/03-autocuracion.txt" -Append
    K -n evidencias-2-2 get events --sort-by=.metadata.creationTimestamp | Tee-Object "$e/03-autocuracion.txt" -Append
    # Restaurar 1.0.0 antes de demostrar una actualización real a 1.1.0.
    K -n evidencias-2-2 set image deployment/inventory-service inventory-service=mikyangy/inventory-service:1.0.0 | Tee-Object "$e/04-preparacion-v1.txt"
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s | Tee-Object "$e/04-preparacion-v1.txt" -Append
    K -n evidencias-2-2 run evidencia-trafico --image=busybox:1.37 --restart=Never --command '--' sh -c 'i=0; while [ "$i" -lt 150 ]; do printf "%s " "$(date -u +%FT%TZ)"; wget -T 3 -q -O- http://inventory-service/v1/inventory || printf "ERROR"; echo; i=$((i+1)); sleep 1; done'
    K -n evidencias-2-2 wait --for=condition=Ready pod/evidencia-trafico --timeout=90s
    K -n evidencias-2-2 set image deployment/inventory-service inventory-service=mikyangy/inventory-service:1.1.0 | Tee-Object "$e/05-rolling-update.txt"
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s | Tee-Object "$e/05-rolling-update.txt" -Append
    $pods = (K -n evidencias-2-2 get pods -l app=inventory-service -o json | ConvertFrom-Json).items | Where-Object { -not $_.metadata.deletionTimestamp }
    foreach ($item in $pods) {
        $item.metadata.name | Tee-Object "$e/05-rolling-update.txt" -Append
        K -n evidencias-2-2 exec $item.metadata.name '--' curl -sS http://localhost:8080/v1/inventory | Tee-Object "$e/05-rolling-update.txt" -Append
    }
    K -n evidencias-2-2 rollout undo deployment/inventory-service | Tee-Object "$e/07-rollback.txt"
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s | Tee-Object "$e/07-rollback.txt" -Append
    $active = (K -n evidencias-2-2 get pods -l app=inventory-service -o json | ConvertFrom-Json).items | Where-Object { -not $_.metadata.deletionTimestamp }
    foreach ($item in $active) {
        $item.metadata.name | Tee-Object "$e/07-rollback.txt" -Append
        K -n evidencias-2-2 exec $item.metadata.name '--' curl -sS http://localhost:8080/v1/inventory | Tee-Object "$e/07-rollback.txt" -Append
    }
    K -n evidencias-2-2 set image deployment/inventory-service inventory-service=mikyangy/inventory-service:1.1.0
    K -n evidencias-2-2 rollout status deployment/inventory-service --timeout=180s
    K -n evidencias-2-2 logs evidencia-trafico -f | Tee-Object "$e/06-trafico-durante-update-y-rollback.txt"
    $traffic = @(Get-Content "$e/06-trafico-durante-update-y-rollback.txt" | Where-Object { $_ -match '^\d{4}-.*Z ' })
    $errors = @($traffic | Where-Object { $_ -match ' ERROR$' })
    $ok = @($traffic | Where-Object { $_ -like '*"status":"UP"*' })
    @("Solicitudes registradas: $($traffic.Count)", "Respuestas UP: $($ok.Count)", "Errores de conexión: $($errors.Count)", 'El rollout exitoso no garantiza cero interrupciones; revisa el log completo.', '', 'Instantes con error:') + $errors | Set-Content "$e/08-resumen-trafico.txt" -Encoding utf8
    K -n evidencias-2-2 delete pod evidencia-trafico
}
