# Structure and Conventions — Delphi

## Layered Architecture

```
src/
├── Domain/           ← Entities, value objects, repository interfaces
│   ├── Customer/
│   │   ├── MyApp.Domain.Customer.Entity.pas
│   │   └── MyApp.Domain.Customer.Repository.Intf.pas
│   └── Order/
│       ├── MyApp.Domain.Order.Entity.pas
│       └── MyApp.Domain.Order.Repository.Intf.pas
│
├── Application/      ← Services, Use Cases, DTOs
│   ├── Customer/
│   │   ├── MyApp.Application.Customer.Service.pas
│   │   └── MyApp.Application.Customer.Service.Intf.pas
│   └── Order/
│       └── MyApp.Application.Order.Service.pas
│
├── Infrastructure/   ← Concrete implementations and data access
│   ├── Customer/
│   │   └── MyApp.Infra.Customer.Repository.pas
│   ├── Database/
│   │   └── MyApp.Infra.Database.Connection.pas
│   └── Factory/
│       └── MyApp.Infra.Factory.pas
│
└── Presentation/     ← Forms VCL/FMX, ViewModels
    ├── Customer/
    │   ├── MyApp.Presentation.Customer.List.pas
    │   └── MyApp.Presentation.Customer.Edit.pas
    └── Main/
        └── MyApp.Presentation.Main.pas
```

## Dependency Rule

```
Presentation → Application → Domain ← Infrastructure
```

- **Domain** never depends on other layers
- **Application** depends only on Domain (interfaces)
- **Infrastructure** implements Domain interfaces
- **Presentation** depends on Application (via interfaces)

## Unit Naming

### Standard
```
{Project}.{Layer}.{Domain}.{Feature}.pas
```

### Examples per Layer

| Layer | Standard | Example |
|--------|--------|---------|
| Domain | `*.Domain.*.Entity.pas` | `MyApp.Domain.Customer.Entity.pas` |
| Domain | `*.Domain.*.Repository.Intf.pas` | `MyApp.Domain.Customer.Repository.Intf.pas` |
| Application | `*.Application.*.Service.pas` | `MyApp.Application.Customer.Service.pas` |
| Infrastructure | `*.Infra.*.Repository.pas` | `MyApp.Infra.Customer.Repository.pas` |
| Presentation | `*.Presentation.*.View.pas` | `MyApp.Presentation.Customer.Edit.pas` |

## Component Naming in Forms

| Component | Prefix | Example |
|-----------|---------|---------|
| TButton | `btn` | `btnSave`, `btnCancel`, `btnSearch` |
| TEdit | `edt` | `edtName`, `edtEmail` |
| TLabel | `lbl` | `lblName`, `lblStatus` |
| TComboBox | `cmb` | `cmbStatus`, `cmbCity` |
| TDBGrid | `dbg` | `dbgCustomers`, `dbgOrders` |
| TPanel | `pnl` | `pnlTop`, `pnlButtons` |
| TPageControl | `pgc` | `pgcMain` |
| TTabSheet | `tab` | `tabSearch`, `tabEdit` |
| TDataSource | `ds` | `dsCustomers` |
| TFDQuery | `qry` | `qryCustomers` |
| TFDConnection | `con` | `conMain` |

## Unit Sections

```pascal
unit ExampleUnit;

interface                    // Public section

uses                         // Interface dependencies

type                         // Type declarations
  // 1. Enums and records
  // 2. Interfaces
  // 3. Classes (public before published)

const                        // Public constants

implementation               // Private section

uses                         // Implementation dependencies

{ TMyClass }             // Group sections by class

end.
```
