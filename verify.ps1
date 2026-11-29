
$content = [System.IO.File]::ReadAllText('c:\Users\Axioo\Documents\chandra\index.html', [System.Text.Encoding]::UTF8)
Write-Host "Length: $($content.Length)"

# Count em dashes
$emDash = [char]0x2014
$emCount = 0
foreach ($c in $content.ToCharArray()) { if ($c -eq $emDash) { $emCount++ } }
Write-Host "Em dashes count: $emCount"

# Count euro signs (indicator of remaining mojibake)
$euroCount = 0
foreach ($c in $content.ToCharArray()) { if ([int]$c -eq 0x20AC) { $euroCount++ } }
Write-Host "Euro signs (remaining mojibake?): $euroCount"

# Check title
$titleStart = $content.IndexOf("<title>")
if ($titleStart -ge 0) {
    Write-Host "Title: $($content.Substring($titleStart, 100))"
}

# Check og:title
$ogStart = $content.IndexOf("og:title")
if ($ogStart -ge 0) {
    Write-Host "OG Title: $($content.Substring($ogStart, 120))"
}

# Check theme-color
$tcStart = $content.IndexOf("theme-color")
if ($tcStart -ge 0) {
    Write-Host "Theme-color: $($content.Substring($tcStart, 60))"
}

# Check if CSS was injected
$forceBlack = $content.IndexOf("FORCE BLACK TEXT")
Write-Host "CSS injected: $($forceBlack -ge 0) at pos $forceBlack"
