# 递归遍历，只处理你在 gitattributes 里标记的文本后缀
$exts = @(".m", ".mlx", ".py", ".md", ".txt", ".json", ".yaml", ".yml", ".sh")

Get-ChildItem -Recurse -File | Where-Object {
    $exts -contains $_.Extension.ToLower()
} | ForEach-Object {
    $content = Get-Content -Raw -Path $_.FullName
    # 统一替换所有 \r\n、\r 为 \n
    $content = $content -replace "`r`n", "`n" -replace "`r", "`n"
    Set-Content -Path $_.FullName -Value $content -NoNewline
    Write-Host "Converted: $($_.FullName)"
}
