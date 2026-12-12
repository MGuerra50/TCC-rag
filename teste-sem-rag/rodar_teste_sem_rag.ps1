$pasta = $PSScriptRoot
$perguntas = Get-Content -Path (Join-Path $pasta "perguntas.txt") -Encoding UTF8 | Where-Object { $_.Trim() -ne "" }
$saida = Join-Path $pasta "respostas_sem_rag.csv"
$resultados = @()
$n = 0

foreach ($pergunta in $perguntas) {
    $n++
    Write-Host "[$n/$($perguntas.Count)] $pergunta"
    $url = "http://localhost:8081/api/ask/sem-rag?question=" + [uri]::EscapeDataString($pergunta)
    try {
        $resp = Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 180
        $resposta = [string]$resp.answer
    } catch {
        $resposta = "ERRO NA CHAMADA: $($_.Exception.Message)"
    }
    $resultados += [pscustomobject]@{
        "N"             = $n
        "Pergunta"      = $pergunta
        "Resposta"      = $resposta
        "Classificacao" = ""
        "Observacao"    = ""
    }
    Start-Sleep -Seconds 5
}
$resultados | Export-Csv -Path $saida -NoTypeInformation -Delimiter ";" -Encoding UTF8
Write-Host "Concluido. Respostas salvas em $saida"