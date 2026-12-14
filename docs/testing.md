# Testing

Use local TFake implementations in DUnitX fixtures. Name tests Action_Condition_ExpectedResult. Check success, boundary and rejected inputs. Use disposable storage for integration tests.

```powershell
$out = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $out
dcc32 -B -DCI "-E$out" "-N0$out" MyTests.dpr
if ($LASTEXITCODE) { throw "Build failed" }
& "$out\MyTests.exe" "--xmlfile:$out\results.xml" --exitbehavior:Continue
if ($LASTEXITCODE) { throw "Tests failed" }
```

Replace MyTests with your console runner. Inspect the new XML for actual executed cases. A missing report or skipped case cannot verify a requirement.

## Check a DUnitX NUnit report

Before the clean build capture $StartedUtc with [datetime]::UtcNow. Save the compiler exit code immediately. List one Id,Test pair per line in a CSV file with that header. Use exact test method names. Supply the complete expected ID list from the specification independently of the CSV.

~~~powershell
./scripts/Test-Evidence.ps1 -Report $Report -Matrix cases.csv -RequiredId AC-01,AC-02 -StartedUtc $StartedUtc -BuildExitCode $CompilerExit
~~~

Run this optional check from the kit checkout. A stale report, a failed build or an unmatched, ambiguous or unexecuted test blocks verification. Check the runner exit code separately. Record UI observations manually.

## Run the discount example

From a RAD Studio PowerShell session, run [Test-Example.ps1](../scripts/Test-Example.ps1) from the repository root. It compiles the [DUnitX runner](../examples/discount/DiscountTests.dpr) in a temporary directory and checks three acceptance IDs against a fresh NUnit XML report. The [test fixture](../examples/discount/Discount.Tests.Orders.Service.pas) verifies the zero and maximum discounts and proves an invalid discount never reaches persistence.
