$ErrorActionPreference = "Stop"

if (-not (Test-Path ".venv")) {
    python -m venv .venv
}

& .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt

$dbtHome = Join-Path $HOME ".dbt"
New-Item -ItemType Directory -Path $dbtHome -Force | Out-Null
Copy-Item "profiles.yml.example" (Join-Path $dbtHome "profiles.yml") -Force

Write-Host "1/7 Checking connection..."
dbt debug

Write-Host "2/7 Building staging models..."
dbt run --select tag:staging

Write-Host "3/7 Running SCD2 snapshot..."
dbt snapshot

Write-Host "4/7 Building dimensions and incremental fact..."
dbt run --select tag:dimension tag:fact

Write-Host "5/7 Executing data-quality tests..."
dbt test

Write-Host "6/7 Generating documentation and lineage artifacts..."
dbt docs generate

Write-Host "7/7 Listing created resources..."
dbt ls --resource-type model snapshot test exposure

Write-Host "Completed. Run 'dbt docs serve' to open lineage locally."
