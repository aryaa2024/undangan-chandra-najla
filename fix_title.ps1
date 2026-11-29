
# Read the current file (which has some fixes already but title has "" instead of —)
$inputPath = "c:\Users\Axioo\Documents\chandra\index.html"
$content = [System.IO.File]::ReadAllText($inputPath, [System.Text.Encoding]::UTF8)
$originalLength = $content.Length

$em  = [char]0x2014  # — em dash
$rdq = [char]0x201D  # " right double quote

# The title currently has "" (two rdq) where it should have — (em dash)
# Fix: replace "" with — in title/og:title context
# More specifically, "Resepsi Ngunduh Mantu "" Chandra" -> "Resepsi Ngunduh Mantu — Chandra"
$badSeq = "" + $rdq + $rdq  # two consecutive right double quotes

# Count occurrences in title context
$titleFixed = 0
$oldTitle = "Resepsi Ngunduh Mantu $rdq$rdq Chandra"
$newTitle = "Resepsi Ngunduh Mantu $em Chandra"
if ($content.Contains($oldTitle)) {
    $content = $content.Replace($oldTitle, $newTitle)
    $titleFixed = 1
    Write-Host "Fixed title: $titleFixed occurrence(s)"
} else {
    Write-Host "Title pattern not found directly, checking..."
    # Try to find what's in the title area
    $tidx = $content.IndexOf("<title>")
    if ($tidx -ge 0) {
        Write-Host "Title section: $($content.Substring($tidx, 100))"
    }
}

$fixedLength = $content.Length
Write-Host "Original: $originalLength, Fixed: $fixedLength"
[System.IO.File]::WriteAllText($inputPath, $content, [System.Text.Encoding]::UTF8)
Write-Host "Written"
