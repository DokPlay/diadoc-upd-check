[Русская версия](README.ru.md)

# Diadoc UPD Line Check

Check each line of a universal transfer document (UPD) even when its declared total agrees with the submitted lines.

```mermaid
flowchart TD
    A["UPD lines"] --> B["Round each product and sum stated amounts"]
    B --> C{"All checks pass?"}
    C -->|Yes| D["Return net total"]
    C -->|No| E["List issues by row"]
    classDef source fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e
    classDef check fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef passed fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef review fill:#ffe4e6,stroke:#e11d48,color:#881337
    class A,B source
    class C check
    class D passed
    class E review
```

## Server-side example

Supply a string item code and numeric quantity, unit price and net amount. Each row needs a code, a positive quantity and a nonnegative price. `LineNet` must equal `Round(Quantity * UnitPrice, 2)`. `NetSum` adds the stated amounts. Row numbers start at 1. Row 0 denotes an empty document or header discrepancy.

```bsl
InvoiceRows = New Array;
Fields = "ItemCode, Quantity, UnitPrice, LineNet";
InvoiceRows.Add(New Structure(Fields, "BLUE-7", 3, 1.234, 3.70));
InvoiceRows.Add(New Structure(Fields, "GOLD-3", 2, 1.88, 3.77));
Report = DiadocUpdCheck.CheckLines(InvoiceRows, 7.47);
```

**Expected result** — `Report.IsValid = False`, `NetSum = 7.47`. The only issue is `LineMismatch` at row 2. Two units at 1.88 cost 3.76.

## Run in 1C:Enterprise 8.3.27.1989

1. Create an empty sandbox infobase without a standard configuration. In Designer, add a common module named `DiadocUpdCheck`.
2. Enable **Server** and, for the client test entry point, **Server call**. Disable **Global**, client contexts, **External connection**, **Privileged** and return value reuse.
3. Paste [the module source](src/Module.bsl) into the common module. In the managed application module, create the startup event handler (`OnStart`) and insert the following line in its body.

```bsl
Message(String(DiadocUpdCheck.RunTests()));
```

4. Update the database configuration and start 1C:Enterprise. A successful run displays **6**. The first failed check raises an exception.

For server-only use, remove the startup test call and disable **Server call**.

## Scope

This standalone demo uses fictional normalized data. It makes no Diadoc API requests or database writes. All amounts use one currency. The checks cover pre-tax arithmetic only. XML parsing, VAT, discounts, signatures and legal validation are outside this module.

[MIT License](LICENSE)
