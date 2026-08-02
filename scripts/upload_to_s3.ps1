param(
    [Parameter(Mandatory = $true)]
    [string]$BucketName,

    [string]$Region = "us-east-1",
    [string]$Prefix = "uci237/raw"
)

$ErrorActionPreference = "Stop"

Write-Host "Checking AWS CLI identity..."
aws sts get-caller-identity | Out-Host

Write-Host "Checking bucket s3://$BucketName ..."
aws s3api head-bucket --bucket $BucketName 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Bucket was not found. Creating it in $Region ..."
    if ($Region -eq "us-east-1") {
        aws s3api create-bucket --bucket $BucketName --region $Region | Out-Host
    }
    else {
        aws s3api create-bucket --bucket $BucketName --region $Region `
            --create-bucket-configuration LocationConstraint=$Region | Out-Host
    }
}

Write-Host "Uploading sample CSV files..."
aws s3 cp "sample_data/customers.csv" "s3://$BucketName/$Prefix/customers/customers.csv"
aws s3 cp "sample_data/products.csv" "s3://$BucketName/$Prefix/products/products.csv"
aws s3 cp "sample_data/orders.csv" "s3://$BucketName/$Prefix/orders/orders.csv"

Write-Host "Uploaded objects:"
aws s3 ls "s3://$BucketName/$Prefix/" --recursive | Out-Host
