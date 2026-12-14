# Tasks: [Feature Name]

## Legend

- `[ ]` — Pending
- `[/]` — In progress
- `[x]` — Completed

## 1. Domain Layer

- [ ] Create entity `T[Name]` in `*.Domain.[X].Entity.pas`
  - [ ] Set domain properties and validations
  - [ ] Create enum `T[Name]Status` if necessary
  - [ ] Add XMLDoc

- [ ] Create interface `I[Name]Repository` in `*.Domain.[X].Repository.Intf.pas`
  - [ ] Define CRUD methods (FindById, FindAll, Insert, Update, Delete)
  - [ ] Define specific search methods

## 2. Application Layer

- [ ] Create interface `I[Name]Service` in `*.Application.[X].Service.Intf.pas`
  - [ ] Define business methods

- [ ] Create service `T[Name]Service` in `*.Application.[X].Service.pas`
  - [ ] Constructor injection with `I[Name]Repository`
  - [ ] Implement business validations
  - [ ] Guard clauses in all methods
  - [ ] Methods ≤ 20 lines

## 3. Infrastructure Layer

- [ ] Create `T[Name]Repository` repository in `*.Infra.[X].Repository.pas`
  - [ ] Implement `I[Name]Repository` with FireDAC
  - [ ] Try/finally for TFDQuery temporary
  - [ ] Parameterize all queries (without SQL injection)

- [ ] Update factory in `*.Infra.Factory.pas`
  - [ ] Add `Create[Name]Repository`
  - [ ] Add `Create[Name]Service`

- [ ] Create SQL migration
  - [ ] Table creation script
  - [ ] Test execution on the database

## 4. Presentation Layer

- [ ] Create listing form `Tfrm[Name]List` in `*.Presentation.[X].List.pas`
  - [ ] PageControl with tabSearch
  - [ ] DBGrid for display
  - [ ] Search filters
  - [ ] Buttons: New, Edit, Delete

- [ ] Create `Tfrm[Name]Edit` editing form in `*.Presentation.[X].Edit.pas`
  - [ ] Fields linked to the entity
  - [ ] Visual validation of mandatory fields
  - [ ] Buttons: Save, Cancel

## 5. Tests

- [ ] Create Service unit tests
  - [ ] Creation test with valid data
  - [ ] Validation test with invalid data
  - [ ] Duplicate record test

- [ ] Create Repository tests (using fakes)

## 6. Integration and Review

- [ ] Register form in main menu
- [ ] Test full flow (CRUD)
- [ ] Code review: check SOLID and clean code
- [ ] Check XMLDoc in public APIs
