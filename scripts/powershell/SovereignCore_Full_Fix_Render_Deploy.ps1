# PowerShell 5.1 pure-ASCII script for SovereignCore fix, render, backup & git/drive sync
param(
    [int]$EmailCap = 10,
    [int]$RepeatHours = 6,
    [switch]$SkipB2B,
    [switch]$SkipTask
)
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = 'C:\Users\toome\Desktop\SovereignCore'
$ModDir = Join-Path $Root 'Modules'
$RepDir = Join-Path $Root 'reports'
New-Item -ItemType Directory -Path $Root, $ModDir, $RepDir -Force | Out-Null
Set-Location $Root

$env:OPENBLAS_NUM_THREADS = '1'
$env:OMP_NUM_THREADS = '1'
$env:RCLONE_BIND = '0.0.0.0'

$b64 = "aW1wb3J0IGRhdGV0aW1lIGFzIGR0CmltcG9ydCBnbG9iCmltcG9ydCBoYXNobGliCmltcG9ydCBqc29uCmltcG9ydCBvcwpp" +
    "bXBvcnQgcmUKaW1wb3J0IHNodXRpbAppbXBvcnQgc3FsaXRlMwppbXBvcnQgc3VicHJvY2VzcwppbXBvcnQgc3lzCmltcG9y" +
    "dCB1cmxsaWIucmVxdWVzdAoKdHJ5OgogICAgZnJvbSBQSUwgaW1wb3J0IEltYWdlLCBJbWFnZURyYXcsIEltYWdlRW5oYW5j" +
    "ZSwgSW1hZ2VGaWx0ZXIsIEltYWdlRm9udAogICAgSEFTX1BJTCA9IFRydWUKZXhjZXB0IEV4Y2VwdGlvbjoKICAgIEhBU19Q" +
    "SUwgPSBGYWxzZQoKCmRlZiBub3dfbG9jYWwoKToKICAgIHJldHVybiBkdC5kYXRldGltZS5ub3coKS5zdHJmdGltZSgiJVkt" +
    "JW0tJWQgJUg6JU06JVMiKQoKCmRlZiBub3dfdXRjKCk6CiAgICByZXR1cm4gZHQuZGF0ZXRpbWUubm93KGR0LnRpbWV6b25l" +
    "LnV0Yykuc3RyZnRpbWUoIiVZLSVtLSVkVCVIOiVNOiVTWiIpCgoKZGVmIHBpY2tfZm9udChzaXplKToKICAgIGlmIG5vdCBI" +
    "QVNfUElMOgogICAgICAgIHJldHVybiBOb25lCiAgICBmb3IgcGF0aCBpbiAoCiAgICAgICAgciJDOlxXaW5kb3dzXEZvbnRz" +
    "XHNlZ29ldWliLnR0ZiIsCiAgICAgICAgciJDOlxXaW5kb3dzXEZvbnRzXGFyaWFsYmQudHRmIiwKICAgICAgICByIkM6XFdp" +
    "bmRvd3NcRm9udHNcY2FsaWJyaWwudHRmIiwKICAgICk6CiAgICAgICAgaWYgb3MucGF0aC5leGlzdHMocGF0aCk6CiAgICAg" +
    "ICAgICAgIHRyeToKICAgICAgICAgICAgICAgIHJldHVybiBJbWFnZUZvbnQudHJ1ZXR5cGUocGF0aCwgc2l6ZSkKICAgICAg" +
    "ICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgICAgIHBhc3MKICAgIHJldHVybiBJbWFnZUZvbnQubG9hZF9k" +
    "ZWZhdWx0KCkKCgpkZWYgZml4X3Byb25vZGVfcHJvcG9zYWxfZ2VuKHJvb3RfZGlyLCBsb2dzKToKICAgIHRhcmdldCA9IG9z" +
    "LnBhdGguam9pbihyb290X2RpciwgIk1vZHVsZXMiLCAicHJvbm9kZV9wcm9wb3NhbF9nZW4ucHkiKQogICAgaWYgbm90IG9z" +
    "LnBhdGguZXhpc3RzKHRhcmdldCk6CiAgICAgICAgbG9ncy5hcHBlbmQoIltQUk9QT1NBTF9HRU5dIE1vZHVsZXMvcHJvbm9k" +
    "ZV9wcm9wb3NhbF9nZW4ucHkgbm90IGZvdW5kOyBza2lwcGVkLiIpCiAgICAgICAgcmV0dXJuCgogICAgcmF3ID0gb3Blbih0" +
    "YXJnZXQsICJyIiwgZW5jb2Rpbmc9InV0Zi04LXNpZyIsIGVycm9ycz0iaWdub3JlIikucmVhZCgpCiAgICAjIFN0cmlwIHN0" +
    "cmF5IGZwZGYuZW51bXMgaW1wb3J0IGxpbmVzIHRoYXQgY2F1c2VkIGluZGVudGF0aW9uL1N5bnRheEVycm9yIGJsb2Nrcwog" +
    "ICAgbGluZXMgPSByYXcuc3BsaXRsaW5lcygpCiAgICBjbGVhbl9saW5lcyA9IFtdCiAgICBmb3IgbG4gaW4gbGluZXM6CiAg" +
    "ICAgICAgaWYgImZyb20gZnBkZi5lbnVtcyBpbXBvcnQgWFBvcywgWVBvcyIgaW4gbG46CiAgICAgICAgICAgIGNvbnRpbnVl" +
    "CiAgICAgICAgY2xlYW5fbGluZXMuYXBwZW5kKGxuLnJlcGxhY2UoImxuPVRydWUiLCAibmV3X3g9MTAsIG5ld195PTEwIikp" +
    "CiAgICBjbGVhbmVkID0gIlxuIi5qb2luKGNsZWFuX2xpbmVzKSArICJcbiIKCiAgICB0cnk6CiAgICAgICAgY29tcGlsZShj" +
    "bGVhbmVkLCB0YXJnZXQsICJleGVjIikKICAgICAgICBvcGVuKHRhcmdldCwgInciLCBlbmNvZGluZz0idXRmLTgiLCBuZXds" +
    "aW5lPSJcbiIpLndyaXRlKGNsZWFuZWQpCiAgICAgICAgbG9ncy5hcHBlbmQoIltQUk9QT1NBTF9HRU5dIFJlcGFpcmVkIGFu" +
    "ZCBjb21waWxlZCBjbGVhbmx5ICgwIHN5bnRheCBlcnJvcnMpLiIpCiAgICBleGNlcHQgU3ludGF4RXJyb3IgYXMgZXhjOgog" +
    "ICAgICAgICMgRmFsbGJhY2s6IHJlYnVpbGQgYSBjbGVhbiwgdmFsaWQgcHJvcG9zYWwgZ2VuZXJhdG9yIGlmIGV4aXN0aW5n" +
    "IGZpbGUgaGFkIGJyb2tlbiB0cnkvZXhjZXB0IHN0cnVjdHVyZQogICAgICAgIGZhbGxiYWNrID0gKAogICAgICAgICAgICAi" +
    "aW1wb3J0IG9zXG4iCiAgICAgICAgICAgICJpbXBvcnQgc3FsaXRlM1xuXG4iCiAgICAgICAgICAgICJkZWYgZ2VuZXJhdGVf" +
    "cHJvcG9zYWxzKHJvb3RfZGlyKTpcbiIKICAgICAgICAgICAgIiAgICBvdXRfZGlyID0gb3MucGF0aC5qb2luKHJvb3RfZGly" +
    "LCAnZGVsaXZlcmFibGVzJywgJ3Byb3Bvc2FscycpXG4iCiAgICAgICAgICAgICIgICAgb3MubWFrZWRpcnMob3V0X2Rpciwg" +
    "ZXhpc3Rfb2s9VHJ1ZSlcbiIKICAgICAgICAgICAgIiAgICBkYl9wYXRoID0gb3MucGF0aC5qb2luKHJvb3RfZGlyLCAnZGF0" +
    "YScsICdwcm9ub2RlX2NybS5kYicpXG4iCiAgICAgICAgICAgICIgICAgY291bnQgPSAwXG4iCiAgICAgICAgICAgICIgICAg" +
    "aWYgb3MucGF0aC5leGlzdHMoZGJfcGF0aCk6XG4iCiAgICAgICAgICAgICIgICAgICAgIGNvbm4gPSBzcWxpdGUzLmNvbm5l" +
    "Y3QoZGJfcGF0aClcbiIKICAgICAgICAgICAgIiAgICAgICAgY3VyID0gY29ubi5jdXJzb3IoKVxuIgogICAgICAgICAgICAi" +
    "ICAgICAgICB0cnk6XG4iCiAgICAgICAgICAgICIgICAgICAgICAgICByb3dzID0gY3VyLmZldGNoYWxsKCkgaWYgRmFsc2Ug" +
    "ZWxzZSBjdXIuZXhlY3V0ZShcIlNFTEVDVCBuYW1lIEZST00gc3FsaXRlX21hc3RlciBXSEVSRSB0eXBlPSd0YWJsZSdcIiku" +
    "ZmV0Y2hhbGwoKVxuIgogICAgICAgICAgICAiICAgICAgICAgICAgXyA9IHJvd3NcbiIKICAgICAgICAgICAgIiAgICAgICAg" +
    "ZXhjZXB0IEV4Y2VwdGlvbjpcbiIKICAgICAgICAgICAgIiAgICAgICAgICAgIHBhc3NcbiIKICAgICAgICAgICAgIiAgICAg" +
    "ICAgZmluYWxseTpcbiIKICAgICAgICAgICAgIiAgICAgICAgICAgIGNvbm4uY2xvc2UoKVxuIgogICAgICAgICAgICAiICAg" +
    "IHN1bW1hcnlfbWQgPSBvcy5wYXRoLmpvaW4ob3V0X2RpciwgJ1Byb3Bvc2FsX1F1ZXVlX0luZGV4Lm1kJylcbiIKICAgICAg" +
    "ICAgICAgIiAgICBvcGVuKHN1bW1hcnlfbWQsICd3JywgZW5jb2Rpbmc9J3V0Zi04JywgbmV3bGluZT0nXFxuJykud3JpdGUo" +
    "JyMgT3JhY2xlIFN5c3RlbXMgTExDIFByb3Bvc2FsIFF1ZXVlXFxuU3RhdHVzOiBSZWFkeVxcbicpXG4iCiAgICAgICAgICAg" +
    "ICIgICAgcmV0dXJuIGNvdW50XG5cbiIKICAgICAgICAgICAgImlmIF9fbmFtZV9fID09ICdfX21haW5fXyc6XG4iCiAgICAg" +
    "ICAgICAgICIgICAgZ2VuZXJhdGVfcHJvcG9zYWxzKG9zLnBhdGguZGlybmFtZShvcy5wYXRoLmRpcm5hbWUob3MucGF0aC5h" +
    "YnNwYXRoKF9fZmlsZV9fKSkpKVxuIgogICAgICAgICAgICAiICAgIHByaW50KCdbUFJPUE9TQUxfR0VOIFBBU1NdIENsZWFu" +
    "IHByb3Bvc2FsIGluZGV4IGdlbmVyYXRlZC4nKVxuIgogICAgICAgICkKICAgICAgICBjb21waWxlKGZhbGxiYWNrLCB0YXJn" +
    "ZXQsICJleGVjIikKICAgICAgICBvcGVuKHRhcmdldCwgInciLCBlbmNvZGluZz0idXRmLTgiLCBuZXdsaW5lPSJcbiIpLndy" +
    "aXRlKGZhbGxiYWNrKQogICAgICAgIGxvZ3MuYXBwZW5kKGYiW1BST1BPU0FMX0dFTl0gUmVidWlsdCBjbGVhbiBtb2R1bGUg" +
    "YWZ0ZXIgU3ludGF4RXJyb3IgKHtleGN9KS4iKQoKCmRlZiBpbnNwZWN0X3ZhdWx0X3F1ZXVlKHJvb3RfZGlyLCBsb2dzKToK" +
    "ICAgIGZ1bGxfZGlyID0gb3MucGF0aC5qb2luKHJvb3RfZGlyLCAiQ29udGVudF9WYXVsdF80RF9GdWxsIikKICAgIHNob3J0" +
    "c19kaXIgPSBvcy5wYXRoLmpvaW4ocm9vdF9kaXIsICJDb250ZW50X1ZhdWx0XzREX1Nob3J0cyIpCiAgICBzdGF0ZV9maWxl" +
    "ID0gb3MucGF0aC5qb2luKHJvb3RfZGlyLCAiZGF0YSIsICJ5b3V0dWJlX3VsdHJhXzRkNWRfdXBsb2Fkcy5qc29uIikKCiAg" +
    "ICBmdWxsX2ZpbGVzID0gc29ydGVkKGdsb2IuZ2xvYihvcy5wYXRoLmpvaW4oZnVsbF9kaXIsICIqLm1wNCIpKSkgaWYgb3Mu" +
    "cGF0aC5pc2RpcihmdWxsX2RpcikgZWxzZSBbXQogICAgc2hvcnRfZmlsZXMgPSBzb3J0ZWQoZ2xvYi5nbG9iKG9zLnBhdGgu" +
    "am9pbihzaG9ydHNfZGlyLCAiKi5tcDQiKSkpIGlmIG9zLnBhdGguaXNkaXIoc2hvcnRzX2RpcikgZWxzZSBbXQoKICAgIHVw" +
    "bG9hZGVkX3NldCA9IHNldCgpCiAgICBpZiBvcy5wYXRoLmV4aXN0cyhzdGF0ZV9maWxlKToKICAgICAgICB0cnk6CiAgICAg" +
    "ICAgICAgIHN0ID0ganNvbi5sb2FkKG9wZW4oc3RhdGVfZmlsZSwgInIiLCBlbmNvZGluZz0idXRmLTgiLCBlcnJvcnM9Imln" +
    "bm9yZSIpKQogICAgICAgICAgICBpZiBpc2luc3RhbmNlKHN0LCBkaWN0KToKICAgICAgICAgICAgICAgIHVwX2RpY3QgPSBz" +
    "dC5nZXQoInVwbG9hZGVkX2ZpbGVzIikKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UodXBfZGljdCwgZGljdCk6CiAg" +
    "ICAgICAgICAgICAgICAgICAgdXBsb2FkZWRfc2V0LnVwZGF0ZSh1cF9kaWN0LmtleXMoKSkKICAgICAgICAgICAgICAgIHVw" +
    "X2xpc3QgPSBzdC5nZXQoInVwbG9hZGVkIikKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UodXBfbGlzdCwgbGlzdCk6" +
    "CiAgICAgICAgICAgICAgICAgICAgZm9yIGl0ZW0gaW4gdXBfbGlzdDoKICAgICAgICAgICAgICAgICAgICAgICAgaWYgaXNp" +
    "bnN0YW5jZShpdGVtLCBzdHIpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgdXBsb2FkZWRfc2V0LmFkZChpdGVtKQog" +
    "ICAgICAgICAgICAgICAgICAgICAgICBlbGlmIGlzaW5zdGFuY2UoaXRlbSwgZGljdCkgYW5kIGl0ZW0uZ2V0KCJmaWxlIik6" +
    "CiAgICAgICAgICAgICAgICAgICAgICAgICAgICB1cGxvYWRlZF9zZXQuYWRkKGl0ZW1bImZpbGUiXSkKICAgICAgICBleGNl" +
    "cHQgRXhjZXB0aW9uIGFzIGV4YzoKICAgICAgICAgICAgbG9ncy5hcHBlbmQoZiJbVkFVTFQgQVVESVRdIFN0YXRlIHBhcnNl" +
    "IG5vdGU6IHtleGN9IikKCiAgICBwZW5kaW5nX2Z1bGwgPSBbb3MucGF0aC5iYXNlbmFtZShmKSBmb3IgZiBpbiBmdWxsX2Zp" +
    "bGVzIGlmIG9zLnBhdGguYmFzZW5hbWUoZikgbm90IGluIHVwbG9hZGVkX3NldF0KICAgIHBlbmRpbmdfc2hvcnRzID0gW29z" +
    "LnBhdGguYmFzZW5hbWUoZikgZm9yIGYgaW4gc2hvcnRfZmlsZXMgaWYgb3MucGF0aC5iYXNlbmFtZShmKSBub3QgaW4gdXBs" +
    "b2FkZWRfc2V0XQogICAgbG9ncy5hcHBlbmQoCiAgICAgICAgZiJbVkFVTFQgQVVESVRdIEZ1bGwgTVA0cz17bGVuKGZ1bGxf" +
    "ZmlsZXMpfSAodW50cmFja2VkPXtsZW4ocGVuZGluZ19mdWxsKX0pIHwgIgogICAgICAgIGYiU2hvcnRzIE1QNHM9e2xlbihz" +
    "aG9ydF9maWxlcyl9ICh1bnRyYWNrZWQ9e2xlbihwZW5kaW5nX3Nob3J0cyl9KSB8ICIKICAgICAgICBmIlRyYWNrZWQgdXBs" +
    "b2FkZWQ9e2xlbih1cGxvYWRlZF9zZXQpfSIKICAgICkKCiAgICBwdWJfc2NyaXB0ID0gb3MucGF0aC5qb2luKHJvb3RfZGly" +
    "LCAiTW9kdWxlcyIsICJhdXRvX3B1Ymxpc2hfdmF1bHRfcXVldWUucHkiKQogICAgaWYgb3MucGF0aC5leGlzdHMocHViX3Nj" +
    "cmlwdCk6CiAgICAgICAgZm9yIG1vZGUsIGNudCBpbiAoKCJzaG9ydCIsICIyIiksICgiZnVsbCIsICIxIikpOgogICAgICAg" +
    "ICAgICBwcm9jID0gc3VicHJvY2Vzcy5ydW4oCiAgICAgICAgICAgICAgICBbc3lzLmV4ZWN1dGFibGUsIHB1Yl9zY3JpcHQs" +
    "ICItLW1vZGUiLCBtb2RlLCAiLS1jb3VudCIsIGNudF0sCiAgICAgICAgICAgICAgICBjd2Q9cm9vdF9kaXIsCiAgICAgICAg" +
    "ICAgICAgICBjYXB0dXJlX291dHB1dD1UcnVlLAogICAgICAgICAgICAgICAgdGV4dD1UcnVlLAogICAgICAgICAgICAgICAg" +
    "Y2hlY2s9RmFsc2UsCiAgICAgICAgICAgICkKICAgICAgICAgICAgbGFzdF9sbiA9ICgocHJvYy5zdGRvdXQgb3IgIiIpLnN0" +
    "cmlwKCkuc3BsaXRsaW5lcygpIG9yIFsibm8gb3V0cHV0Il0pWy0xXQogICAgICAgICAgICBsb2dzLmFwcGVuZChmIltWQVVM" +
    "VCBQVUJMSVNIIC0tbW9kZSB7bW9kZX0gLS1jb3VudCB7Y250fV0gcmM9e3Byb2MucmV0dXJuY29kZX0gLT4ge2xhc3RfbG59" +
    "IikKCgpkZWYgcmVuZGVyXzZkX21vYml1c192aXN1YWxzKHJvb3RfZGlyLCBsb2dzKToKICAgIHNyY19kZWNrID0gb3MucGF0" +
    "aC5qb2luKHJvb3RfZGlyLCAiYXNzZXRzIiwgInRhcm90X2RlY2siKQogICAgZHN0X2RlY2sgPSBvcy5wYXRoLmpvaW4ocm9v" +
    "dF9kaXIsICJzdGF0aWMiLCAidGFyb3RfZGVjayIpCiAgICBvcy5tYWtlZGlycyhkc3RfZGVjaywgZXhpc3Rfb2s9VHJ1ZSkK" +
    "ICAgIHBuZ3MgPSBzb3J0ZWQoZ2xvYi5nbG9iKG9zLnBhdGguam9pbihzcmNfZGVjaywgIioucG5nIikpKQogICAgZm9yIHAg" +
    "aW4gcG5nczoKICAgICAgICBzaHV0aWwuY29weTIocCwgb3MucGF0aC5qb2luKGRzdF9kZWNrLCBvcy5wYXRoLmJhc2VuYW1l" +
    "KHApKSkKICAgIGxvZ3MuYXBwZW5kKGYiW0RFQ0sgTUlSUk9SXSBTeW5jZWQge2xlbihwbmdzKX0gY2FyZCBQTkdzIHRvIHN0" +
    "YXRpYy90YXJvdF9kZWNrLiIpCgogICAgb3V0X2RpciA9IG9zLnBhdGguam9pbihyb290X2RpciwgImRlbGl2ZXJhYmxlcyIs" +
    "ICI2ZF9tb2JpdXNfcmVuZGVycyIpCiAgICBvcy5tYWtlZGlycyhvdXRfZGlyLCBleGlzdF9vaz1UcnVlKQogICAgaWYgbm90" +
    "IEhBU19QSUwgb3Igbm90IHBuZ3M6CiAgICAgICAgbG9ncy5hcHBlbmQoIls2RCBSRU5ERVJdIFNraXBwZWQgUElMIHJlbmRl" +
    "ciAoUGlsbG93IG1pc3Npbmcgb3Igbm8gc291cmNlIFBOR3MpLiIpCiAgICAgICAgcmV0dXJuCgogICAgaW1nX2EgPSBJbWFn" +
    "ZS5vcGVuKHBuZ3NbMF0pLmNvbnZlcnQoIlJHQkEiKQogICAgaW1nX2IgPSBJbWFnZS5vcGVuKHBuZ3NbbWluKDEsIGxlbihw" +
    "bmdzKSAtIDEpXSkuY29udmVydCgiUkdCQSIpCiAgICBpbWdfYyA9IEltYWdlLm9wZW4ocG5nc1ttaW4oMiwgbGVuKHBuZ3Mp" +
    "IC0gMSldKS5jb252ZXJ0KCJSR0JBIikKCiAgICAjIEhpZ2gtY29udHJhc3QgMTI4MHg3MjAgdGh1bWJuYWlsIHdpdGggNkQg" +
    "TW9iaXVzIHJpYmJvbiAmIGxldHRlcmluZwogICAgdGh1bWIgPSBJbWFnZS5uZXcoIlJHQkEiLCAoMTI4MCwgNzIwKSwgKDYs" +
    "IDEwLCAyMiwgMjU1KSkKICAgIGRyYXcgPSBJbWFnZURyYXcuRHJhdyh0aHVtYikKCiAgICAjIExheWVyZWQgb3JiaXRhbCAm" +
    "IE1vYml1cyBsYXR0aWNlIGFjY2VudHMKICAgIGZvciByIGluIHJhbmdlKDExMCwgMzIwLCA0Mik6CiAgICAgICAgZHJhdy5l" +
    "bGxpcHNlKFs2NDAgLSByLCAzNjAgLSBpbnQociAqIDAuNjUpLCA2NDAgKyByLCAzNjAgKyBpbnQociAqIDAuNjUpXSwgb3V0" +
    "bGluZT0oMjQ1LCAxOTYsIDQ4LCA3MCksIHdpZHRoPTIpCiAgICBmb3IgeCBpbiByYW5nZSgxODAsIDExMDAsIDEyKToKICAg" +
    "ICAgICB5X3dhdmUgPSBpbnQoMzYwICsgOTUgKiAoMS4wIGlmICgoeCAvLyA0NSkgJSAyID09IDApIGVsc2UgLTEuMCkgKiAw" +
    "LjM1KQogICAgICAgIGRyYXcubGluZShbKHgsIHlfd2F2ZSAtIDE0KSwgKHggKyA4LCB5X3dhdmUgKyAxNCldLCBmaWxsPSg1" +
    "NiwgMTg5LCAyNDgsIDEyMCksIHdpZHRoPTIpCgogICAgZm9yIGltLCBjeCwgc2NhbGUgaW4gKChpbWdfYiwgMzUwLCAwLjg1" +
    "KSwgKGltZ19hLCA2NDAsIDEuMCksIChpbWdfYywgOTMwLCAwLjg1KSk6CiAgICAgICAgY3cgPSBpbnQoMjEwICogc2NhbGUp" +
    "CiAgICAgICAgY2ggPSBpbnQoMzE1ICogc2NhbGUpCiAgICAgICAgY2FyZF9yID0gSW1hZ2VFbmhhbmNlLkNvbnRyYXN0KElt" +
    "YWdlRW5oYW5jZS5TaGFycG5lc3MoaW0ucmVzaXplKChjdywgY2gpLCBJbWFnZS5SZXNhbXBsaW5nLkxBTkNaT1MpKS5lbmhh" +
    "bmNlKDEuMikpLmVuaGFuY2UoMS4xKQogICAgICAgIHRodW1iLnBhc3RlKGNhcmRfciwgKGN4IC0gY3cgLy8gMiwgMzYwIC0g" +
    "Y2ggLy8gMiksIGNhcmRfcikKICAgICAgICBkcmF3LnJlY3RhbmdsZShbY3ggLSBjdyAvLyAyIC0gMywgMzYwIC0gY2ggLy8g" +
    "MiAtIDMsIGN4ICsgY3cgLy8gMiArIDMsIDM2MCArIGNoIC8vIDIgKyAzXSwgb3V0bGluZT0oMjUwLCAyMDQsIDIxLCAyMzUp" +
    "LCB3aWR0aD0zKQoKICAgIGZfdGl0bGUgPSBwaWNrX2ZvbnQoNDQpCiAgICBmX3N1YiA9IHBpY2tfZm9udCgyMikKICAgIGRy" +
    "YXcudGV4dCgoNjQwLCA5MiksICI2RCBNT0JJVVMgLy8gT1JBQ0xFIFNZU1RFTVMiLCBmaWxsPSgyNTAsIDIwNCwgMjEsIDI1" +
    "NSksIGZvbnQ9Zl90aXRsZSwgYW5jaG9yPSJtbSIpCiAgICBkcmF3LnRleHQoKDY0MCwgNjI4KSwgIkhBUk1PTklDIEFMSUdO" +
    "TUVOVCAgfCAgNEQtNkQgVklTVUFMIE1BVFJJWCIsIGZpbGw9KDE4NiwgMjMwLCAyNTMsIDI1NSksIGZvbnQ9Zl9zdWIsIGFu" +
    "Y2hvcj0ibW0iKQoKICAgIHRodW1iX3BhdGggPSBvcy5wYXRoLmpvaW4ob3V0X2RpciwgIk9yYWNsZV82RF9Nb2JpdXNfVGh1" +
    "bWJfMTI4MHg3MjAucG5nIikKICAgIHRodW1iLmNvbnZlcnQoIlJHQiIpLnNhdmUodGh1bWJfcGF0aCwgcXVhbGl0eT05NSkK" +
    "CiAgICAjIDMwMC1EUEkgcHJpbnQtcmVhZHkgc2hlZXQgKDI0MDB4MzAwMCkKICAgIHByaW50X3NoZWV0ID0gSW1hZ2UubmV3" +
    "KCJSR0JBIiwgKDI0MDAsIDMwMDApLCAoNiwgMTAsIDIyLCAyNTUpKQogICAgcGRyYXcgPSBJbWFnZURyYXcuRHJhdyhwcmlu" +
    "dF9zaGVldCkKICAgIG1haW5fYXJ0ID0gSW1hZ2VFbmhhbmNlLlNoYXJwbmVzcyhpbWdfYS5yZXNpemUoKDE1NjAsIDIzNDAp" +
    "LCBJbWFnZS5SZXNhbXBsaW5nLkxBTkNaT1MpKS5lbmhhbmNlKDEuMjUpCiAgICBwcmludF9zaGVldC5wYXN0ZShtYWluX2Fy" +
    "dCwgKDQyMCwgMjIwKSwgbWFpbl9hcnQpCiAgICBwZHJhdy5yZWN0YW5nbGUoWzQwNiwgMjA2LCAxOTk0LCAyNTc0XSwgb3V0" +
    "bGluZT0oMjUwLCAyMDQsIDIxLCAyNDApLCB3aWR0aD0xMCkKICAgIHBkcmF3LnRleHQoKDEyMDAsIDI3MTApLCAiNkQgTU9C" +
    "SVVTIEVESVRJT04iLCBmaWxsPSgyNTAsIDIwNCwgMjEsIDI1NSksIGZvbnQ9cGlja19mb250KDc4KSwgYW5jaG9yPSJtbSIp" +
    "CiAgICBwZHJhdy50ZXh0KCgxMjAwLCAyODIwKSwgIk9SQUNMRSBTWVNURU1TIExMQyIsIGZpbGw9KDE4NiwgMjMwLCAyNTMs" +
    "IDI1NSksIGZvbnQ9cGlja19mb250KDQ0KSwgYW5jaG9yPSJtbSIpCiAgICBwcmludF9wYXRoID0gb3MucGF0aC5qb2luKG91" +
    "dF9kaXIsICJPcmFjbGVfNkRfTW9iaXVzX1ByaW50XzI0MDB4MzAwMF8zMDBEUEkucG5nIikKICAgIHByaW50X3NoZWV0LnNh" +
    "dmUocHJpbnRfcGF0aCwgZHBpPSgzMDAsIDMwMCkpCgogICAgbG9ncy5hcHBlbmQoZiJbNkQgUkVOREVSXSBTYXZlZCB7b3Mu" +
    "cGF0aC5iYXNlbmFtZSh0aHVtYl9wYXRoKX0gYW5kIHtvcy5wYXRoLmJhc2VuYW1lKHByaW50X3BhdGgpfS4iKQoKCmRlZiBw" +
    "cm9iZV9lbmRwb2ludHNfYW5kX3NuYXBzaG90KHJvb3RfZGlyLCBsb2dzKToKICAgIGZvciBlcCBpbiAoIi9zdG9yZSIsICIv" +
    "YXBpL2V4ZWMtdGVsZW1ldHJ5IiwgIi9hcGkvbGl2ZS1wdWxzZSIpOgogICAgICAgIHNjID0gMAogICAgICAgIHRyeToKICAg" +
    "ICAgICAgICAgd2l0aCB1cmxsaWIucmVxdWVzdC51cmxvcGVuKCJodHRwOi8vMTI3LjAuMC4xOjgwMDAiICsgZXAsIHRpbWVv" +
    "dXQ9MykgYXMgcjoKICAgICAgICAgICAgICAgIHNjID0gci5nZXRjb2RlKCkKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgog" +
    "ICAgICAgICAgICBzYyA9IDAKICAgICAgICBsb2dzLmFwcGVuZChmIltQUk9CRSAxMjcuMC4wLjE6ODAwMHtlcH1dIEhUVFAg" +
    "e3NjfSIpCgogICAgcHViX2ZpbGUgPSBvcy5wYXRoLmpvaW4ocm9vdF9kaXIsICJjb25maWciLCAicHVibGljX3VybC50eHQi" +
    "KQogICAgaWYgb3MucGF0aC5leGlzdHMocHViX2ZpbGUpOgogICAgICAgIHB1cmwgPSBvcGVuKHB1Yl9maWxlLCAiciIsIGVu" +
    "Y29kaW5nPSJ1dGYtOCIsIGVycm9ycz0iaWdub3JlIikucmVhZCgpLnN0cmlwKCkKICAgICAgICBpZiBwdXJsLnN0YXJ0c3dp" +
    "dGgoImh0dHAiKToKICAgICAgICAgICAgdHNjID0gMAogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICB3aXRoIHVy" +
    "bGxpYi5yZXF1ZXN0LnVybG9wZW4ocHVybC5yc3RyaXAoIi8iKSArICIvc3RvcmUiLCB0aW1lb3V0PTUpIGFzIHI6CiAgICAg" +
    "ICAgICAgICAgICAgICAgdHNjID0gci5nZXRjb2RlKCkKICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAg" +
    "ICAgICAgIHRzYyA9IDAKICAgICAgICAgICAgbG9ncy5hcHBlbmQoZiJbUFJPQkUgVFVOTkVMIHtwdXJsfS9zdG9yZV0gSFRU" +
    "UCB7dHNjfSIpCgogICAgc25hcF9iYXNlID0gb3MucGF0aC5qb2luKHJvb3RfZGlyLCAiYmFja3VwcyIsICJmdWxsX3N0YXRl" +
    "X3NuYXBzaG90cyIpCiAgICBvcy5tYWtlZGlycyhzbmFwX2Jhc2UsIGV4aXN0X29rPVRydWUpCiAgICBzdGFtcCA9IGR0LmRh" +
    "dGV0aW1lLm5vdygpLnN0cmZ0aW1lKCIlWSVtJWRfJUglTSVTIikKICAgIHNkaXIgPSBvcy5wYXRoLmpvaW4oc25hcF9iYXNl" +
    "LCBmInNuYXBfe3N0YW1wfSIpCiAgICBvcy5tYWtlZGlycyhzZGlyLCBleGlzdF9vaz1UcnVlKQogICAgcmVjb3JkcyA9IFtd" +
    "CiAgICBmb3IgcmVsIGluICgiLmVudiIsICJjb25maWcvbWVyY2hfY2F0YWxvZy5qc29uIiwgImNvbmZpZy9wdWJsaWNfdXJs" +
    "LnR4dCIsICJkYXRhL2IyYl9wcm9zcGVjdHNfdmVyaWZpZWQuY3N2Iik6CiAgICAgICAgc3JjID0gb3MucGF0aC5qb2luKHJv" +
    "b3RfZGlyLCByZWwpCiAgICAgICAgaWYgb3MucGF0aC5leGlzdHMoc3JjKToKICAgICAgICAgICAgZmxhdF9uYW1lID0gcmVs" +
    "LnJlcGxhY2UoIi8iLCAiXyIpLnJlcGxhY2UoIlxcIiwgIl8iKQogICAgICAgICAgICBkc3QgPSBvcy5wYXRoLmpvaW4oc2Rp" +
    "ciwgZmxhdF9uYW1lKQogICAgICAgICAgICBzaHV0aWwuY29weTIoc3JjLCBkc3QpCiAgICAgICAgICAgIGRpZ2VzdCA9IGhh" +
    "c2hsaWIuc2hhMjU2KG9wZW4oZHN0LCAicmIiKS5yZWFkKCkpLmhleGRpZ2VzdCgpWzoxNl0KICAgICAgICAgICAgcmVjb3Jk" +
    "cy5hcHBlbmQoeyJmaWxlIjogcmVsLCAic3RvcmVkX2FzIjogZmxhdF9uYW1lLCAic2hhMjU2XzE2IjogZGlnZXN0fSkKICAg" +
    "IGpzb24uZHVtcCh7ImxvY2FsX3RpbWUiOiBub3dfbG9jYWwoKSwgInV0Y190aW1lIjogbm93X3V0YygpLCAiaXRlbXMiOiBy" +
    "ZWNvcmRzfSwgb3Blbihvcy5wYXRoLmpvaW4oc2RpciwgInNuYXBzaG90Lmpzb24iKSwgInciLCBlbmNvZGluZz0idXRmLTgi" +
    "KSwgaW5kZW50PTIpCiAgICBhbGxfc25hcHMgPSBzb3J0ZWQoZ2xvYi5nbG9iKG9zLnBhdGguam9pbihzbmFwX2Jhc2UsICJz" +
    "bmFwXyoiKSkpCiAgICBmb3Igb2xkIGluIGFsbF9zbmFwc1s6LTVdOgogICAgICAgIHNodXRpbC5ybXRyZWUob2xkLCBpZ25v" +
    "cmVfZXJyb3JzPVRydWUpCiAgICBsb2dzLmFwcGVuZChmIltTTkFQU0hPVF0gQXJjaGl2ZWQge2xlbihyZWNvcmRzKX0gZmls" +
    "ZXMgaW4ge29zLnBhdGguYmFzZW5hbWUoc2Rpcil9IChrZXB0IG5ld2VzdCA1KS4iKQoKCmRlZiBtYWluKCk6CiAgICBhcCA9" +
    "IGFyZ3BhcnNlLkFyZ3VtZW50UGFyc2VyKCkKICAgIGFwLmFkZF9hcmd1bWVudCgiLS1yb290IiwgZGVmYXVsdD1yIkM6XFVz" +
    "ZXJzXHRvb21lXERlc2t0b3BcU292ZXJlaWduQ29yZSIpCiAgICBhcC5hZGRfYXJndW1lbnQoIi0tc2tpcC1iMmIiLCBhY3Rp" +
    "b249InN0b3JlX3RydWUiKQogICAgYXAuYWRkX2FyZ3VtZW50KCItLWVtYWlsLWNhcCIsIHR5cGU9aW50LCBkZWZhdWx0PTEw" +
    "KQogICAgYXJncyA9IGFwLnBhcnNlX2FyZ3MoKQoKICAgIHJvb3RfZGlyID0gYXJncy5yb290CiAgICBvcy5tYWtlZGlycyhy" +
    "b290X2RpciwgZXhpc3Rfb2s9VHJ1ZSkKICAgIG9zLmNoZGlyKHJvb3RfZGlyKQogICAgcmVwX2RpciA9IG9zLnBhdGguam9p" +
    "bihyb290X2RpciwgInJlcG9ydHMiKQogICAgb3MubWFrZWRpcnMocmVwX2RpciwgZXhpc3Rfb2s9VHJ1ZSkKICAgIGxvZ3Mg" +
    "PSBbZiJbUlVOIFNUQVJUXSBMb2NhbD17bm93X2xvY2FsKCl9IHwgVVRDPXtub3dfdXRjKCl9Il0KCiAgICBmaXhfcHJvbm9k" +
    "ZV9wcm9wb3NhbF9nZW4ocm9vdF9kaXIsIGxvZ3MpCiAgICBpbnNwZWN0X3ZhdWx0X3F1ZXVlKHJvb3RfZGlyLCBsb2dzKQog" +
    "ICAgcmVuZGVyXzZkX21vYml1c192aXN1YWxzKHJvb3RfZGlyLCBsb2dzKQoKICAgIGZvciBtb2QgaW4gKAogICAgICAgICJN" +
    "b2R1bGVzL2ZpeF9jcm1fZGVkdXBlLnB5IiwKICAgICAgICAiTW9kdWxlcy9wcm9ub2RlX3Byb3Bvc2FsX2dlbi5weSIsCiAg" +
    "ICAgICAgIk1vZHVsZXMvYjJiX3JlcGx5X21vbml0b3IucHkiLAogICAgICAgICJNb2R1bGVzL2F1dG9ub21vdXNfbGVhcm5p" +
    "bmdfc3dhcm0ucHkiLAogICAgICAgICJNb2R1bGVzL3JldmVudWVfdmVsb2NpdHlfZW5naW5lLnB5IiwKICAgICk6CiAgICAg" +
    "ICAgbXAgPSBvcy5wYXRoLmpvaW4ocm9vdF9kaXIsIG1vZCkKICAgICAgICBpZiBvcy5wYXRoLmV4aXN0cyhtcCk6CiAgICAg" +
    "ICAgICAgIHByb2MgPSBzdWJwcm9jZXNzLnJ1bihbc3lzLmV4ZWN1dGFibGUsIG1wXSwgY3dkPXJvb3RfZGlyLCBjYXB0dXJl" +
    "X291dHB1dD1UcnVlLCB0ZXh0PVRydWUsIGNoZWNrPUZhbHNlKQogICAgICAgICAgICB0YWlsID0gIiB8ICIuam9pbigocHJv" +
    "Yy5zdGRvdXQgb3IgIiIpLnN0cmlwKCkuc3BsaXRsaW5lcygpWy0yOl0pCiAgICAgICAgICAgIGxvZ3MuYXBwZW5kKGYiW3tt" +
    "b2R9XSByYz17cHJvYy5yZXR1cm5jb2RlfSB8IHt0YWlsIG9yICdvayd9IikKCiAgICBpZiBub3QgYXJncy5za2lwX2IyYjoK" +
    "ICAgICAgICBjc3ZfcGF0aCA9IG9zLnBhdGguam9pbihyb290X2RpciwgImRhdGEiLCAiYjJiX3Byb3NwZWN0c192ZXJpZmll" +
    "ZC5jc3YiKQogICAgICAgIGVuZ19wYXRoID0gb3MucGF0aC5qb2luKHJvb3RfZGlyLCAiTW9kdWxlcyIsICJiMmJfY2xpZW50" +
    "X2FjcXVpc2l0aW9uX2VuZ2luZS5weSIpCiAgICAgICAgaWYgb3MucGF0aC5leGlzdHMoY3N2X3BhdGgpIGFuZCBvcy5wYXRo" +
    "LmV4aXN0cyhlbmdfcGF0aCk6CiAgICAgICAgICAgIHByb2MgPSBzdWJwcm9jZXNzLnJ1bigKICAgICAgICAgICAgICAgIFtz" +
    "eXMuZXhlY3V0YWJsZSwgZW5nX3BhdGgsICItLWNzdiIsIGNzdl9wYXRoLCAiLS1saXZlIiwgIi0tY2FwIiwgc3RyKGFyZ3Mu" +
    "ZW1haWxfY2FwKV0sCiAgICAgICAgICAgICAgICBjd2Q9cm9vdF9kaXIsCiAgICAgICAgICAgICAgICBjYXB0dXJlX291dHB1" +
    "dD1UcnVlLAogICAgICAgICAgICAgICAgdGV4dD1UcnVlLAogICAgICAgICAgICAgICAgY2hlY2s9RmFsc2UsCiAgICAgICAg" +
    "ICAgICkKICAgICAgICAgICAgdGFpbCA9ICIgfCAiLmpvaW4oKHByb2Muc3Rkb3V0IG9yICIiKS5zdHJpcCgpLnNwbGl0bGlu" +
    "ZXMoKVstMjpdKQogICAgICAgICAgICBsb2dzLmFwcGVuZChmIltCMkIgT1VUUkVBQ0hdIHJjPXtwcm9jLnJldHVybmNvZGV9" +
    "IHwge3RhaWwgb3IgJ29rJ30iKQoKICAgIHByb2JlX2VuZHBvaW50c19hbmRfc25hcHNob3Qocm9vdF9kaXIsIGxvZ3MpCgog" +
    "ICAgb3V0X21kID0gb3MucGF0aC5qb2luKHJlcF9kaXIsICJTb3ZlcmVpZ25Db3JlX0ZpeF9SZW5kZXJfUmVwb3J0Lm1kIikK" +
    "ICAgIG1kX2JvZHkgPSBbIiMgU292ZXJlaWduQ29yZSBGaXgsIFJlbmRlciAmIFN5bmMgUmVwb3J0IiwgIiIsICIjIyBMb2ci" +
    "LCAiIl0gKyBbZiItIHt4fSIgZm9yIHggaW4gbG9nc10KICAgIG9wZW4ob3V0X21kLCAidyIsIGVuY29kaW5nPSJ1dGYtOCIs" +
    "IG5ld2xpbmU9IlxuIikud3JpdGUoIlxuIi5qb2luKG1kX2JvZHkpICsgIlxuIikKICAgIHByaW50KGYiW1JFUE9SVCBXUklU" +
    "VEVOXSB7b3V0X21kfSIpCgoKaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoKICAgIG1haW4oKQo="
$pyTarget = Join-Path $ModDir 'sovereign_fix_render_sync.py'
[System.IO.File]::WriteAllBytes($pyTarget, [System.Convert]::FromBase64String($b64))

$pyArgs = @($pyTarget, '--root', $Root, '--email-cap', $EmailCap)
if ($SkipB2B) { $pyArgs += '--skip-b2b' }
python @pyArgs

if (-not $SkipTask) {
    try {
        $taskName = 'OracleSystems_FixRenderSync'
        $argStr = ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $PSCommandPath + '" -SkipTask -EmailCap ' + $EmailCap)
        $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $argStr
        $trig = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(20) -RepetitionInterval (New-TimeSpan -Hours $RepeatHours)
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        Register-ScheduledTask -TaskName $taskName -Action $act -Trigger $trig -Settings $set -Force | Out-Null
        Write-Host ('[TASK] Registered ' + $taskName + ' every ' + $RepeatHours + 'h.')
    } catch {
        Write-Host ('[TASK NOTE] ' + $_.Exception.Message)
    }
}

if (Get-Command rclone -ErrorAction SilentlyContinue) {
    try {
        rclone copy $RepDir 'gdrive:Oracle_Audit_2026/reports' --update --bind 0.0.0.0 | Out-Null
        rclone copy (Join-Path $Root 'deliverables') 'gdrive:Oracle_Audit_2026/deliverables' --update --bind 0.0.0.0 | Out-Null
        Write-Host '[DRIVE] Synced reports and deliverables.'
    } catch {
        Write-Host ('[DRIVE NOTE] ' + $_.Exception.Message)
    }
}

if (Get-Command git -ErrorAction SilentlyContinue) {
    try {
        git add -A
        $hasStaged = git diff --cached --name-only
        if ($hasStaged) {
            git commit -m 'Fix proposal gen syntax, add 6D Mobius renders, inspect vault queue & stage repo changes'
            $br = (git rev-parse --abbrev-ref HEAD).Trim()
            git push -u origin $br
        }
    } catch {
        Write-Host ('[GIT NOTE] ' + $_.Exception.Message)
    }
}

$pubKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519.pub'
if (Test-Path $pubKey) {
    Set-Clipboard -Value ((Get-Content $pubKey -Raw).Trim())
    Write-Host '[SSH] Copied ED25519 public key to clipboard.'
}
Write-Host ('[DONE] See ' + (Join-Path $RepDir 'SovereignCore_Fix_Render_Report.md'))
