param([switch]$SemPrompt)

$pasta = $PSScriptRoot
$perguntas = Get-Content -Path (Join-Path $pasta "perguntas.txt") -Encoding UTF8 | Where-Object { $_.Trim() -ne "" }
if ($SemPrompt) {
    $saida = Join-Path $pasta "respostas_sem_rag_sem_prompt.csv"
    $extra = "&semPrompt=true"
} else {
    $saida = Join-Path $pasta "respostas_sem_rag.csv"
    $extra = ""
}
$resultados = @()
$n = 0

foreach ($pergunta in $perguntas) {
    $n++
    Write-Host "[$n/$($perguntas.Count)] $pergunta"
    $url = "http://localhost:8081/api/ask/sem-rag?question=" + [uri]::EscapeDataString($pergunta) + $extra
    try {
        $web = Invoke-WebRequest -Uri $url -Method Get -TimeoutSec 180 -UseBasicParsing
        $json = [System.Text.Encoding]::UTF8.GetString($web.RawContentStream.ToArray())
        $resp = $json | ConvertFrom-Json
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