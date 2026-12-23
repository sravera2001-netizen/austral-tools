# Austral Tools

Deterministic finance-operations tools for AI agents and back-office workflows. The current beta specializes in Argentina and includes currency-agnostic payment reconciliation and arithmetic.

- Live service: https://austral-tools.sravera2001.workers.dev/
- MCP endpoint (Streamable HTTP): https://austral-tools.sravera2001.workers.dev/mcp
- Human documentation: https://austral-tools.sravera2001.workers.dev/docs
- OpenAPI 3.1: https://austral-tools.sravera2001.workers.dev/openapi.json
- Machine-readable tool catalog: https://austral-tools.sravera2001.workers.dev/v1/tools
- Registry identity: `io.github.sravera2001-netizen/austral-tools`
- Live health and version: https://austral-tools.sravera2001.workers.dev/health

## What can I use it for?

- `reconcile_payments`: reconcile invoices and payments by exact reference and currency; detect partial, unpaid, overpaid and orphan records.
- `calculate_vat`: calculate net, tax and gross amounts using a caller-supplied rate.
- `compound_adjustment`: apply an ordered sequence of percentage changes.
- `validate_cuit_batch`: check Argentine CUIT/CUIL format and checksum.
- `validate_cbu_batch`: check both Argentine CBU checksum blocks.
- `audit_invoice_batch`: check single-rate Argentine invoices for CUIT checksum errors, duplicates and arithmetic discrepancies.

The public beta has no API key or per-call fee. Most batch tools accept up to 100 records per input list. The maximum JSON request is 256 KiB. Hosting quotas and availability limits apply; there is no guaranteed SLA.

## Connect from an MCP client

Add a remote Streamable HTTP server using this URL:

```json
{
  "mcpServers": {
    "austral_tools": {
      "type": "http",
      "url": "https://austral-tools.sravera2001.workers.dev/mcp"
    }
  }
}
```

Configuration syntax varies by MCP client. The live server advertises its supported protocol versions.

## REST example

```bash
curl -X POST https://austral-tools.sravera2001.workers.dev/v1/run/reconcile_payments \
  -H "Content-Type: application/json" \
  -d '{"invoices":[{"reference":"DEMO-001","amount":100,"currency":"USD"}],"payments":[{"reference":"DEMO-001","amount":75,"currency":"USD"}],"tolerance":0.01}'
```

Expected: the invoice is marked partial and the difference is -25 currency units. The tool does not transfer funds or access bank accounts.

## Reproducible smoke test

Run `powershell -ExecutionPolicy RemoteSigned -File ./smoke-test.ps1` on Windows if you permit scripts on your device, or paste the script into an open PowerShell terminal.

The smoke test uses synthetic records, tests the live health endpoint, lists MCP tools and checks VAT and reconciliation responses. It does not purchase anything or send real financial information.

## Scope and privacy

This hosted service performs deterministic data validation and arithmetic. It does not validate tax registration, bank account ownership, CAE, applicable legal tax rates or official index values. Invoice audit currently assumes one rate per invoice, without separate taxes, fees or perceptions. Records are supplied by the caller. Avoid unnecessary sensitive inputs.

The service's published privacy information is at https://austral-tools.sravera2001.workers.dev/privacy.

This repository is a public documentation and integration repository, not the backend source code. Pro plans and cross-border payment options are under evaluation; no payment or subscription is currently required for the six public tools.
