#Requires -Version 7.3

<#
=================================
rel.ps1 (ALL SE LEAN REPOS)
=================================
Updated: 2026-12-23

WHAT: Run the repository Lean release-validation sequence.
WHEN: Before tagging a release, and after changing any Lean file, lakefile.toml,
      lean-toolchain, CITATION.cff, SE_MANIFEST.toml, or Markdown.
WHY: Confirms the Lean source builds with warnings as failures, its tests run,
     its linter passes, no unapproved axiom is introduced, and the repository
     files validate.
HOW: Run from the repository root in PowerShell 7.3 or later:

     .\rel.ps1

TOOLS: elan, lake, git, uvx (cffconvert, se-manifest-schema,
       se-theory-reference-kit), npx (markdownlint-cli2).
SKILLS: Lean 4, Lake, release validation, PowerShell.
REQ: Repository MUST contain a lint/ folder with its own Lean lint package.
REQ: Keep this file identical in every SE Lean repository.
OBS: It does not build or publish a local Python package. Python checks are
     in sit.ps1.
OBS: Pre-checks: .github/workflows/ci-lean.yml.
OBS: Repositories that depend on other SE theory packages share the SE module
     root, so leanchecker and axiom-audit cannot resolve the modules (step C).
     The source scan runs instead, as in ci-lean.yml.
OBS: Repositories without reference/theory-reference.toml are not theories.
     The theory-reference steps (E and F) are skipped there.
OBS: #Requires 7.3 because $PSNativeCommandUseErrorActionPreference needs it.

As Needed:

Windows PowerShell ERROR: Execution Policy / Not Digitally Signed
When running a PowerShell script (.ps1) on Windows, you may see:

File cannot be loaded because it is not digitally signed.
You cannot run this script on the current system.

If you have reviewed the script and trust its source,
you can temporarily allow it to run in the current PowerShell session.

Run:

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

Then:

.\rel.ps1
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true

# Axiom audit repository configuration
# To update the tool later:
# 1. Change the tag below; C2 re-clones when the checked-out tag differs.
# 2. Update ci-lean.yml as needed.
$AxiomAuditURL = "https://github.com/leanprover-community/axiom-audit.git"
$AxiomAuditBranch = "v0.1.2"

function Invoke-Step {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Section,

        [Parameter(Mandatory = $true)]
        [string]$Command,

        [Parameter(Mandatory = $true)]
        [scriptblock]$Script
    )

    Write-Host ""
    Write-Host "============================================================"
    Write-Host $Section
    Write-Host "============================================================"
    Write-Host $Command

   & $Script
}

# ============================================================
# === A) Update environment ===
# ============================================================

Invoke-Step "A0) Update elan" "elan self update" {
    elan self update
    elan --version
}

Invoke-Step "A1) Update Lean dependencies" "lake update" {
    lake update
}

Invoke-Step "A2) Lean and lake versions" "lean --version; lake --version" {
    lean --version
    lake --version
}

Invoke-Step "A3) Clean Lean build output" "lake clean" {
    # WHY: Remove stale .olean files from renamed or deleted modules and from
    #      older toolchains. Otherwise leanchecker (C1) can fail on an orphaned
    #      file with "incompatible header".
    lake clean
}

# ============================================================
# === B) Lean build and tests ===
# ============================================================

Invoke-Step "B1) Build Lean library" "lake build --wfail" {
    lake build --wfail
}

Invoke-Step "B2) Run Lean tests" "lake test" {
    lake test
}

Invoke-Step "B3) Run Lean linter" "cd lint; lake update; lake lint" {
    Push-Location (Join-Path $PSScriptRoot "lint")
    try {
        lake update
        lake lint
    }
    finally {
        Pop-Location
    }
}

# ============================================================
# === C) Check lean and SE project files ===
# ============================================================

$packagesDir = Join-Path $PSScriptRoot ".lake\packages"
$hasSeDependencies = $false

if (Test-Path -LiteralPath $packagesDir) {
    $seDependencies = @(Get-ChildItem -LiteralPath $packagesDir -Directory -Filter "se-theory-*")
    $hasSeDependencies = $seDependencies.Count -gt 0
}

Invoke-Step "C1) Run Lean env checker" "lake env leanchecker SE SETest" {
    if ($hasSeDependencies) {
        Write-Host "SKIPPED: this repo depends on other SE theory packages that share the SE module root; leanchecker cannot resolve their modules."
        return
    }

    lake env leanchecker SE SETest
}

Invoke-Step `
    "C2) Audit axioms" `
    "axiom-audit --allow propext,Classical.choice,Quot.sound" {
    # WHY: Audit compiled declarations against the permitted axioms.
    #      Keep the allowlist consistent with ci-lean.yml C3.
    if ($hasSeDependencies) {
        Write-Host "This repo depends on other SE theory packages that share the SE module root; axiom-audit cannot resolve their modules."
        Write-Host "Falling back to a source scan for axiom declarations and native_decide."

        $scanRoots = @(
            @(
                (Join-Path $PSScriptRoot "SE")
                (Join-Path $PSScriptRoot "SETest")
            ) | Where-Object { Test-Path -LiteralPath $_ }
        )

        if ($scanRoots.Count -eq 0) {
            Write-Host "No SE or SETest folder found to scan."
            return
        }

        $hits = @(
            Get-ChildItem -LiteralPath $scanRoots -Filter "*.lean" -File -Recurse |
                Select-String -CaseSensitive -Pattern '^\s*(?:(?:public|private|protected|noncomputable)\s+)*axiom\b|native_decide'
        )

        if ($hits.Count -gt 0) {
            foreach ($hit in $hits) {
                Write-Host "$($hit.Path):$($hit.LineNumber): $($hit.Line.Trim())"
            }
            throw "Found axiom declarations or native_decide in source."
        }

        Write-Host "No axiom declarations or native_decide found in SE and SETest source."
        return
    }

    $auditDir = Join-Path $PSScriptRoot ".lake\axiom-audit"

    # WHY: Re-clone when the checked-out tag is not the pinned tag, so changing
    #      $AxiomAuditBranch cannot leave a stale audit tool in place.
    if (Test-Path -LiteralPath $auditDir) {
        $currentTags = @(git -C $auditDir tag --points-at HEAD)
        if ($currentTags -notcontains $AxiomAuditBranch) {
            Remove-Item -LiteralPath $auditDir -Recurse -Force
        }
    }

    if (-not (Test-Path -LiteralPath $auditDir)) {
        git -c advice.detachedHead=false clone --depth 1 --branch $AxiomAuditBranch $AxiomAuditURL $auditDir
    }

    Copy-Item `
        -LiteralPath (Join-Path $PSScriptRoot "lean-toolchain") `
        -Destination (Join-Path $auditDir "lean-toolchain") `
        -Force

    Push-Location $auditDir
    try {
        lake build
    }
    finally {
        Pop-Location
    }

    $auditExecutable = if ($IsWindows) {
        "axiom-audit.exe"
    }
    else {
        "axiom-audit"
    }

    $auditPath = Join-Path $auditDir ".lake/build/bin/$auditExecutable"

    lake env $auditPath --allow propext,Classical.choice,Quot.sound
}

# ============================================================
# === D) DO SE PROJECT CHECKS ===
# ============================================================

Invoke-Step "D1) Validate CITATION.cff" "uvx cffconvert --validate" {
    uvx cffconvert --validate
}

Invoke-Step "D2) Validate SE manifest" "uvx se-manifest-schema validate-manifest --strict" {
    uvx se-manifest-schema validate-manifest --strict
}

Invoke-Step "D3) Check Markdown with markdownlint" "npx markdownlint-cli2" {
    npx markdownlint-cli2
}

# WHY: Only theory repositories declare a theory reference.
$theoryReference = Join-Path $PSScriptRoot "reference/theory-reference.toml"

if (Test-Path -LiteralPath $theoryReference -PathType Leaf) {
    # ============================================================
    # === E) Theory-reference inspection ===
    # ============================================================

    Invoke-Step `
        "E1) Inspect resolved theory-reference declarations" `
        "uvx se-theory-reference-kit@latest inspect" {
        uvx se-theory-reference-kit@latest inspect
    }

    # ============================================================
    # === F) Final theory-reference generation and validation ===
    # ============================================================

    Invoke-Step `
        "F1) Regenerate reference JSON artifacts" `
        "uvx se-theory-reference-kit@latest export" {
        uvx se-theory-reference-kit@latest export
    }

    Invoke-Step `
        "F2) Rebuild generated reference catalog" `
        "uvx se-theory-reference-kit@latest catalog" {
        uvx se-theory-reference-kit@latest catalog
    }

    Invoke-Step `
        "F3) Confirm generated JSON artifacts are current" `
        "uvx se-theory-reference-kit@latest export --check" {
        uvx se-theory-reference-kit@latest export --check
    }

    Invoke-Step `
        "F4) Confirm generated reference catalog is current" `
        "uvx se-theory-reference-kit@latest catalog --check" {
        uvx se-theory-reference-kit@latest catalog --check
    }

    Invoke-Step `
        "F5) Validate reference artifacts" `
        "uvx se-theory-reference-kit@latest validate" {
        uvx se-theory-reference-kit@latest validate
    }

    Invoke-Step `
        "F6) Run strict reference validation" `
        "uvx se-theory-reference-kit@latest validate --strict" {
        uvx se-theory-reference-kit@latest validate --strict
    }

    Invoke-Step `
        "F7) Inspect final resolved declarations" `
        "uvx se-theory-reference-kit@latest inspect" {
        uvx se-theory-reference-kit@latest inspect
    }

    Invoke-Step "F8) Stage final generated artifacts" "git add -A" {
        git add -A
    }
}
else {
    Write-Host ""
    Write-Host "SKIPPED: E and F theory-reference steps; this repo has no reference/theory-reference.toml."
}

# ============================================================
# === R) Repository status ===
# ============================================================

Invoke-Step "R1) Show repository status" "git status --short" {
    git status --short
}

Write-Host ""
Write-Host "============================================================"
Write-Host "Repository validation completed successfully."
Write-Host "============================================================"
