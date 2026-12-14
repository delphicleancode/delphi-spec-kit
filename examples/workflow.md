# Delphi Spec-Kit walkthrough

> /delphi.constitution Add an order discount with a maximum of 10%. Reject 11% before writing to FireDAC. Preserve the total for zero discount.

Work under specs/FEATURE using templates in .specify. Preserve the constitution and link each acceptance ID through plan, tasks and verification.

| Input | Expected result | DUnitX case |
|---|---|---|
| 0% on 100 | 100 | Calculate_Zero_ReturnsSubtotal |
| 10% on 100 | 90 | Calculate_Maximum_ReturnsDiscountedTotal |
| 11% | Reject before saving | Save_AboveLimit_DoesNotWrite |

| Command alias | Natural language request | Example |
|---|---|---|
| `/delphi.constitution` | Establish Delphi project constraints | Require Win32 support and fake repositories for a VCL customer editor. |
| `/delphi.specify` | Write testable feature requirements | AC-01 requires an empty name to fail before persistence. |
| `/delphi.clarify` | Resolve ambiguous acceptance criteria | Decide whether whitespace-only names count as empty. |
| `/delphi.plan` | Design Delphi contracts and dependencies | Inject ICustomerRepository into TCustomerService and keep validation outside the form. |
| `/delphi.tasks` | Order the work by dependency | T01 adds Save_BlankName_RejectsInput before T02 implements validation. |
| `/delphi.analyze` | Find gaps before implementation | Flag AC-01 if Save has no rejection test. |
| `/delphi.implement` | Implement a specified Delphi feature | Trim AName and reject a blank value before calling Save. |
| `/delphi.verify` | Verify implementation against the specification | Check that the fake repository received zero writes on rejection. |

## Example artifacts

[Spec](discount/spec.md) · [Plan](discount/plan.md) · [Tasks](discount/tasks.md)

## Run the discount example

From a RAD Studio PowerShell session, run [Test-Example.ps1](../scripts/Test-Example.ps1) from the repository root. It compiles the [DUnitX runner](../examples/discount/DiscountTests.dpr) in a temporary directory and checks three acceptance IDs against a fresh NUnit XML report. The [test fixture](../examples/discount/Discount.Tests.Orders.Service.pas) verifies the zero and maximum discounts and proves an invalid discount never reaches persistence.
