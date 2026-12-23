$ErrorActionPreference = 'Stop'
$base = 'https://austral-tools.sravera2001.workers.dev'
function Assert($condition, $message) {
  if (-not $condition) { throw $message }
}
$health = Invoke-RestMethod "$base/health"
Assert ($health.status -eq 'ok') 'Health failed'
$headers = @{ Accept = 'application/json, text/event-stream' }
$list = Invoke-RestMethod "$base/mcp" -Method Post -ContentType 'application/json' -Headers $headers -Body '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
$names = @($list.result.tools | ForEach-Object { $_.name })
foreach ($name in @('validate_cuit_batch','validate_cbu_batch','calculate_vat','compound_adjustment','reconcile_payments','audit_invoice_batch')) {
  Assert ($names -contains $name) "Missing tool: $name"
}
$vat = Invoke-RestMethod "$base/v1/run/calculate_vat" -Method Post -ContentType 'application/json' -Body '{"amount":100,"rate_percent":21,"mode":"net"}'
Assert ($vat.ok -and $vat.result.vat_amount -eq 21 -and $vat.result.gross_amount -eq 121) 'VAT mismatch'
$reconcile = Invoke-RestMethod "$base/v1/run/reconcile_payments" -Method Post -ContentType 'application/json' -Body '{"invoices":[{"reference":"DEMO-001","amount":100,"currency":"USD"}],"payments":[{"reference":"DEMO-001","amount":75,"currency":"USD"}],"tolerance":0.01}'
Assert ($reconcile.ok -and $reconcile.result.records[0].status -eq 'partial' -and $reconcile.result.records[0].difference -eq -25) 'Reconciliation mismatch'
Write-Host "PASS - Austral Tools $($health.version), $($names.Count) MCP tools, VAT and reconciliation."
