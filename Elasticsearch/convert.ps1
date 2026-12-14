# Convert courses.json into Elasticsearch Bulk API NDJSON format
param(
    [string]$InputPath = "$PSScriptRoot\courses.json",
    [string]$OutputPath = "$PSScriptRoot\courses_bulk.ndjson"
)

$courses = Get-Content -Path $InputPath -Raw -Encoding UTF8 | ConvertFrom-Json

$lines = New-Object System.Collections.Generic.List[string]
foreach ($c in $courses) {
    $action = @{ index = @{ _id = [string]$c.Id } } | ConvertTo-Json -Compress
    $doc = [ordered]@{
        Id           = [int]$c.Id
        Title        = $c.Title
        Description  = $c.Description
        Price        = [double]$c.Price
        DepartmentId = [int]$c.DepartmentId
        IsActive     = [bool]$c.IsActive
    } | ConvertTo-Json -Compress

    $lines.Add($action)
    $lines.Add($doc)
}

# Write UTF-8 without BOM + trailing newline (required by _bulk API)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($OutputPath, ($lines -join "`n") + "`n", $utf8NoBom)

Write-Output "Converted $($courses.Count) courses to $OutputPath"
