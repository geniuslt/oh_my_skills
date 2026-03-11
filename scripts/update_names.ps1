$files = Get-ChildItem -Path "skills", "community", "templates" -Filter "SKILL*.md" -Recurse
foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    if ($content -match 'name: "oms:([a-zA-Z0-9-]+)"') {
        $content = $content -replace 'name: "oms:([a-zA-Z0-9-]+)"', 'name: oms-$1'
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8
        Write-Host "Updated $($file.FullName)"
    }
}
Write-Host "Done"
