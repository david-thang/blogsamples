# CLAUDE.md — AI Assistant Guide for blogsamples

This file provides context and conventions for AI assistants (e.g., Claude Code) working in this repository.

---

## Repository Overview

**blogsamples** is a collection of independent .NET reference/sample projects published alongside blog posts at [codingfreaks](https://codingfreaks.de). Each subdirectory is a self-contained sample demonstrating a specific .NET pattern or technology. The projects are not meant to form a single deployable application — they are educational reference code.

---

## Repository Structure

```
blogsamples/
├── ApiVersioningSample/      # ASP.NET Core 3.1 REST API versioning + Swagger
├── AspNetIdentity/           # Full-stack ASP.NET Identity sample (layered architecture)
├── DatabaseUnitTests/        # Unit-testing patterns for database layers
├── IronPdf/                  # PDF generation using IronPDF + Handlebars templates
├── MvvmSample/               # WPF desktop app using MVVM pattern
├── .gitattributes            # Line-ending normalization for .NET projects
├── .gitignore                # Standard Visual Studio / C# ignore rules
├── LICENSE
└── README.md
```

Each top-level folder is an independent Visual Studio solution with its own `.sln` file and NuGet package management.

---

## Project Summaries

### 1. `ApiVersioningSample/` — ASP.NET Core API Versioning
- **Target**: .NET Core 3.1 (`netcoreapp3.1`)
- **Purpose**: Demonstrates URL-segment-based API versioning with Swagger UI per version
- **Key packages**: `Microsoft.AspNetCore.Mvc.Versioning.ApiExplorer` 4.1.1, `Swashbuckle.AspNetCore` 5.5.1
- **Notable**: XML documentation is generated and served through Swagger; the v2_0 controller folder exists but is excluded from compilation
- **Entry**: `Program.cs` → `Startup.cs`
- **Structure**:
  ```
  Controllers/
    v1_0/ArticleController.cs
    v1_1/ArticleController.cs
  Models/
    v1_0/ArticleModel.cs
    v1_1/ArticleModel.cs
  ```

### 2. `AspNetIdentity/` — Layered ASP.NET Identity Sample
- **Target**: .NET Framework 4.6.1
- **Purpose**: Full-stack authentication/authorization reference using ASP.NET Identity
- **Architecture**: Strict layered architecture — Data → Logic → Services → UI
- **Layer breakdown**:
  | Folder | Project | Responsibility |
  |--------|---------|----------------|
  | `Data/Data.Core/` | Entity Framework models | Data entities, DbContext |
  | `Data/Data.Database/` | SQL Server database project (`.sqlproj`) | Schema, T4 templates |
  | `Logic/Logic.Shared/` | Interfaces, enums, transport models | Cross-layer contracts |
  | `Logic/Logic.Core/` | Repositories, extensions, event args | Business logic |
  | `Logic/Logic.Ui/` | ViewModels, services, managers | Presentation logic |
  | `Services/Services.Api/` | ASP.NET Web API controllers | REST endpoints |
  | `Ui/Ui.WebApp/` | ASP.NET MVC website | Bootstrap-based UI |
  | `Tests/Tests.Logic.Core/` | MSTest unit tests | Business logic tests |
  | `Tests/Tests.TestConsole/` | Console test harness | Manual integration tests |
- **Namespace convention**: `codingfreaks.AspNetIdentity.<Layer>.<Project>`

### 3. `DatabaseUnitTests/` — Database Unit Testing
- **Target**: .NET Framework 4.5.1
- **Purpose**: Shows how to unit-test Entity Framework data layers
- **Key packages**: `EntityFramework` 6.2.0, `MSTest.TestFramework` 1.2.0, `MSBuild.Extension.Pack` 1.9.1
- **Notable build behavior**: An `AfterBuild` MSBuild target auto-rewrites the database connection string's `initial catalog` in the output config to `unittest-<machinename>` — ensuring tests always use a machine-specific test database
- **Namespace convention**: `codingfreaks.DatabaseUnitTests.<Layer>.<Project>`

### 4. `IronPdf/` — PDF Generation
- **Target**: .NET Core (console application)
- **Purpose**: Demonstrates generating PDFs from Handlebars HTML templates using IronPDF
- **Key packages**: `IronPdf` 2020.6.0, `Handlebars.NET` 1.10.1, `MMLib.RapidPrototyping` 1.3.0
- **Structure**:
  ```
  Models/       Invoice.cs, InvoicePosition.cs
  Helpers/      InvoiceHelper.cs
  Templates/    Invoice.html, InvoiceRow.html, Invoice.css, logo.jpg
  Program.cs    (async Main)
  ```

### 5. `MvvmSample/` — WPF MVVM Pattern
- **Target**: WPF desktop application
- **Purpose**: Reference implementation of MVVM with WPF
- **Structure**:
  ```
  Logic/Logic.Ui/         ViewModels, messages, converters, base types
  Ui/Ui.Desktop/          WPF application
  Ui/Ui.TestConsole/      Console harness for ViewModel testing
  ```

---

## Technology Stack

| Technology | Usage |
|---|---|
| .NET Core 3.1 | ApiVersioningSample, IronPdf |
| .NET Framework 4.6.1 | AspNetIdentity |
| .NET Framework 4.5.1 | DatabaseUnitTests |
| WPF | MvvmSample |
| ASP.NET Core | ApiVersioningSample |
| ASP.NET MVC + Identity | AspNetIdentity |
| Entity Framework 6 | DatabaseUnitTests, AspNetIdentity |
| MSTest | Tests.Logic.Core, Tests.Data.Core |
| Swashbuckle (Swagger) | ApiVersioningSample |
| IronPDF + Handlebars.NET | IronPdf |

---

## Build & Test Workflows

### Building
These are MSBuild-based projects. There is **no top-level solution** — each sample has its own `.sln` file.

```bash
# Build a specific sample (from its directory)
dotnet build ApiVersioningSample/ApiVersioningSample.csproj

# For .NET Framework solutions, use MSBuild or Visual Studio
msbuild AspNetIdentity/AspNetIdentity.sln
msbuild DatabaseUnitTests/DatabaseUnitTests.sln
msbuild MvvmSample/MvvmSample.sln
```

### Running Tests
```bash
# .NET Core / SDK-style projects
dotnet test <path-to-test-project.csproj>

# .NET Framework (MSTest via VSTest)
vstest.console.exe <path-to-test-assembly.dll>
```

**Important**: `DatabaseUnitTests` requires an accessible SQL Server instance. The build post-processes the config to set the connection string to `unittest-<machinename>`. Ensure the database exists before running tests.

### Running the API Sample
```bash
cd ApiVersioningSample
dotnet run
# Swagger UI available at https://localhost:5001/swagger
```

### No CI/CD
There are no GitHub Actions, Azure Pipelines, or other CI/CD pipelines configured. All build and test steps are manual.

---

## Coding Conventions

These conventions are observed throughout the codebase:

### Namespace Structure
```
codingfreaks.<SampleName>.<Layer>.<Project>
```
Examples:
- `codingfreaks.AspNetIdentity.Logic.Core`
- `codingfreaks.DatabaseUnitTests.Tests.Data.Core`

### C# Style
- **XML documentation** is used on public members and classes (especially in ApiVersioningSample)
- **`#region`** blocks are used to organize members within classes (e.g., `#region methods`, `#region properties`)
- **File-scoped `using` directives** are placed inside the namespace block (not at the top of the file) — this is the older .NET Framework convention used throughout
- **PascalCase** for all public types, methods, and properties
- **camelCase** for private fields and local variables
- **Async/await** used where appropriate (e.g., IronPdf `async Main`)
- **Layered dependency direction**: UI → Logic → Data (never reversed)

### Architecture Principles
- Each sample enforces strict layer separation through project references (not direct file references)
- Shared contracts (interfaces, enums, DTOs) live in `*.Shared` or `*.Logic.Shared` projects
- ViewModels in `Logic.Ui` are framework-agnostic business logic, not tied to WPF/MVC specifics

### Configuration
- ASP.NET Core projects use `appsettings.json` + `appsettings.Development.json`
- .NET Framework projects use `Web.config` / `App.config`
- Database connection strings are environment-specific and must not be hardcoded or committed with real credentials

---

## Git Workflow

- **Main branch**: `master`
- **Feature branches**: Use the convention `claude/<description>-<id>` for AI-assisted work
- **Remote**: Hosted on a local GitLab proxy instance
- **Commit style**: Descriptive present-tense messages (e.g., "Rebuild ASP.NET Core versioning to improved sample")
- **No force-push to master**

### Branch Naming for AI Assistants
When working on tasks, always develop on a branch matching:
```
claude/<short-description>-<session-id>
```
Push with:
```bash
git push -u origin <branch-name>
```

---

## Key Files Reference

| File | Purpose |
|---|---|
| `ApiVersioningSample/Startup.cs` | DI configuration, API versioning, Swagger setup |
| `ApiVersioningSample/ConfigureSwaggerOptions.cs` | Per-version Swagger document configuration |
| `ApiVersioningSample/Controllers/v1_0/ArticleController.cs` | v1.0 REST controller |
| `ApiVersioningSample/Controllers/v1_1/ArticleController.cs` | v1.1 REST controller |
| `AspNetIdentity/Logic/Logic.Core/` | Core business logic and repositories |
| `AspNetIdentity/Logic/Logic.Shared/` | Shared interfaces and enums |
| `AspNetIdentity/Services/Services.Api/` | Web API controllers |
| `DatabaseUnitTests/Tests/Tests.Data.Core/` | Database unit tests (requires SQL Server) |
| `IronPdf/Program.cs` | PDF generation entry point |
| `IronPdf/Templates/Invoice.html` | Handlebars HTML template for invoices |
| `MvvmSample/Logic/Logic.Ui/` | MVVM ViewModels and commands |

---

## What NOT to Do

- Do not add a top-level solution file — each sample is independent
- Do not merge or create dependencies between samples
- Do not commit real database connection strings or credentials
- Do not modify `Controllers/v2_0/` in ApiVersioningSample without understanding it is intentionally excluded from compilation
- Do not change target frameworks without verifying all package compatibility
- Do not assume `dotnet test` works for .NET Framework projects — use MSTest/VSTest directly
