
$inputPath = "c:\Users\Axioo\Documents\chandra\index.html"
$content = [System.IO.File]::ReadAllText($inputPath, [System.Text.Encoding]::UTF8)
$originalLength = $content.Length

# Fix mojibake - Windows-1252 misread as UTF-8
# â€" = em dash —
$content = $content.Replace([System.Text.Encoding]::UTF8.GetString([byte[]] (0xc3,0xa2,0xe2,0x82,0xac,0x9d)), [char]0x2014)
# â€˜ = left single quote '
$content = $content.Replace([System.Text.Encoding]::UTF8.GetString([byte[]] (0xc3,0xa2,0xe2,0x82,0xac,0x98)), [char]0x2018)
# â€™ = right single quote '
$content = $content.Replace([System.Text.Encoding]::UTF8.GetString([byte[]] (0xc3,0xa2,0xe2,0x82,0xac,0x99)), [char]0x2019)
# â€œ = left double quote "
$content = $content.Replace([System.Text.Encoding]::UTF8.GetString([byte[]] (0xc3,0xa2,0xe2,0x82,0xac,0x9c)), [char]0x201c)
# â€ = right double quote " (without trailing byte)
$content = $content.Replace([System.Text.Encoding]::UTF8.GetString([byte[]] (0xc3,0xa2,0xe2,0x82,0xac)), [char]0x201d)

# Fix theme-color
$content = $content -replace 'name="theme-color" content="[^"]*"', 'name="theme-color" content="#fff8f0"'

# Remove lines that only contain box-drawing unicode garbage (â• patterns)
$lines = $content -split "`n"
$lines = $lines | Where-Object { $_ -notmatch '^[\s\u00e2\u0095]+[\s]*$' }
$content = $lines -join "`n"

# CSS to inject
$cssOverride = @'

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

/* Khusus yang perlu warna berbeda */
.sec-lbl { color: #2e7d32 !important; }
.gr-basmallah { color: #a85f00 !important; }
.cvr-event, .cvr-to { color: #a85f00 !important; }
.cp-role, .ev-type, .ev-row-lbl { color: #2e7d32 !important; }
.hist-tag, .w-st { color: #2e7d32 !important; }
.w-nm { color: #2e7d32 !important; }
.cd-lbl { color: #555555 !important; }

/* Font lebih besar buat lansia */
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
'@

# Inject CSS before </style>
if ($content -match '</style>') {
    $content = $content -replace '</style>', ($cssOverride + "`n</style>")
    Write-Host "CSS injected successfully"
} else {
    Write-Host "WARNING: </style> tag not found"
}

$fixedLength = $content.Length
Write-Host "Original length: $originalLength"
Write-Host "Fixed length: $fixedLength"
Write-Host "Difference: $($originalLength - $fixedLength)"

[System.IO.File]::WriteAllText($inputPath, $content, [System.Text.Encoding]::UTF8)
Write-Host "File written successfully"
