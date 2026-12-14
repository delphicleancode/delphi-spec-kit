# Commands

Use these aliases as plain prompt labels. Only tools with installed command adapters interpret slash commands directly. In other tools use the request column with the feature description.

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
