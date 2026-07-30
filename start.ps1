$defaultPort = 8000
$listener = $null
$port = $null

$mimeTypes = @{
    '.html' = 'text/html; charset=utf-8'
    '.css' = 'text/css; charset=utf-8'
    '.js' = 'application/javascript; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.png' = 'image/png'
    '.jpg' = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.svg' = 'image/svg+xml'
}

for ($candidate = $defaultPort; $candidate -lt ($defaultPort + 10); $candidate++) {
    $prefix = "http://127.0.0.1:$candidate/"
    $listener = [System.Net.HttpListener]::new()
    try {
        $listener.Prefixes.Add($prefix)
        $listener.Start()
        $port = $candidate
        break
    }
    catch [System.Net.HttpListenerException] {
        $listener.Dispose()
        $listener = $null
    }
}

if (-not $listener -or -not $listener.IsListening) {
    Write-Host 'Unable to start the local preview server because the default ports are busy.'
    exit 1
}

$prefix = "http://127.0.0.1:$port/"
Write-Host "Server running at $prefix"

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $requestedPath = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath)

    if ([string]::IsNullOrWhiteSpace($requestedPath) -or $requestedPath -eq '/') {
        $requestedPath = '/index.html'
    }

    $relativePath = $requestedPath.TrimStart('/')
    $fullPath = Join-Path $PWD $relativePath

    if (([System.IO.Path]::GetExtension($fullPath) -eq '') -and (Test-Path -LiteralPath $fullPath -PathType Container)) {
        $fullPath = Join-Path $fullPath 'index.html'
    }

    if (([System.IO.Path]::GetExtension($fullPath) -eq '') -and (-not (Test-Path -LiteralPath $fullPath -PathType Leaf))) {
        $fullPath = Join-Path $PWD 'index.html'
    }

    if (Test-Path -LiteralPath $fullPath -PathType Leaf) {
        $extension = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
        $contentType = if ($mimeTypes.ContainsKey($extension)) { $mimeTypes[$extension] } else { 'application/octet-stream' }
        $buffer = [System.IO.File]::ReadAllBytes($fullPath)
        $context.Response.ContentType = $contentType
        $context.Response.ContentLength64 = $buffer.Length
        $context.Response.OutputStream.Write($buffer, 0, $buffer.Length)
        $context.Response.OutputStream.Flush()
        $context.Response.OutputStream.Close()
    }
    else {
        $message = [System.Text.Encoding]::UTF8.GetBytes('404 Not Found')
        $context.Response.StatusCode = 404
        $context.Response.ContentType = 'text/plain; charset=utf-8'
        $context.Response.ContentLength64 = $message.Length
        $context.Response.OutputStream.Write($message, 0, $message.Length)
        $context.Response.OutputStream.Flush()
        $context.Response.OutputStream.Close()
    }
}
