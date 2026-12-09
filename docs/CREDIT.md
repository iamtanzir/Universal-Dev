# Credit enforcement

Tanzir Ahmed's credit is required in every copy, fork, derivative, rebrand and
redistribution of Universal Dev.

## Three layers of enforcement

| Layer | Mechanism |
|---|---|
| **Legal** | GPL-3.0 (LICENSE) + the attribution requirement in NOTICE: the copyright notice and the credit line must be retained. Removing them violates the license. |
| **Build** | `tool/check-credit.ps1` runs in CI. If any required file loses the credit, the pipeline fails and no release is published. |
| **Runtime** | The credit is rendered in the app UI (sample footer, desktop shell, About) and embedded as a string in the C/C++ library, so binaries carry it too. |

## Required credit

```
Developed by Tanzir Ahmed (https://github.com/iamtanzir)
```

Machine-readable copy: [CREDITS.json](../CREDITS.json)

## Check it yourself

```powershell
pwsh -File tool\check-credit.ps1
```

## Honest limit

Open source can always be modified. These layers make removal a **license
violation that fails the build and is visible in the UI and binaries** - not a
technical impossibility to tamper with. If you redistribute Universal Dev,
keep the credit.
