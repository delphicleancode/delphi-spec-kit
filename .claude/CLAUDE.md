# Delphi AI Spec-Kit

This is the **Delphi AI Spec-Kit**, the development guide for Delphi (Object Pascal) development in this repository.

## Project Stack
- **Language:** Object Pascal (Delphi)
- **Native IDE:** RAD Studio / Delphi
- **Main Frameworks:** VCL, FMX, FireDAC
- **Tests:** DUnitX
- **Build / Tooling:** MSBuild, dcc32/dcc64, Boss (Package Manager)

## Crucial Directives (Memory Management)
- **Watched Blocks (Required):** Each temporary object you instantiate with `.Create` (if it is `TObject` and does not have `Owner`) **MUST** have a `try..finally` on the IMMEDIATELY subsequent line.
  ```pascal
  Obj := TMyClass.Create;
  try
    Obj.DoSomething;
  finally
    Obj.Free; //or FreeAndNil(Obj)
  end;
  ```
- **DO NOT use** `with`.
- **DO NOT create** God Classes. Use SOLID Principles.
- Isolate visual components (FMX/VCL) from strict business rules. Do not access DBGrid or form edits in pure logical units.
- For dependency injection, pass abstractions in the constructor.

## File Organization & Naming (PascalCase)
- Classes: Start with `T` (ex: `TCustomer`).
- Interfaces: Start with `I` (ex: `ICustomer`).
- Exceptions: Start with `E` (ex: `EValidationError`).
- Private attributes or fields: Start with `F` (ex: `FName`).
- Local variables: Start with `L` (ex: `LCustomer`).
- Parameters: Start with `A` (ex: `ACustomer`).
- Unit nomenclature: `Project.Layer.Domain.Feature.pas`

*(See the `AGENTS.md` global file and `rules/` folder for guidelines specific to frameworks such as FireDAC, Rest, Horse and Database).*

## Optional Delphi workflow

Delphi Spec-Kit — An opinionated ecosystem of rules, skills and specifications for AI-assisted Delphi development.

Work under specs/FEATURE using templates in .specify. Preserve the constitution and link each acceptance ID through plan, tasks and verification.

Use these aliases as prompt labels when requested. Follow the corresponding instructions below. Write project artifacts in English.

### /delphi.constitution

Inspect project files for compiler targets, packages and database drivers. Compare them to .specify/constitution.md and record project-specific exceptions with reasons. Preserve the universal rules.

**Example** — Require Win32 support and fake repositories for a VCL customer editor.

### /delphi.specify

Use spec-template.md. Give each behavior a stable AC number, trigger and observable result. Include failures, exclusions and unresolved choices. Keep implementation details in the plan.

**Example** — AC-01 requires an empty name to fail before persistence.

### /delphi.clarify

Compare each AC to existing behavior. Ask only about consequential missing decisions. Record answers and affected IDs in spec.md. Leave unanswered criteria pending.

**Example** — Decide whether whitespace-only names count as empty.

### /delphi.plan

Use plan-template.md. Map each AC to a unit and interface, dependencies, ownership, transaction scope and failure handling. Flag UI thread boundaries and migrations.

**Example** — Inject ICustomerRepository into TCustomerService and keep validation outside the form.

### /delphi.tasks

Use tasks-template.md. Assign each task an ID, prerequisite, AC, target unit and observable check. Place a failing DUnitX case before the corresponding production change.

**Example** — T01 adds Save_BlankName_RejectsInput before T02 implements validation.

### /delphi.analyze

Use checklist-template.md. Join AC IDs to tasks, tests and plan contracts. Report missing links, circular uses, conflicting requirements and stale tasks by location. Leave blocked tasks open.

**Example** — Flag AC-01 if Save has no rejection test.

### /delphi.implement

Select the next unblocked task. Capture a failing behavioral test, implement the smallest change and rerun the fixture. Record the changed units and test results before advancing.

**Example** — Trim AName and reject a blank value before calling Save.

### /delphi.verify

Use verification-template.md. Rebuild from source, run DUnitX and compare executed XML cases with every AC. Check manual UI criteria separately. Report failures and missing evidence.

**Example** — Check that the fake repository received zero writes on rejection.
