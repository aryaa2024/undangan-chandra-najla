
# Read file
$inputPath = "c:\Users\Axioo\Documents\chandra\index.html"
$bytes = [System.IO.File]::ReadAllBytes($inputPath)
$content = [System.Text.Encoding]::UTF8.GetString($bytes)
$originalLength = $content.Length

# Build replacement strings using char codes to avoid encoding issues in script file
# â€" = U+00E2 U+20AC U+009D → em dash U+2014
$bad_emdash    = [System.Text.Encoding]::UTF8.GetString([byte[]]@(0xE2, 0x80, 0x94))  # actual em dash bytes in UTF-8... 
# Actually let's just use the Unicode escape approach via char arrays

# mojibake pattern: the bytes 0xC3 0xA2 0xE2 0x82 0xAC 0x9D appear as â€" in wrongly-decoded text
# When the file is read as UTF-8, those mojibake chars appear as:
# â = U+00E2, € = U+20AC, \x9d (control) — but this varies.
# Let's check what's actually in the file by looking for literal patterns

# Use PowerShell string with explicit Unicode escapes
$em     = [char]0x2014  # — em dash
$lsq    = [char]0x2018  # ' left single quote
$rsq    = [char]0x2019  # ' right single quote  
$ldq    = [char]0x201C  # " left double quote
$rdq    = [char]0x201D  # " right double quote

# The mojibake sequences that appear after reading the Windows-1252-double-encoded file as UTF-8:
# "â€"" in the file is 3 chars: U+00E2, U+20AC, U+009D
$bad1 = "" + [char]0x00E2 + [char]0x20AC + [char]0x009D   # â€" → em dash
$bad2 = "" + [char]0x00E2 + [char]0x20AC + [char]0x0098   # â€˜ → '
$bad3 = "" + [char]0x00E2 + [char]0x20AC + [char]0x2122   # â€™ → '  (™ = U+2122)
$bad4 = "" + [char]0x00E2 + [char]0x20AC + [char]0x0153   # â€œ → "  (œ = U+0153)
$bad5 = "" + [char]0x00E2 + [char]0x20AC + [char]0x009C   # â€œ variant → "
$bad6 = "" + [char]0x00E2 + [char]0x20AC                  # â€ → " (must be LAST)

$c1 = $content.Split($bad1).Count - 1
$c2 = $content.Split($bad2).Count - 1
$c3 = $content.Split($bad3).Count - 1
$c4 = $content.Split($bad4).Count - 1
$c5 = $content.Split($bad5).Count - 1
$c6 = $content.Split($bad6).Count - 1

Write-Host "Found mojibake: em-dash=$c1, lsq=$c2, rsq=$c3, ldq=$c4, ldq2=$c5, rdq=$c6"

$content = $content.Replace($bad1, $em)
$content = $content.Replace($bad2, $lsq)
$content = $content.Replace($bad3, $rsq)
$content = $content.Replace($bad4, $ldq)
$content = $content.Replace($bad5, $ldq)
$content = $content.Replace($bad6, $rdq)

Write-Host "Mojibake replacements done"

# Fix theme-color
$content = $content -replace 'name="theme-color" content="[^"]*"', 'name="theme-color" content="#fff8f0"'

# Remove garbage lines (lines consisting only of broken unicode box chars)
$lines = $content -split "`n"
$before = $lines.Count
$lines = $lines | Where-Object {
    $stripped = $_.Trim()
    if ($stripped.Length -eq 0) { return $true }
    # Check if line is only garbage: chars in range U+00E2, U+0095 area etc.
    $allGarbage = $true
    foreach ($c in $stripped.ToCharArray()) {
        $code = [int]$c
        if ($code -notin @(0x00E2, 0x0095, 0x0096, 0x0097, 0x0098, 0x0099, 0x009A, 0x009B, 0x009C, 0x009D, 0x009E, 0x009F, 0x00A0, 0x00A1, 0x00A2, 0x00A3, 0x00A4, 0x00A5, 0x00A6, 0x00A7, 0x00A8)) {
            $allGarbage = $false
            break
        }
    }
    return -not $allGarbage
}
$after = $lines.Count
Write-Host "Removed $($before - $after) garbage lines"
$content = $lines -join "`n"

# CSS override
$css = @"

/* FORCE BLACK TEXT - SEMUA TEKS HITAM JELAS */
body, p, div, span, h1, h2, h3, h4, h5, h6,
.sec-ttl, .sec-lbl, .gr-basmallah, .gr-salam, .gr-txt,
.cp-name, .cp-full, .cp-par, .cp-role,
.hist-ttl, .hist-detail, .ev-name, .ev-type, .ev-row-val, .ev-row-lbl,
.cd-num, .cd-lbl, .cd-label,
.cl-names, .cl-msg, .cl-family, .cl-tag,
.cvr-name, .cvr-guest, .cvr-to, .cvr-date, .cvr-event,
.w-nm, .w-mg, .q-txt, .q-src,
.kado-title, .kado-sub, .kado-norek, .kado-atasnama, .kado-note,
.btn-copy, .btn-maps, .btn-send, .btn-open,
.w-item, .wish-wrap {
  color: #111111 !important;
}
.sec-lbl { color: #2e7d32 !important; }
.gr-basmallah { color: #a85f00 !important; }
.cvr-event, .cvr-to { color: #a85f00 !important; }
.cp-role, .ev-type, .ev-row-lbl { color: #2e7d32 !important; }
.hist-tag, .w-st { color: #2e7d32 !important; }
.w-nm { color: #2e7d32 !important; }
.cd-lbl { color: #555555 !important; }
body { font-size: 16px !important; line-height: 1.9 !important; }
.sec-ttl { font-size: clamp(1.8rem, 5vw, 2.8rem) !important; }
.cp-name { font-size: clamp(2.2rem, 6vw, 3rem) !important; }
.cp-par { font-size: clamp(0.9rem, 2.5vw, 1rem) !important; }
.hist-ttl { font-size: clamp(1.3rem, 3.5vw, 1.7rem) !important; }
.hist-detail { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.ev-row-val { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; color: #111111 !important; }
.ev-row-lbl { font-size: clamp(0.75rem, 2vw, 0.85rem) !important; }
.ev-name { font-size: clamp(1.6rem, 4.5vw, 2.2rem) !important; }
.cd-num { font-size: clamp(2.2rem, 7vw, 3.5rem) !important; }
.gr-txt { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.gr-salam { font-size: clamp(1.1rem, 3vw, 1.4rem) !important; }
.cl-msg { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.cl-family { font-size: clamp(1rem, 2.5vw, 1.1rem) !important; }
.cl-names { font-size: clamp(3rem, 9vw, 5.5rem) !important; }
.cvr-name { font-size: clamp(3rem, 10vw, 5.5rem) !important; }
.cvr-guest { font-size: clamp(1.1rem, 3vw, 1.4rem) !important; }
.cvr-date { font-size: clamp(0.8rem, 2.2vw, 1rem) !important; }
.btn-open { font-size: clamp(0.8rem, 2.2vw, 1rem) !important; letter-spacing: 0.2em !important; }
.kado-title { font-size: clamp(1.6rem, 4vw, 2.2rem) !important; }
.kado-norek { font-size: clamp(1.5rem, 4vw, 2rem) !important; }
.kado-atasnama { font-size: clamp(1rem, 2.5vw, 1.2rem) !important; }
.w-mg { font-size: clamp(1rem, 2.5vw, 1.1rem) !important; }
.w-nm { font-size: clamp(0.95rem, 2.5vw, 1.1rem) !important; }
"@

# Find last </style> and inject before it
$styleTag = "</style>"
$idx = $content.LastIndexOf($styleTag)
if ($idx -ge 0) {
    $content = $content.Substring(0, $idx) + $css + "`n" + $styleTag + $content.Substring($idx + $styleTag.Length)
    Write-Host "CSS injected successfully"
} else {
    Write-Host "WARNING: </style> not found!"
}

$fixedLength = $content.Length
Write-Host "Original length: $originalLength"
Write-Host "Fixed length: $fixedLength"
Write-Host "Net change: $($fixedLength - $originalLength)"

[System.IO.File]::WriteAllText($inputPath, $content, [System.Text.Encoding]::UTF8)
Write-Host "File written successfully"
