# Minimal static HTTP server for DevelopMe frontend
param([int]$Port = 5500)

$root = Split-Path -Parent (Resolve-Path $PSCommandPath)
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "DevelopMe dev server → http://localhost:$Port/"

$mimeMap = @{
  '.html' = 'text/html; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.js'   = 'application/javascript; charset=utf-8'
  '.json' = 'application/json'
  '.svg'  = 'image/svg+xml'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.ico'  = 'image/x-icon'
  '.woff2'= 'font/woff2'
  '.woff' = 'font/woff'
}

while ($listener.IsListening) {
  try {
    $ctx  = $listener.GetContext()
    $req  = $ctx.Request
    $res  = $ctx.Response

    $rel  = $req.Url.LocalPath.TrimStart('/')
    if ($rel -eq '') { $rel = 'index.html' }
    $file = Join-Path $root $rel

    if (Test-Path $file -PathType Leaf) {
      $ext     = [IO.Path]::GetExtension($file).ToLower()
      $mime    = if ($mimeMap[$ext]) { $mimeMap[$ext] } else { 'application/octet-stream' }
      $bytes   = [IO.File]::ReadAllBytes($file)
      $res.ContentType     = $mime
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      # SPA fallback → index.html
      $index = Join-Path $root 'index.html'
      $bytes = [IO.File]::ReadAllBytes($index)
      $res.ContentType     = 'text/html; charset=utf-8'
      $res.StatusCode      = 200
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    }
    $res.Close()
  } catch { }
}
